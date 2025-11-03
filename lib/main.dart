import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as path;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:auto_size_text/auto_size_text.dart';

final ThemeData orangeBrownTheme = ThemeData(
  primaryColor: const Color(0xFFBF6B00),
  scaffoldBackgroundColor: const Color(0xFFFFF3E0),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFFBF6B00),
    foregroundColor: Colors.white,
    centerTitle: true,
  ),
  colorScheme: const ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFFBF6B00),
    onPrimary: Colors.white,
    secondary: Color(0xFF6B4C00),
    onSecondary: Colors.white,
    error: Colors.red,
    onError: Colors.white,
    surface: Color(0xFFFFF3E0),
    onSurface: Colors.brown,
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: Color(0xFFBF6B00),
    foregroundColor: Colors.white,
  ),
  buttonTheme: const ButtonThemeData(
    buttonColor: Color(0xFFBF6B00),
    textTheme: ButtonTextTheme.primary,
  ),
  textTheme: const TextTheme(
    bodyMedium: TextStyle(color: Colors.brown),
    titleLarge: TextStyle(color: Colors.brown, fontWeight: FontWeight.bold),
  ),
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://qvxtqiirsccohtptjiqu.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InF2eHRxaWlyc2Njb2h0cHRqaXF1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTcwMDQ1NTUsImV4cCI6MjA3MjU4MDU1NX0.wBPZi_jHyboBSIOYlbwWfDzHdgOMF1BQqz83oaePiVc',
  );
  final supabaseClient = Supabase.instance.client;
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Коллекция пробок',
    theme: orangeBrownTheme,
    home: CountriesPage(supabase: supabaseClient),
  ));
}

class Country {
  final String name;
  final String flagAsset;
  final List<String> regions;
  const Country({
    required this.name,
    required this.flagAsset,
    required this.regions,
    String? flagUrl,
  });
}

// Главный экран - список стран
class CountriesPage extends StatefulWidget {
  final SupabaseClient supabase;
  const CountriesPage({Key? key, required this.supabase}) : super(key: key);

  @override
  _CountriesPageState createState() => _CountriesPageState();
}

class _CountriesPageState extends State<CountriesPage> {
  List<Map<String, dynamic>> countries = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCountries();
  }

  Future<void> fetchCountries() async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await widget.supabase
          .from('country')
          .select('country_name, country_img');

      if (!mounted) return;  // Проверяем, что виджет еще в дереве
      setState(() {
        countries = response.cast<Map<String, dynamic>>();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;  // Проверяем mounted и здесь тоже
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка загрузки стран: $e')),
      );
    }
  }

  void openCountryDetails(Map<String, dynamic> country) {
    String countryName = country['country_name'] ?? '';
    String? flagUrl = country['country_img'] as String?;

    if (countryName.toLowerCase() == 'россия') {
      // Перейти на экран регионов России
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RussiaRegionsPage(supabase: widget.supabase),
        ),
      );
    } else {
      // Перейти на экран деталей страны с передачей объекта Country
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CountryCapsPage(
            country: Country(name: countryName, flagUrl: flagUrl, flagAsset: '', regions: []),
          ),
        ),
      );
    }
  }

  Widget bodyWidget() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    } else {
      return ListView.builder(
        itemCount: countries.length,
        itemBuilder: (context, index) {
          final country = countries[index];
          final flagUrl = country['country_img'] as String?;

          Widget leadingWidget;
          if (flagUrl != null && flagUrl.isNotEmpty) {
            leadingWidget = Image.network(
              flagUrl,
              width: 40,
              height: 30,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 40,
                  height: 30,
                  color: Colors.grey.shade300,
                  child: const Center(
                    child: Icon(Icons.broken_image, size: 20),
                  ),
                );
              },
            );
          } else {
            leadingWidget = Container(
              width: 40,
              height: 30,
              color: Colors.grey.shade300,
              child: const Center(
                child: Text(
                  'Нет\nфлага',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ),
            );
          }

          return ListTile(
            leading: leadingWidget,
            title: Text(country['country_name'] ?? 'Без названия'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => openCountryDetails(country),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Коллекция пробок'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Управление коллекцией',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => CollectionManagementScreen(supabase: widget.supabase)),
              );
            },
          ),
        ],
      ),
      body: bodyWidget(),
    );
  }
}

