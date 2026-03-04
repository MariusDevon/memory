import 'package:flutter/material.dart';
import 'package:memory/features/palace/presentation/home_screen.dart';

void main() {
  runApp(const MemoryPalaceApp());
}

class MemoryPalaceApp extends StatelessWidget {
  const MemoryPalaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memory Palace',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B6FA8),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF030A1A),
      ),
      home: const HomeScreen(),
    );
  }
}
