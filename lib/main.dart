import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'CountriesPage.dart';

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
