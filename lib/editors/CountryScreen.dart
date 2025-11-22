import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'BaseEditorScreen.dart';

// Экран добавления или редактирования страны
class CountryScreen extends BaseEditorScreen {
  const CountryScreen({super.key, required super.supabase})
      : super(
          tableName: 'country',
          idColumn: 'id_country',
          nameColumn: 'country_name',
          titleAdd: 'Добавить страну',
          titleEdit: 'Редактировать страну',
          entityName: 'страна',
        );
  @override
  State<CountryScreen> createState() => _CountryScreenState();
}

class _CountryScreenState extends BaseEditorScreenState<CountryScreen> {
  File? _selectedFlagImage;
  String? _flagImageUrl; // Публичный URL флага
  bool _uploadingFlagImage = false;

  Future<void> _pickFlagImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFlagImage = File(result.files.single.path!);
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
    // Загружаем публичный URL изображения из поля country_img
    _flagImageUrl = row['country_img'];
    _selectedFlagImage = null; // Сброс выбранного файла, т.к. мы загружаем из сети
  }

  @override
  void onCancelEditing() {
    super.onCancelEditing();
    _flagImageUrl = null;
    _selectedFlagImage = null;
  }

  @override
  Future<void> addOrUpdateRow(Map<String, dynamic> extraFields) async {
    setState(() {
      _uploadingFlagImage = true;
    });

    String? imageUrl = _flagImageUrl;

    try {
      if (_selectedFlagImage != null) {
        final fileName = sanitizeFileName(_selectedFlagImage!.path);
        final bytes = await _selectedFlagImage!.readAsBytes();

        // Загружаем файл в бакет 'country_img'
        final uploadedPath = await widget.supabase.storage.from('country_img').uploadBinary(fileName, bytes);

        // Убираем из пути бакет 'country_img/', чтобы не дублировать в URL
        String normalizedPath = uploadedPath;
        if (uploadedPath.startsWith('country_img/')) {
          normalizedPath = uploadedPath.substring('country_img/'.length);
        }

        // Получаем публичный URL файла
        final publicUrl = widget.supabase.storage.from('country_img').getPublicUrl(normalizedPath);
        imageUrl = publicUrl;
      }

      final dataToSave = {
        widget.nameColumn: singleFieldController.text.trim(),
        'country_img': imageUrl,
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
        _flagImageUrl = null;
      }

      _selectedFlagImage = null;
      singleFieldController.clear();
      await fetchRows();
    } catch (e) {
      showError('Ошибка сохранения данных: $e');
    } finally {
      setState(() {
        _uploadingFlagImage = false;
      });
    }
  }

  @override
  Widget buildBody(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final imageWidth = screenWidth * 2 / 3;
    final imageHeight = imageWidth * 2 / 3;

    Widget flagImageWidget;
    if (_selectedFlagImage != null) {
      flagImageWidget = Image.file(_selectedFlagImage!, fit: BoxFit.contain);
    } else if (_flagImageUrl != null && _flagImageUrl!.startsWith('http')) {
      flagImageWidget = Image.network(_flagImageUrl!, fit: BoxFit.contain);
    } else {
      flagImageWidget = Container(
        color: Colors.grey.shade300,
        child: Center(
          child: Text('Флаг не выбран', style: TextStyle(color: Colors.grey.shade600)),
        ),
      );
    }

    Widget buttonChild;
    if (_uploadingFlagImage) {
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
          onPressed: _uploadingFlagImage ? null : _pickFlagImage,
          child: const Text('Выбрать изображение флага'),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: imageWidth,
          height: imageHeight,
          child: flagImageWidget,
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
          onPressed: _uploadingFlagImage ? null : () => addOrUpdateRow({}),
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
