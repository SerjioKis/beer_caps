import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'BaseEditorScreen.dart';

// Экран добавления или редактирования пивного бренда выбранного региона России
class BeerBrandScreen extends BaseEditorScreen {
  const BeerBrandScreen({super.key, required super.supabase})
      : super(
          tableName: 'beer_brand',
          idColumn: 'id_brand',
          nameColumn: 'brand_name',
          titleAdd: 'Добавить бренд',
          titleEdit: 'Изменить бренд',
          entityName: 'Наименование бренда',
        );
  @override
  State<BeerBrandScreen> createState() => _BeerBrandScreenState();
}

class _BeerBrandScreenState extends BaseEditorScreenState<BeerBrandScreen> {
  File? selectedImageFile;
  String? brandImageUrl;
  bool uploadingImage = false;

  Future<void> pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      setState(() {
        selectedImageFile = File(result.files.single.path!);
      });
    }
  }

  String sanitizeFileName(String original) {
    final baseName = path.basename(original).replaceAll(RegExp(r'[^\w.\-]'), '_');
    return '${DateTime.now().millisecondsSinceEpoch}_$baseName';
  }

  @override
  void onStartEditing(Map<String, dynamic> row) {
    super.onStartEditing(row);
    brandImageUrl = row['brand_img'] as String?;
    selectedImageFile = null;
  }

  @override
  void onCancelEditing() {
    super.onCancelEditing();
    brandImageUrl = null;
    selectedImageFile = null;
  }

  @override
  Future<void> addOrUpdateRow(Map<String, dynamic> extraFields) async {
    final name = singleFieldController.text.trim();
    if (name.isEmpty) {
      return;
    }
    setState(() {
      uploadingImage = true;
    });

    String? imageUrl = brandImageUrl;
    try {
      if (selectedImageFile != null) {
        final fileName = sanitizeFileName(selectedImageFile!.path);
        final bytes = await selectedImageFile!.readAsBytes();
        final uploadedPath =
            await widget.supabase.storage.from('brands_img').uploadBinary(fileName, bytes);
        String normalizedPath = uploadedPath;
        if (uploadedPath.startsWith('brands_img/')) {
          normalizedPath = uploadedPath.substring('brands_img/'.length);
        }
        imageUrl = widget.supabase.storage.from('brands_img').getPublicUrl(normalizedPath);
      }

      final dataToSave = {
        widget.nameColumn: name,
        'brand_img': imageUrl,
        ...extraFields,
      };

      if (editingRowId == null) {
        await widget.supabase.from(widget.tableName).insert(dataToSave);
      } else {
        await widget.supabase
            .from(widget.tableName)
            .update(dataToSave)
            .eq(widget.idColumn, editingRowId!);
      }
      editingRowId = null;
      brandImageUrl = null;
      selectedImageFile = null;
      singleFieldController.clear();

      await fetchRows();
    } catch (e) {
      showError(e.toString());
    } finally {
      setState(() {
        uploadingImage = false;
      });
    }
  }

  @override
  Widget buildBody(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final imageWidth = screenWidth * 2 / 3;

    Widget brandImageWidget;
    if (selectedImageFile != null) {
      brandImageWidget = Image.file(
        selectedImageFile!,
        fit: BoxFit.contain,
        width: imageWidth,
      );
    } else if (brandImageUrl != null && brandImageUrl!.startsWith('http')) {
      brandImageWidget = Image.network(
        brandImageUrl!,
        fit: BoxFit.contain,
        width: imageWidth,
      );
    } else {
      brandImageWidget = Container(
        width: imageWidth,
        height: imageWidth * 2 / 3,
        color: Colors.grey.shade300,
        child: Center(
          child: Text(
            'Изображение бренда отсутствует',
            style: TextStyle(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    Widget buttonChild;
    if (uploadingImage) {
      buttonChild = const CircularProgressIndicator(color: Colors.white);
    } else {
      buttonChild = Text(editingRowId == null ? 'Добавить' : 'Сохранить');
    }

    Widget contentWidget;
    if (isLoading) {
      contentWidget = const Center(child: CircularProgressIndicator());
    } else {
      if (rows.isEmpty) {
        contentWidget = Center(child: Text(widget.entityName));
      } else {
        contentWidget = ListView.builder(
          itemCount: rows.length,
          itemBuilder: (context, index) {
            final row = rows[index];
            return ListTile(
              title: Text(row[widget.nameColumn] ?? ''),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => startEditing(row),
                  ),
                  if (row[widget.idColumn] != null)
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => deleteRow(row[widget.idColumn].toString()),
                    ),
                ],
              ),
            );
          },
        );
      }
    }

    return Column(
      children: [
        ElevatedButton(
          onPressed: uploadingImage ? null : pickImage,
          child: const Text('Выбрать изображение бренда'),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: imageWidth,
          child: brandImageWidget,
        ),
        const SizedBox(height: 10),
        TextField(
          controller: singleFieldController,
          decoration: InputDecoration(
            labelText: widget.entityName,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: uploadingImage ? null : () => addOrUpdateRow({}),
          child: buttonChild,
        ),
        const SizedBox(height: 20),
        Expanded(
          child: contentWidget,
        ),
      ],
    );
  }
}
