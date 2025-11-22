import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'BaseEditorScreen.dart';

// Экран добавления или редактирования пивной пробки
class BeerCapsScreen extends BaseEditorScreen {
  const BeerCapsScreen({super.key, required super.supabase})
      : super(
          tableName: 'beer_caps',
          idColumn: 'id_beercaps',
          nameColumn: 'image_url',
          titleAdd: 'Добавить пивную крышку',
          titleEdit: 'Изменить пивную крышку',
          entityName: 'Пивная крышка',
        );
  @override
  State<BeerCapsScreen> createState() => _BeerCapsScreenState();
}

class _BeerCapsScreenState extends BaseEditorScreenState<BeerCapsScreen> {
  List<Map<String, dynamic>> brandOptions = [];
  List<Map<String, dynamic>> regionOptions = [];
  List<Map<String, dynamic>> countryOptions = [];
  String? selectedBrandId;
  String? selectedRegionId;
  String? selectedCountryId;
  File? _selectedImageFile;
  String? _capImageUrl;
  bool _uploadingImage = false;

  @override
  void initState() {
    super.initState();
    _loadBrandOptions();
    _loadRegionOptions();
    _loadCountryOptions();
  }

  Future<void> _loadBrandOptions() async {
    final data = await widget.supabase.from('beer_brand').select('id_brand, brand_name');
    setState(() {
      brandOptions = (data as List).map((e) => Map<String, dynamic>.from(e)).toList();
    });
  }

  Future<void> _loadRegionOptions() async {
    final data = await widget.supabase.from('region').select('id_region, region_name');
    setState(() {
      regionOptions = (data as List).map((e) => Map<String, dynamic>.from(e)).toList();
    });
  }

  Future<void> _loadCountryOptions() async {
    final data = await widget.supabase.from('country').select('id_country, country_name');
    setState(() {
      countryOptions = (data as List).map((e) => Map<String, dynamic>.from(e)).toList();
    });
  }