// Экран управления коллекцией (добавление или изменение элементов коллекции)
class CollectionManagementScreen extends StatelessWidget {
  final SupabaseClient supabase;
  const CollectionManagementScreen({Key? key, required this.supabase}) : super(key: key);

  final List<Map<String, String>> tables = const [
    {'name': 'Страны', 'table': 'country'},
    {'name': 'Регионы', 'table': 'region'},
    {'name': 'Пивные бренды', 'table': 'beer_brand'},
    {'name': 'Пивные крышки', 'table': 'beer_caps'},
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = screenWidth * 2 / 3;
    return Scaffold(
      appBar: AppBar(title: const Text('Управление коллекцией')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: tables.map((table) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: SizedBox(
                width: buttonWidth,
                child: ElevatedButton(
                  child: Text('Редактировать ${table['name']}'),
                  onPressed: () {
                    switch (table['table']) {
                      case 'country':
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) =>
                                  CountryScreen(supabase: supabase)),
                        );
                        break;
                      case 'region':
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) =>
                                  RegionScreen(supabase: supabase)),
                        );
                        break;
                      case 'beer_brand':
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) =>
                                  BeerBrandScreen(supabase: supabase)),
                        );
                        break;
                      case 'beer_caps':
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) =>
                                  BeerCapsScreen(supabase: supabase)),
                        );
                        break;
                    }
                  },
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// Шаблон экранов редактирования
abstract class BaseEditorScreen extends StatefulWidget {
  final SupabaseClient supabase;
  final String tableName;
  final String idColumn;
  final String nameColumn;
  final String titleAdd;
  final String titleEdit;
  final String entityName;
  const BaseEditorScreen({
    super.key,
    required this.supabase,
    required this.tableName,
    required this.idColumn,
    required this.nameColumn,
    required this.titleAdd,
    required this.titleEdit,
    required this.entityName,
  });
}

