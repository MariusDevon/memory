import 'package:flutter/material.dart';
import 'package:memory/features/timeline/presentation/timeline_screen.dart';

void main() {
  runApp(const TimelineApp());
}

class TimelineApp extends StatelessWidget {
  const TimelineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Technology Timeline',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B6FA8),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF030A1A),
      ),
      home: const TimelineScreen(),
    );
  }
}
