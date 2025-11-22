import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'editors/BeerBrandScreen.dart';
import 'editors/BeerCapsScreen.dart';
import 'editors/CountryScreen.dart';
import 'editors/RegionScreen.dart';

// Экран управления коллекцией (добавление или изменение элементов коллекции)
class CollectionManagementScreen extends StatelessWidget {
  final SupabaseClient supabase;
  const CollectionManagementScreen({super.key, required this.supabase});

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