abstract class BaseEditorScreenState<T extends BaseEditorScreen>
    extends State<T> {
  final TextEditingController singleFieldController = TextEditingController();
  List<Map<String, dynamic>> rows = [];
  String? editingRowId;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchRows();
  }

  @override
  void dispose() {
    singleFieldController.dispose();
    super.dispose();
  }

  Future<void> fetchRows() async {
    setState(() {
      isLoading = true;
    });
    try {
      final data = await widget.supabase.from(widget.tableName).select() as List<dynamic>;
      final list = data.map((e) => Map<String, dynamic>.from(e)).toList();
      setState(() {
        rows = list;
        editingRowId = null;
        singleFieldController.clear();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showError('Ошибка загрузки данных: $e');
    }
  }

  Future<void> addOrUpdateRow(Map<String, dynamic> extraFields) async {
    final name = singleFieldController.text.trim();
    if (name.isEmpty) return;
    try {
      final dataToSave = {
        widget.nameColumn: name,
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
      }
      singleFieldController.clear();
      await fetchRows();
    } catch (e) {
      _showError('Ошибка сохранения данных: $e');
    }
  }

  Future<void> deleteRow(String id) async {
    try {
      await widget.supabase.from(widget.tableName).delete().eq(widget.idColumn, id);
      if (editingRowId == id) {
        singleFieldController.clear();
        editingRowId = null;
      }
      await fetchRows();
    } catch (e) {
      _showError('Ошибка удаления данных: $e');
    }
  }

  void startEditing(Map<String, dynamic> row) {
    setState(() {
      editingRowId = row[widget.idColumn]?.toString();
      singleFieldController.text = row[widget.nameColumn] ?? '';
      onStartEditing(row);
    });
  }

  void onStartEditing(Map<String, dynamic> row) {}

  void cancelEditing() {
    setState(() {
      editingRowId = null;
      singleFieldController.clear();
      onCancelEditing();
    });
  }

  void onCancelEditing() {}

  void _showError(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Widget buildBody(BuildContext context) {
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
        TextField(
          controller: singleFieldController,
          decoration: InputDecoration(
            labelText: widget.entityName,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () => addOrUpdateRow({}),
          child: Text(editingRowId == null ? 'Добавить' : 'Сохранить'),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: contentWidget,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(editingRowId == null ? widget.titleAdd : widget.titleEdit),
        actions: [
          if (editingRowId != null)
            IconButton(icon: const Icon(Icons.cancel), onPressed: cancelEditing),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: buildBody(context),
      ),
    );
  }
}

// Экран добавления или редактирования страны
class CountryScreen extends BaseEditorScreen {
  const CountryScreen({super.key, required SupabaseClient supabase})
      : super(
          supabase: supabase,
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
      _showError('Ошибка сохранения данных: $e');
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

// Экран добавления или редактирования региона России
class RegionScreen extends BaseEditorScreen {
  const RegionScreen({super.key, required SupabaseClient supabase})
      : super(
          supabase: supabase,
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
      _showError('Ошибка сохранения данных: $e');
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

// Экран добавления или редактирования пивного бренда выбранного региона России
class BeerBrandScreen extends BaseEditorScreen {
  const BeerBrandScreen({super.key, required SupabaseClient supabase})
      : super(
          supabase: supabase,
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
      _showError(e.toString());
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

// Экран добавления или редактирования пивной пробки
class BeerCapsScreen extends BaseEditorScreen {
  const BeerCapsScreen({super.key, required SupabaseClient supabase})
      : super(
          supabase: supabase,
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

// Экран выбора региона России
class RussiaRegionsPage extends StatefulWidget {
  final SupabaseClient supabase;
  const RussiaRegionsPage({Key? key, required this.supabase}) : super(key: key);
  @override
  _RussiaRegionsPageState createState() => _RussiaRegionsPageState();
}

// Экран выбора региона России с подгрузкой брендов по выбранному региону
class _RussiaRegionsPageState extends State<RussiaRegionsPage> {
  List<Map<String, dynamic>> regions = [];
  bool isLoading = true;

  String? _selectedRegionImage;

  @override
  void initState() {
    super.initState();
    fetchRegions();
  }

  Future<void> fetchRegions() async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await widget.supabase
        .from('region')
        .select('id_region, region_name, region_img');

      final List<Map<String, dynamic>> loadedRegions = response.cast<Map<String, dynamic>>();

      // Сортировка по region_name по алфавиту (русский алфавит)
      loadedRegions.sort((a, b) {
        final nameA = (a['region_name'] ?? '') as String;
        final nameB = (b['region_name'] ?? '') as String;
        return nameA.toLowerCase().compareTo(nameB.toLowerCase());
      });

      setState(() {
        regions = loadedRegions;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ошибка загрузки регионов'))
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _openBrandSelection(Map<String, dynamic> region) async {
    final String regionName = region['region_name'] ?? '';
    final String regionId = region['id_region'].toString();

    try {
      // 1. Запрос к таблице relations для получения id брендов по id_region
      final relationsResponse = await widget.supabase
          .from('relations')
          .select('id_brand')
          .eq('id_region', regionId);

      List brandIds = (relationsResponse as List).map((e) => e['id_brand'].toString()).toList();

      if (brandIds.isEmpty) {
        // Если бренд по региону нет, передаем пустой список
        brandIds = [];
      }

      // 2. Запрос брендов по списку id_brand в таблице brands
      final brandsResponse = await widget.supabase
          .from('beer_brand')
          .select('id_brand, brand_name, brand_img')
          .filter('id_brand', 'in', '(${brandIds.join(",")})');


      // Преобразуем в список Map<String, String> для BrandSelectionPage
      List<Map<String, String>> brands = (brandsResponse as List).map((b) {
        return {
          'id_brand': b['id_brand'].toString(),
          'name': b['brand_name'].toString(),
          'image': b['brand_img'].toString(),
        };
      }).toList();

      // 3. Переход на экран выбора бренда с передачей списка брендов региона
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RegionBrandsCapsPage(
            regionId: regionId,
            regionName: regionName,
            supabase: widget.supabase,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка загрузки брендов: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Выбор региона России')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Выбор региона России'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.builder(
          itemCount: regions.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.0,
          ),
          itemBuilder: (context, index) {
            final region = regions[index];
            final regionName = region['region_name'] ?? '';
            final imgUrl = region['region_img'];
            final isSelected = region['region_img'] == _selectedRegionImage;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedRegionImage = isSelected ? null : region['region_img'];
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Выбран регион: $regionName')),
                );
                _openBrandSelection(region);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected ? Colors.orange.shade100 : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? Colors.deepOrange : Colors.grey.shade300,
                    width: 2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(1, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(8),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxHeight = constraints.maxHeight;
                    final maxWidth = constraints.maxWidth;

                    // Область для текста занимает примерно 25%, остальное для изображения
                    final textHeight = maxHeight * 0.25;
                    final imageHeight = maxHeight - textHeight;
                    final imageWidth = maxWidth * 0.75;

                    Widget _buildRegionImage(String? imgUrl, double width, double height) {
                      if (imgUrl != null && imgUrl.isNotEmpty) {
                        return Image.network(
                          imgUrl,
                          width: width,
                          height: height.clamp(40.0, double.infinity),
                          fit: BoxFit.contain,
                        );
                      } else {
                        return Container(
                          width: width,
                          height: height.clamp(40.0, double.infinity),
                          color: Colors.grey.shade300,
                          child: Center(
                            child: Text(
                              'Нет изображения',
                              style: TextStyle(color: Colors.grey.shade600),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }
                    }

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildRegionImage(imgUrl, imageWidth, imageHeight),
                        SizedBox(
                          height: textHeight,
                          child: AutoSizeText(
                            regionName,
                            style: TextStyle(
                              color: Colors.orange.shade800,
                              fontWeight: FontWeight.bold,
                            ),
                            wrapWords: true,
                            overflowReplacement: Text(
                              regionName,
                              style: TextStyle(
                                color: Colors.orange.shade800,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// Экран показа пробок брендов выбранного региона России
class RegionBrandsCapsPage extends StatefulWidget {
  final String regionId;
  final String regionName;
  final SupabaseClient supabase;

  const RegionBrandsCapsPage({
    Key? key,
    required this.regionId,
    required this.regionName,
    required this.supabase,
  }) : super(key: key);

  @override
  _RegionBrandsCapsPageState createState() => _RegionBrandsCapsPageState();
}

class _RegionBrandsCapsPageState extends State<RegionBrandsCapsPage> {
  List<Map<String, dynamic>> brandsWithCaps = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBrandsAndCaps();
  }

  Future<void> fetchBrandsAndCaps() async {
    setState(() {
      isLoading = true;
    });

    try {
      // 1. Получаем бренды для региона из relations
      final relationsResponse = await widget.supabase
          .from('relations')
          .select('id_brand')
          .eq('id_region', widget.regionId);
      final brandIds = (relationsResponse as List)
          .map((e) => e['id_brand'].toString())
          .toList();

      if (brandIds.isEmpty) {
        setState(() {
          brandsWithCaps = [];
          isLoading = false;
        });
        return;
      }

      // 2. Получаем данные брендов из beer_brand
      final brandsResponse = await widget.supabase
          .from('beer_brand')
          .select('id_brand, brand_name, brand_img')
          .filter('id_brand', 'in', '(${brandIds.join(",")})');

      List<Map<String, dynamic>> combinedList = [];

      // 3. Для каждого бренда получаем пробки по региону и бренду
      for (var brand in brandsResponse) {
        final capsResponse = await widget.supabase
            .from('beer_caps')
            .select('id_beercaps, image_url')
            .eq('region_id', widget.regionId)
            .eq('brand_id', brand['id_brand']);

        combinedList.add({
          'brand': brand,
          'caps': capsResponse,
        });
      }

      setState(() {
        brandsWithCaps = combinedList;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ошибка загрузки данных: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.regionName)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.regionName)),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: brandsWithCaps.length,
        separatorBuilder: (_, __) => Divider(color: Color(0xFF6B4C00)),
        itemBuilder: (context, index) {
          final brand = brandsWithCaps[index]['brand'];
          final caps = brandsWithCaps[index]['caps'] as List<dynamic>;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (brand['brand_img'] != null && brand['brand_img'].isNotEmpty)
                    Image.network(
                      brand['brand_img'],
                      width: 60,
                      height: 60,
                      fit: BoxFit.contain,
                    )
                  else
                    Container(
                      width: 40,
                      height: 40,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.image_not_supported),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      brand['brand_name'] ?? '',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      softWrap: true,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: caps.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (context, capIndex) {
                  final cap = caps[capIndex];

                  Widget capImage() {
                    if (cap['image_url'] != null && cap['image_url'].isNotEmpty) {
                      return Image.network(
                        cap['image_url'],
                        fit: BoxFit.contain,
                      );
                    } else {
                      return Center(
                        child: Text(
                          'Без изображения',
                          style: TextStyle(color: Colors.grey.shade600),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }
                  }

                  return GestureDetector(
                    onTap: () {
                      // Открыть экран полной информации о пробке
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BeerCapDetailsPage(
                            beerCapData: cap,
                            supabase: widget.supabase,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                        color: Colors.white,
                      ),
                      child: capImage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }
}

class BeerCapDetailsPage extends StatelessWidget {
  final Map<String, dynamic> beerCapData;
  final SupabaseClient supabase;

  const BeerCapDetailsPage({
    Key? key,
    required this.beerCapData,
    required this.supabase,
  }) : super(key: key);

  Future<Map<String, dynamic>?> fetchFullCapDetails() async {
    final id = beerCapData['id_beercaps'];
    final response = await supabase
        .from('beer_caps')
        .select('id_beercaps, image_url, country_id, region_id, brand_id, country(country_name, country_img), region(region_name, region_img), beer_brand(brand_name, brand_img)')
        .eq('id_beercaps', id)
        .maybeSingle();

    if (response != null) {
      return Map<String, dynamic>.from(response);
    }
    return null;
  }

  Widget _buildInfoRow(String? imgUrl, String text) {
    const double iconSize = 48;
    return Row(
      children: [
        if (imgUrl != null && imgUrl.isNotEmpty)
          Image.network(
            imgUrl,
            width: iconSize,
            height: iconSize,
            fit: BoxFit.contain,
          )
        else
          Container(
            width: iconSize,
            height: iconSize,
            color: Colors.grey.shade300,
            child: const Icon(Icons.image_not_supported, size: 16),
          ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // ширина экрана для вычисления размера изображения
    final screenWidth = MediaQuery.of(context).size.width;
    final imageWidth = screenWidth * 0.75;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Детали пробки'),
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: fetchFullCapDetails(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('Информация недоступна'));
          }

          final cap = snapshot.data!;
          final imageUrl = cap['image_url'] as String? ?? '';

          // Получаем данные страны, региона, бренда с учетом возможных null
          final country = cap['country'] as Map<String, dynamic>?;
          final region = cap['region'] as Map<String, dynamic>?;
          final brand = cap['beer_brand'] as Map<String, dynamic>?;

          Widget beerCapImage() {
            if (imageUrl.isNotEmpty) {
              return Image.network(imageUrl, fit: BoxFit.contain);
            } else {
              return Container(
                color: Colors.grey.shade300,
                child: const Center(child: Text('Нет изображения')),
              );
            }
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                Container(
                  width: imageWidth,
                  height: imageWidth,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade400, width: 2),
                  ),
                  clipBehavior: Clip.hardEdge,
                  child: beerCapImage(),
                ),
                const SizedBox(height: 16),
                if (country != null)
                  _buildInfoRow(
                    country['country_img'] as String?,
                    country['country_name'] as String? ?? '',
                  ),
                const SizedBox(height: 12),
                if (country != null &&
                    (country['country_name']?.toString().toLowerCase() == 'россия') &&
                    region != null)
                  _buildInfoRow(
                    region['region_img'] as String?,
                    region['region_name'] as String? ?? '',
                  ),
                if (country != null &&
                    (country['country_name']?.toString().toLowerCase() == 'россия') &&
                    region != null)
                  const SizedBox(height: 12),
                if (brand != null)
                  _buildInfoRow(
                    brand['brand_img'] as String?,
                    brand['brand_name'] as String? ?? '',
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/*
// Экран показа коллекции пробок Россия->Регион->Бренд
class BeerCollectionPage extends StatelessWidget {
  final String brandName;
  final List<String> beers;
  const BeerCollectionPage({Key? key, required this.brandName, required this.beers})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Пробки - $brandName'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.builder(
          itemCount: beers.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.0,
          ),
          itemBuilder: (context, index) {
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(1, 2),
                  ),
                ],
                color: Colors.white,
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Image.asset(
                  'assets/0.png',
                  fit: BoxFit.contain,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
*/

// Экран-заглушка для показа коллекции пробок любой страны кроме России
class CountryCapsPage extends StatelessWidget {
  final Country country;
  const CountryCapsPage({Key? key, required this.country}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Пробки - ${country.name}'),
      ),
      body: Center(
        child: Text(
          'Здесь будет показана коллекция пробок для страны ${country.name}.',
          style: const TextStyle(fontSize: 18),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
