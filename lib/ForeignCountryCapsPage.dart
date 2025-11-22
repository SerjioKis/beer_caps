import 'package:flutter/material.dart';
import 'Country.dart';

// Экран-заглушка для показа коллекции пробок любой страны кроме России
class ForeignCountryCapsPage extends StatelessWidget {
  final Country country;
  const ForeignCountryCapsPage({super.key, required this.country});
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