  Future<void> _pickImage() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedImageFile = File(result.files.single.path!);
        _capImageUrl = null; // Сбрасываем публичный URL при загрузке нового файла
      });
    }
  }

  String sanitizeFileName(String original) {
    var baseName = path.basename(original);
    baseName = baseName.replaceAll(RegExp(r'[^\w.\-]'), '_');
    return '${DateTime.now().millisecondsSinceEpoch}_$baseName';
  }

  @override
  void onStartEditing(Map<String, dynamic> row) {
    selectedBrandId = row['brand_id']?.toString();
    selectedRegionId = row['region_id']?.toString();
    selectedCountryId = row['country_id']?.toString();
    singleFieldController.text = row['image_url'] ?? '';
    _selectedImageFile = null;

    final fullUrl = row['image_url'] as String?;
    if (fullUrl != null && fullUrl.isNotEmpty) {
      try {
        Uri uri = Uri.parse(fullUrl);
        String? relativePath;
        final segments = uri.pathSegments;
        final bucketIndex = segments.indexOf('beercaps');
        if (bucketIndex != -1 && bucketIndex + 1 < segments.length) {
          relativePath = segments.sublist(bucketIndex + 1).join('/');
        }
        if (relativePath != null) {
          final publicUrl = widget.supabase.storage.from('beercaps').getPublicUrl(relativePath);
          setState(() {
            _capImageUrl = publicUrl;
          });
          return;
        }
      } catch (e) {
        // Ошибка разбора URL, сбрасываем
      }
    }
    setState(() {
      _capImageUrl = null;
    });
  }

  @override
  void onCancelEditing() {
    selectedBrandId = null;
    selectedRegionId = null;
    selectedCountryId = null;
    singleFieldController.clear();
    _selectedImageFile = null;
    _capImageUrl = null;
  }

  @override
  Future<void> addOrUpdateRow(Map<String, dynamic> extraFields) async {
    if (selectedCountryId == null ||
        selectedRegionId == null ||
        selectedBrandId == null) {
      _showError('Пожалуйста, выберите страну, регион и бренд');
      return;
    }
    setState(() {
      _uploadingImage = true;
    });
    String imageUrl = singleFieldController.text.trim();
    try {
      if (_selectedImageFile != null) {
        final fileName = sanitizeFileName(_selectedImageFile!.path);
        final bytes = await _selectedImageFile!.readAsBytes();
        // Загружаем изображение в bucket beercaps
        await widget.supabase.storage.from('beercaps').uploadBinary(fileName, bytes);
        imageUrl = widget.supabase.storage.from('beercaps').getPublicUrl(fileName);
      } else if (_capImageUrl != null) {
        imageUrl = singleFieldController.text.trim();
      }
      final dataToSave = {
        'image_url': imageUrl.isEmpty ? '' : imageUrl,
        'country_id': selectedCountryId,
        'region_id': selectedRegionId,
        'brand_id': selectedBrandId,
        ...extraFields,
      };
      if (editingRowId == null) {
        await widget.supabase.from(widget.tableName).insert([dataToSave]);
      } else {
        await widget.supabase
            .from(widget.tableName)
            .update(dataToSave)
            .eq(widget.idColumn, editingRowId!);
      }

      // После добавления/обновления пивной пробки проверяем и добавляем связь регион-бренд в relations
      final existingRelations = await widget.supabase
          .from('relations')
          .select()
          .eq('id_region', selectedRegionId!)
          .eq('id_brand', selectedBrandId!)
          .limit(1);

      if ((existingRelations as List).isEmpty) {
        await widget.supabase.from('relations').insert({
          'id_region': selectedRegionId,
          'id_brand': selectedBrandId,
        });
      }
      _selectedImageFile = null;
      _capImageUrl = null;
      singleFieldController.clear();
      selectedCountryId = null;
      selectedRegionId = null;
      selectedBrandId = null;
      await fetchRows();
    } catch (e) {
      _showError('Ошибка сохранения данных: $e');
    } finally {
      setState(() {
        _uploadingImage = false;
      });
    }
  }

  @override
  Widget buildBody(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final imageSize = (screenWidth * 2 / 3 > 300) ? 300.0 : (screenWidth * 2 / 3);
    Widget imageWidget;
    if (_selectedImageFile != null) {
      imageWidget = Image.file(_selectedImageFile!, fit: BoxFit.contain);
    } else {
      if (_capImageUrl != null && _capImageUrl!.startsWith('http')) {
        imageWidget = Image.network(_capImageUrl!, fit: BoxFit.contain);
      } else {
        imageWidget = Container(
          color: Colors.grey.shade300,
          child: Center(
            child: Text(
              'Изображение не выбрано',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
        );
      }
    }

    Widget buttonChild;
    if (_uploadingImage) {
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
            String brandName = brandOptions.firstWhere(
              (b) => b['id_brand'].toString() == row['brand_id']?.toString(),
              orElse: () => {'brand_name': '-'},
            )['brand_name'];
            String regionName = regionOptions.firstWhere(
              (r) => r['id_region'].toString() == row['region_id']?.toString(),
              orElse: () => {'region_name': '-'},
            )['region_name'];
            String countryName = countryOptions.firstWhere(
              (c) => c['id_country'].toString() == row['country_id']?.toString(),
              orElse: () => {'country_name': '-'},
            )['country_name'];

            return ListTile(
              // Показать ID записи вместо URL
              title: Text('Пробка №${row[widget.idColumn] ?? ''}'),
              subtitle: Text(
                  'Пивной бренд: $brandName\nРегион: $regionName\nСтрана: $countryName'),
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
          onPressed: _pickImage,
          child: const Text('Выбрать изображение'),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: imageSize,
          height: imageSize,
          child: imageWidget,
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: selectedCountryId,
          decoration: const InputDecoration(labelText: 'Страна'),
          items: countryOptions
              .map((c) => DropdownMenuItem(
                    value: c['id_country'].toString(),
                    child: Text(c['country_name']),
                  ))
              .toList(),
          onChanged: (value) => setState(() => selectedCountryId = value),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: selectedRegionId,
          decoration: const InputDecoration(labelText: 'Регион'),
          items: regionOptions
              .map((r) => DropdownMenuItem(
                    value: r['id_region'].toString(),
                    child: Text(r['region_name']),
                  ))
              .toList(),
          onChanged: (value) => setState(() => selectedRegionId = value),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: selectedBrandId,
          decoration: const InputDecoration(labelText: 'Пивной бренд'),
          items: brandOptions
              .map((b) => DropdownMenuItem(
                    value: b['id_brand'].toString(),
                    child: Text(b['brand_name']),
                  ))
              .toList(),
          onChanged: (value) => setState(() => selectedBrandId = value),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: _uploadingImage ? null : () => addOrUpdateRow({}),
          child: buttonChild,
        ),
        const SizedBox(height: 20),
        Expanded(
          child: contentWidget,
        ),
      ],
    );
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }
}
