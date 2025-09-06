import 'package:flutter/material.dart';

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
    background: Color(0xFFFFF3E0),
    onBackground: Colors.brown,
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

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Коллекция пробок',
    theme: orangeBrownTheme,
    home: const CountriesPage(),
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
  });
}

class CountriesPage extends StatelessWidget {
  const CountriesPage({Key? key}) : super(key: key);

  static const List<Country> countries = [
    Country(
      name: 'Россия',
      flagAsset: 'assets/flags/ru.png',
      regions: [], // Для России регионы выводятся отдельно
    ),
    Country(
      name: 'Германия',
      flagAsset: 'assets/flags/de.png',
      regions: [],
    ),
    Country(
      name: 'Бельгия',
      flagAsset: 'assets/flags/be.png',
      regions: [],
    ),
    Country(
      name: 'Чехия',
      flagAsset: 'assets/flags/cz.png',
      regions: [],
    ),
    Country(
      name: 'США',
      flagAsset: 'assets/flags/us.png',
      regions: [],
    ),
    Country(
      name: 'Великобритания',
      flagAsset: 'assets/flags/gb.png',
      regions: [],
    ),
  ];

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
                MaterialPageRoute(builder: (_) => const ManagementPage()),
              );
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: countries.length,
        itemBuilder: (context, index) {
          final country = countries[index];
          return ListTile(
            leading: SizedBox(
              width: 40,
              height: 30,
              child: Image.asset(country.flagAsset, fit: BoxFit.contain),
            ),
            title: Text(country.name, style: Theme.of(context).textTheme.titleLarge),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              if (country.name == 'Россия') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RussiaRegionsPage()),
                );
              } else {
                // Для всех других стран сразу показать страну
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CountryCapsPage(country: country)),
                );
              }
            },
          );
        },
      ),
    );
  }
}

class ManagementPage extends StatelessWidget {
  const ManagementPage({Key? key}) : super(key: key);

  Widget _buildActionButton(BuildContext context, String text, String message) {
    return FractionallySizedBox(
      widthFactor: 0.75,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
          },
          child: Text(text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Управление коллекцией')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildActionButton(context, 'Добавить / удалить страну', 'Добавление или удаление страны в разработке'),
            _buildActionButton(context, 'Добавить / удалить регион', 'Добавление или удаление региона в разработке'),
            _buildActionButton(context, 'Добавить / удалить бренд', 'Добавление или удаление бренда в разработке'),
            _buildActionButton(context, 'Добавить / удалить пробку', 'Добавление или удаление пробки в разработке'),
          ],
        ),
      ),
    );
  }
}

// Ниже неизменяемые классы из вашего проекта:

class RussiaRegionsPage extends StatefulWidget {
  const RussiaRegionsPage({Key? key}) : super(key: key);

  @override
  _RussiaRegionsPageState createState() => _RussiaRegionsPageState();
}

class _RussiaRegionsPageState extends State<RussiaRegionsPage> {
  final List<Map<String, String>> regions = const [
    {'name': 'Москва', 'image': 'moscow.png'},
    {'name': 'Санкт-Петербург', 'image': 'piter.png'},
    {'name': 'Новосибирск', 'image': 'novosib.png'},
    {'name': 'Казань', 'image': 'tatarstan.png'},
    {'name': 'Екатеринбург', 'image': 'sverdlovsk.png'},
    {'name': 'Нижний Новгород', 'image': 'nnovgorod.png'},
    {'name': 'Челябинск', 'image': 'chelyabinsk.png'},
    {'name': 'Самара', 'image': 'samara.png'},
    {'name': 'Омск', 'image': 'omsk.png'},
    {'name': 'Ростов-на-Дону', 'image': 'rostov-nd.png'},
  ];

  String? _selectedRegionImage;

  final Map<String, List<Map<String, String>>> regionBrands = const {
    'Москва': [
      {'name': 'Эфес', 'image': 'efes.png'},
      {'name': 'Москворецкий ПЗ', 'image': 'moskvoretskiy.png'},
      {'name': 'Очаково', 'image': 'ochakovo.png'},
      {'name': 'Хамовники', 'image': 'khamovniki.png'},
      {'name': 'ПЗ Останкинский', 'image': 'ostankinskiy.png'},
      {'name': 'Новая Медоварня', 'image': 'novaya_medovarnya.png'},
      {'name': 'Бадаевское', 'image': 'badaevskoe.png'},
      {'name': 'Московская ПК', 'image': 'moskovskaya_pk.png'},
      {'name': 'Клинское', 'image': 'klinskoe.png'},
      {'name': 'Волковская Пивоварня', 'image': 'volkovskaya_pivovarnya.png'},
      {'name': 'Довгань', 'image': 'dovgan.png'},
      {'name': 'Ранова', 'image': 'ranova.png'},
    ],
  };

  final Map<String, List<String>> brandBeers = const {
    'Эфес': ['dummy', 'dummy', 'dummy'],
  };

  void _openBrandSelection(String regionName) {
    final brands = regionBrands[regionName] ?? [];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BrandSelectionPage(
          regionName: regionName,
          brands: brands,
          brandBeers: brandBeers,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Регионы России'),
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
            final regionName = region['name']!;
            final isSelected = region['image'] == _selectedRegionImage;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedRegionImage = isSelected ? null : region['image'];
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Выбран регион: $regionName')),
                );
                _openBrandSelection(regionName);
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
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Image.asset(
                    'assets/russia_region/${region['image']}',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class BrandSelectionPage extends StatelessWidget {
  final String regionName;
  final List<Map<String, String>> brands;
  final Map<String, List<String>> brandBeers;

  const BrandSelectionPage({
    Key? key,
    required this.regionName,
    required this.brands,
    required this.brandBeers,
  }) : super(key: key);

  void _openBeerCollection(BuildContext context, String brandName) {
    final beers = brandBeers[brandName] ?? [];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BeerCollectionPage(brandName: brandName, beers: beers),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Бренды - $regionName'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.builder(
          itemCount: brands.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.0,
          ),
          itemBuilder: (context, index) {
            final brand = brands[index];
            final brandName = brand['name']!;
            return GestureDetector(
              onTap: () => _openBeerCollection(context, brandName),
              child: Container(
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
                    'assets/russia_brands/${brand['image']}',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class BeerCollectionPage extends StatelessWidget {
  final String brandName;
  final List<String> beers;

  const BeerCollectionPage({
    Key? key,
    required this.brandName,
    required this.beers,
  }) : super(key: key);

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