import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'BaseEditorScreen.dart';

// Экран добавления или редактирования региона России
class RegionScreen extends BaseEditorScreen {
  const RegionScreen({super.key, required super.supabase})
      : super(
          tableName: 'region',
          idColumn: 'id_region',
          nameColumn: 'region_name',
          titleAdd: 'Добавить регион',
          titleEdit: 'Редактировать регион',
          entityName: 'регион',
        );
  @override
  State<RegionScreen> createState() => _RegionScreenState();
}

class _RegionScreenState extends BaseEditorScreenState<RegionScreen> {
  File? _selectedRegionImage;
  String? _regionImageUrl; // Публичный URL герба региона
  bool _uploadingRegionImage = false;

  Future<void> _pickRegionImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedRegionImage = File(result.files.single.path!);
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
    _regionImageUrl = row['region_img'];
    _selectedRegionImage = null;
  }

  @override
  void onCancelEditing() {
    super.onCancelEditing();
    _regionImageUrl = null;
    _selectedRegionImage = null;
  }

  @override
  Future<void> addOrUpdateRow(Map<String, dynamic> extraFields) async {
    setState(() {
      _uploadingRegionImage = true;
    });

    String? imageUrl = _regionImageUrl;

    try {
      if (_selectedRegionImage != null) {
        final fileName = sanitizeFileName(_selectedRegionImage!.path);
        final bytes = await _selectedRegionImage!.readAsBytes();

        final uploadedPath =
            await widget.supabase.storage.from('regions_img').uploadBinary(fileName, bytes);

        String normalizedPath = uploadedPath;
        if (uploadedPath.startsWith('regions_img/')) {
          normalizedPath = uploadedPath.substring('regions_img/'.length);
        }

        final publicUrl =
            widget.supabase.storage.from('regions_img').getPublicUrl(normalizedPath);
        imageUrl = publicUrl;
      }

      final dataToSave = {
        widget.nameColumn: singleFieldController.text.trim(),
        'region_img': imageUrl,
        ...extraFields,
      };

      if (editingRowId == null) {
        await widget.supabase.from(widget.tableName).insert([dataToSave]);
      } else {
        await widget.supabase
            .from(widget.tableName)
            .update(dataToSave)
            .eq(widget.idColumn, editingRowId!);
        editingRowId = null;
        _regionImageUrl = null;
      }

      _selectedRegionImage = null;
      singleFieldController.clear();
      await fetchRows();
    } catch (e) {
      showError('Ошибка сохранения данных: $e');
    } finally {
      setState(() {
        _uploadingRegionImage = false;
      });
    }
  }

  @override
  Widget buildBody(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final imageWidth = screenWidth * 2 / 3;

    Widget regionImageWidget;
    if (_selectedRegionImage != null) {
      regionImageWidget = Image.file(_selectedRegionImage!, fit: BoxFit.contain);
    } else if (_regionImageUrl != null && _regionImageUrl!.startsWith('http')) {
      regionImageWidget = Image.network(_regionImageUrl!, fit: BoxFit.contain);
    } else {
      regionImageWidget = Container(
        color: Colors.grey.shade300,
        height: imageWidth * 2 / 3,
        width: imageWidth,
        child: Center(
          child: Text('Герб не выбран', style: TextStyle(color: Colors.grey.shade600)),
        ),
      );
    }

    Widget buttonChild;
    if (_uploadingRegionImage) {
      buttonChild = const CircularProgressIndicator(color: Colors.white);
    } else {
      buttonChild = Text(editingRowId == null ? 'Добавить' : 'Сохранить');
    }

    Widget contentWidget;
    if (isLoading) {
      contentWidget = const Center(child: CircularProgressIndicator());
    } else {
      if (rows.isEmpty) {
        contentWidget = Center(child: Text('Список ${widget.entityName} пуст'));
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
          onPressed: _uploadingRegionImage ? null : _pickRegionImage,
          child: const Text('Выбрать изображение герба'),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: imageWidth,
          child: regionImageWidget,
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
          onPressed: _uploadingRegionImage ? null : () => addOrUpdateRow({}),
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
