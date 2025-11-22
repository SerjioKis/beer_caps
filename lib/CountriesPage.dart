import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'CollectionManagementScreen.dart';
import 'Country.dart';
import 'ForeignCountryCapsPage.dart';
import 'RussianRegionsPage.dart';

// Главный экран - список стран
class CountriesPage extends StatefulWidget {
  final SupabaseClient supabase;
  const CountriesPage({super.key, required this.supabase});

  @override
  CountriesPageState createState() => CountriesPageState();
}

class CountriesPageState extends State<CountriesPage> {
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
          builder: (context) => RussianRegionsPage(supabase: widget.supabase),
        ),
      );
    } else {
      // Перейти на экран деталей страны с передачей объекта Country
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ForeignCountryCapsPage(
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
