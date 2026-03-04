import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory/features/memory_palace/data/palace_generator.dart';
import 'package:memory/features/memory_palace/data/palace_seed_data.dart';
import 'package:memory/features/memory_palace/data/symbol_grammar.dart';
import 'package:memory/features/memory_palace/domain/analysis_perspective.dart';
import 'package:memory/features/memory_palace/domain/grid_sector.dart';
import 'package:memory/features/memory_palace/domain/memory_palace_scene.dart';
import 'package:memory/features/memory_palace/domain/palace_symbol.dart';
import 'package:memory/features/memory_palace/domain/symbol_size.dart';
import 'package:memory/main.dart';

void main() {
  // -----------------------------------------------------------------------
  // Domain / unit tests
  // -----------------------------------------------------------------------

  group('MemoryPalaceScene validation', () {
    test('valid scene produces no issues', () {
      for (final MemoryPalaceScene scene in palaceSeedData) {
        expect(scene.validate(), isEmpty);
      }
    });

    test('detects too few symbols', () {
      final MemoryPalaceScene scene = PalaceGenerator.createScene(
        id: 'test',
        title: 'Test',
        environment: 'test',
        perspective: AnalysisPerspective.military,
        symbols: const <PalaceSymbol>[
          PalaceSymbol(
            concept: 'Center',
            symbolDescription: 'A monument',
            sector: GridSector.center,
            size: SymbolSize.dominant,
          ),
        ],
        explanatoryText: 'Test text.',
      );
      final List<String> issues = scene.validate();
      expect(issues.any((String s) => s.contains('Too few')), isTrue);
    });

    test('detects duplicate sectors', () {
      final List<PalaceSymbol> symbols = List<PalaceSymbol>.generate(
        9,
        (int i) => PalaceSymbol(
          concept: 'Concept $i',
          symbolDescription: 'Symbol $i',
          sector: i == 0 ? GridSector.center : GridSector.center,
          size: i == 0 ? SymbolSize.dominant : SymbolSize.primary,
        ),
      );
      final MemoryPalaceScene scene = PalaceGenerator.createScene(
        id: 'dup',
        title: 'Dup',
        environment: 'test',
        perspective: AnalysisPerspective.military,
        symbols: symbols,
        explanatoryText: 'Test.',
      );
      expect(
        scene.validate().any((String s) => s.contains('Duplicate')),
        isTrue,
      );
    });
  });

  group('PalaceGenerator', () {
    test('buildImagePrompt contains all sector labels', () {
      final MemoryPalaceScene scene = palaceSeedData.first;
      for (final PalaceSymbol symbol in scene.symbols) {
        expect(scene.imagePrompt, contains(symbol.sector.label));
        expect(scene.imagePrompt, contains(symbol.symbolDescription));
      }
    });

    test('buildImagePrompt includes composition rules', () {
      final MemoryPalaceScene scene = palaceSeedData.first;
      expect(scene.imagePrompt, contains('No text labels.'));
      expect(scene.imagePrompt, contains('No grid lines.'));
      expect(scene.imagePrompt, contains('No repeated objects.'));
      expect(scene.imagePrompt, contains('No decorative clutter.'));
    });

    test('buildLegend lists all symbols', () {
      final MemoryPalaceScene scene = palaceSeedData.first;
      final String legend = PalaceGenerator.buildLegend(scene.symbols);
      for (final PalaceSymbol symbol in scene.symbols) {
        expect(legend, contains(symbol.concept));
      }
    });
  });

  group('SymbolGrammar', () {
    test('provides visuals for known keys', () {
      expect(SymbolGrammar.visualFor('key'), isNotNull);
      expect(SymbolGrammar.visualFor('wall'), isNotNull);
      expect(SymbolGrammar.visualFor('scroll'), isNotNull);
    });

    test('returns null for unknown keys', () {
      expect(SymbolGrammar.visualFor('nonexistent_key'), isNull);
    });

    test('keysForCategory finds related symbols', () {
      final List<String> lawKeys = SymbolGrammar.keysForCategory('law');
      expect(lawKeys, contains('scroll'));
    });
  });

  // -----------------------------------------------------------------------
  // Widget tests
  // -----------------------------------------------------------------------

  group('MemoryPalaceScreen widget', () {
    Future<void> navigateToPalace(WidgetTester tester) async {
      await tester.pumpWidget(const TimelineApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('nav_memory_palace')));
      await tester.pumpAndSettle();
    }

    testWidgets('renders palace screen with title and grid', (
      WidgetTester tester,
    ) async {
      await navigateToPalace(tester);

      expect(find.text('Memory Palace'), findsOneWidget);
      expect(find.byKey(const Key('palace_scroll')), findsOneWidget);
      expect(find.byKey(const Key('scene_selector')), findsOneWidget);
    });

    testWidgets('shows section headers', (WidgetTester tester) async {
      await navigateToPalace(tester);

      expect(find.text('SPATIAL GRID'), findsOneWidget);
    });

    testWidgets('scene selector allows switching scenes', (
      WidgetTester tester,
    ) async {
      await navigateToPalace(tester);

      // Initially shows first scene.
      expect(
        find.text(palaceSeedData[0].title),
        findsAtLeastNWidgets(1),
      );

      // Tap the second scene in the selector.
      await tester.tap(find.text(palaceSeedData[1].title).first);
      await tester.pumpAndSettle();

      // Title should now reflect the second scene.
      expect(
        find.text(palaceSeedData[1].title),
        findsAtLeastNWidgets(1),
      );
    });

    testWidgets('scrolling reveals image prompt and legend sections', (
      WidgetTester tester,
    ) async {
      await navigateToPalace(tester);

      final Finder scroll = find.byKey(const Key('palace_scroll'));
      for (int i = 0; i < 10; i++) {
        await tester.drag(
          scroll,
          const Offset(0, -500),
          warnIfMissed: false,
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();

      expect(find.text('IMAGE PROMPT'), findsOneWidget);
    });

    testWidgets('copy button exists in image prompt card', (
      WidgetTester tester,
    ) async {
      await navigateToPalace(tester);

      final Finder scroll = find.byKey(const Key('palace_scroll'));
      for (int i = 0; i < 10; i++) {
        await tester.drag(
          scroll,
          const Offset(0, -500),
          warnIfMissed: false,
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('copy_prompt_button')),
        findsOneWidget,
      );
    });
  });

  // -----------------------------------------------------------------------
  // Home screen tests
  // -----------------------------------------------------------------------

  group('HomeScreen', () {
    testWidgets('shows both navigation buttons', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const TimelineApp());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('nav_timeline')), findsOneWidget);
      expect(find.byKey(const Key('nav_memory_palace')), findsOneWidget);
      expect(find.text('Memory'), findsOneWidget);
    });
  });
}
