import 'package:flutter/material.dart';
import 'package:memory/features/memory_palace/presentation/memory_palace_screen.dart';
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
      home: const HomeScreen(),
    );
  }
}

/// Root screen with navigation to Timeline and Memory Palace features.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF030A1A),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'Memory',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: Color(0xFFF2F6FF),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Visual learning through spatial memory',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6A8AB0),
              ),
            ),
            const SizedBox(height: 48),
            _NavButton(
              key: const Key('nav_timeline'),
              icon: Icons.timeline,
              label: 'Technology Timeline',
              description: 'Interactive scroll-driven timeline',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const TimelineScreen(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _NavButton(
              key: const Key('nav_memory_palace'),
              icon: Icons.castle,
              label: 'Memory Palace',
              description: 'Symbolic memory-palace scenes',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const MemoryPalaceScreen(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    super.key,
    required this.icon,
    required this.label,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 280,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF0A1628),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF1B6FA8)),
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 28, color: const Color(0xFF4BA3FF)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFF2F6FF),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF6A8AB0),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Color(0xFF4BA3FF),
            ),
          ],
        ),
      ),
    );
  }
}
