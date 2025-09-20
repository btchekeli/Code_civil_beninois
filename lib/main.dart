// lib/main.dart

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:code_civic_app/services/db_service.dart';
import 'package:code_civic_app/screens/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await DbService.initDb();
  runApp(MyApp(db: db));
}

class MyApp extends StatefulWidget {
  final Database db;
  const MyApp({super.key, required this.db});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  double _fontSize = 16.0;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  void _changeFontSize(double delta) {
    setState(() {
      _fontSize = (_fontSize + delta).clamp(12.0, 24.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Code Civil des Béninois',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF0F0F0),
          elevation: 0,
          foregroundColor: Colors.black,
        ),
        cardColor: const Color(0xFFF0F0F0),
        listTileTheme: const ListTileThemeData(
          tileColor: Color(0xFFF0F0F0),
          textColor: Colors.black,
          subtitleTextStyle: TextStyle(color: Colors.grey),
          contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        ),
        dividerColor: Colors.grey[300],
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF1C1C1E),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2C2C2E),
          elevation: 0,
          foregroundColor: Colors.white,
        ),
        cardColor: const Color(0xFF2C2C2E),
        listTileTheme: const ListTileThemeData(
          tileColor: Color(0xFF2C2C2E),
          textColor: Colors.white,
          subtitleTextStyle: TextStyle(color: Colors.grey),
          contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        ),
        dividerColor: Colors.grey[800],
      ),
      themeMode: _themeMode,
      home: MainScreen(
        db: widget.db,
        toggleTheme: _toggleTheme,
        changeFontSize: _changeFontSize,
        fontSize: _fontSize,
      ),
    );
  }
}
