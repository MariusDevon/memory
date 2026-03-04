import 'package:flutter_test/flutter_test.dart';
import 'package:memory/features/palace/data/palace_generator.dart';
import 'package:memory/features/palace/data/symbol_grammar.dart';
import 'package:memory/features/palace/data/text_splitter.dart';
import 'package:memory/features/palace/domain/grid_sector.dart';
import 'package:memory/features/palace/domain/palace_section.dart';
import 'package:memory/features/palace/domain/palace_session.dart';
import 'package:memory/features/palace/domain/palace_symbol.dart';
import 'package:memory/features/palace/domain/symbol_size.dart';

void main() {
  // -----------------------------------------------------------------------
  // GridSector tests
  // -----------------------------------------------------------------------

  group('GridSector', () {
    test('has 12 total sectors', () {
      expect(GridSector.values.length, 12);
    });

    test('spatialOnly has 9 sectors', () {
      expect(GridSector.spatialOnly.length, 9);
    });

    test('depthOnly has 3 sectors', () {
      expect(GridSector.depthOnly.length, 3);
    });

    test('walkOrder covers all 12 sectors', () {
      expect(GridSector.walkOrder.length, 12);
      expect(
        GridSector.walkOrder.toSet().length,
        12,
      );
    });
  });

  // -----------------------------------------------------------------------
  // PalaceSymbol serialisation
  // -----------------------------------------------------------------------

  group('PalaceSymbol', () {
    test('serialises to and from JSON', () {
      const PalaceSymbol symbol = PalaceSymbol(
        concept: 'Test concept',
        symbolDescription: 'A golden monument',
        sector: GridSector.center,
        size: SymbolSize.dominant,
        grammarKey: 'statue',
      );

      final Map<String, dynamic> json = symbol.toJson();
      final PalaceSymbol restored = PalaceSymbol.fromJson(json);

      expect(restored.concept, symbol.concept);
      expect(restored.symbolDescription, symbol.symbolDescription);
      expect(restored.sector, symbol.sector);
      expect(restored.size, symbol.size);
      expect(restored.grammarKey, symbol.grammarKey);
    });
  });

  // -----------------------------------------------------------------------
  // PalaceSession serialisation
  // -----------------------------------------------------------------------

  group('PalaceSession', () {
    test('serialises to and from JSON', () {
      final PalaceSession session = PalaceSession(
        id: 'test_1',
        rawText: 'Some pasted content about history.',
        createdAt: DateTime(2026, 3, 4),
        title: 'History Session',
        sections: <PalaceSection>[
          const PalaceSection(
            id: 'test_1_0',
            title: 'Section 1',
            bodyText: 'Body text here.',
            symbols: <PalaceSymbol>[
              PalaceSymbol(
                concept: 'Central idea',
                symbolDescription: 'A glowing monument',
                sector: GridSector.center,
                size: SymbolSize.dominant,
              ),
            ],
            environment: 'a desert landscape',
          ),
        ],
        status: SessionStatus.complete,
      );

      final Map<String, dynamic> json = session.toJson();
      final PalaceSession restored = PalaceSession.fromJson(json);

      expect(restored.id, session.id);
      expect(restored.rawText, session.rawText);
      expect(restored.title, session.title);
      expect(restored.status, SessionStatus.complete);
      expect(restored.sections.length, 1);
      expect(restored.sections.first.symbols.length, 1);
    });

    test('displayTitle falls back to first line of rawText', () {
      final PalaceSession session = PalaceSession(
        id: 'test_2',
        rawText: 'First line of text\nSecond line\nThird line',
        createdAt: DateTime(2026, 3, 4),
      );
      expect(session.displayTitle, 'First line of text');
    });

    test('displayTitle truncates long first line', () {
      final PalaceSession session = PalaceSession(
        id: 'test_3',
        rawText: 'A' * 100,
        createdAt: DateTime(2026, 3, 4),
      );
      expect(session.displayTitle.length, 60);
      expect(session.displayTitle.endsWith('...'), isTrue);
    });
  });

  // -----------------------------------------------------------------------
  // TextSplitter
  // -----------------------------------------------------------------------

  group('TextSplitter', () {
    test('short text produces a single chunk', () {
      const String text = 'A short paragraph about a topic.';
      final List<TextChunk> chunks = TextSplitter.split(text);
      expect(chunks.length, 1);
      expect(chunks.first.text, contains('short paragraph'));
    });

    test('long text with multiple paragraphs produces multiple chunks', () {
      // Build text with 20 distinct paragraphs, each ~50 words.
      final StringBuffer sb = StringBuffer();
      for (int i = 0; i < 20; i++) {
        sb.writeln('Heading for topic $i');
        sb.writeln();
        sb.writeln(
          List<String>.generate(
            50,
            (int j) => 'word${i}_$j',
          ).join(' '),
        );
        sb.writeln();
      }
      final List<TextChunk> chunks = TextSplitter.split(sb.toString());
      expect(chunks.length, greaterThan(1));
    });

    test('estimated symbols never exceed 12', () {
      final String text = List<String>.generate(
        500,
        (int i) => 'concept_$i',
      ).join(' ');
      final List<TextChunk> chunks = TextSplitter.split(text);
      for (final TextChunk chunk in chunks) {
        expect(chunk.estimatedSymbols, lessThanOrEqualTo(12));
      }
    });
  });

  // -----------------------------------------------------------------------
  // PalaceGenerator
  // -----------------------------------------------------------------------

  group('PalaceGenerator', () {
    test('buildImagePrompt includes all sector labels and descriptions', () {
      const List<PalaceSymbol> symbols = <PalaceSymbol>[
        PalaceSymbol(
          concept: 'Core',
          symbolDescription: 'A golden monument',
          sector: GridSector.center,
          size: SymbolSize.dominant,
        ),
        PalaceSymbol(
          concept: 'Diplomacy',
          symbolDescription: 'UN scroll',
          sector: GridSector.north,
          size: SymbolSize.primary,
        ),
        PalaceSymbol(
          concept: 'Depth detail',
          symbolDescription: 'Distant mountain',
          sector: GridSector.background,
          size: SymbolSize.secondary,
        ),
      ];

      final String prompt = PalaceGenerator.buildImagePrompt(
        environment: 'a desert battlefield',
        symbols: symbols,
      );

      expect(prompt, contains('CENTER'));
      expect(prompt, contains('NORTH'));
      expect(prompt, contains('BACKGROUND'));
      expect(prompt, contains('A golden monument'));
      expect(prompt, contains('UN scroll'));
      expect(prompt, contains('Distant mountain'));
      expect(prompt, contains('No text labels.'));
      expect(prompt, contains('No grid lines.'));
      expect(prompt, contains('cinematic'));
    });

    test('buildLegend lists all symbols with size labels', () {
      const List<PalaceSymbol> symbols = <PalaceSymbol>[
        PalaceSymbol(
          concept: 'Central idea',
          symbolDescription: 'Monument',
          sector: GridSector.center,
          size: SymbolSize.dominant,
        ),
        PalaceSymbol(
          concept: 'Support',
          symbolDescription: 'Pillar',
          sector: GridSector.west,
          size: SymbolSize.primary,
        ),
      ];

      final String legend = PalaceGenerator.buildLegend(symbols);
      expect(legend, contains('Central idea'));
      expect(legend, contains('[DOMINANT]'));
      expect(legend, contains('[PRIMARY]'));
    });
  });

  // -----------------------------------------------------------------------
  // SymbolGrammar
  // -----------------------------------------------------------------------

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
}
