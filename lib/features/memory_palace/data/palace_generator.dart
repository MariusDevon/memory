import 'package:memory/features/memory_palace/domain/analysis_perspective.dart';
import 'package:memory/features/memory_palace/domain/grid_sector.dart';
import 'package:memory/features/memory_palace/domain/memory_palace_scene.dart';
import 'package:memory/features/memory_palace/domain/palace_symbol.dart';
import 'package:memory/features/memory_palace/domain/symbol_size.dart';

/// Generates image prompts and structured scenes from a list of
/// [PalaceSymbol]s following the memory palace spatial grid system.
class PalaceGenerator {
  PalaceGenerator._();

  /// Sector rendering order for the image prompt template.
  static const List<GridSector> _promptOrder = <GridSector>[
    GridSector.center,
    GridSector.centerNorth,
    GridSector.centerWest,
    GridSector.west,
    GridSector.northWest,
    GridSector.north,
    GridSector.northEast,
    GridSector.east,
    GridSector.southEast,
    GridSector.centerSouth,
    GridSector.southWest,
    GridSector.south,
  ];

  /// Builds a complete image generation prompt from a list of symbols
  /// and environment description.
  static String buildImagePrompt({
    required String environment,
    required List<PalaceSymbol> symbols,
  }) {
    final Map<GridSector, PalaceSymbol> sectorMap =
        <GridSector, PalaceSymbol>{};
    for (final PalaceSymbol symbol in symbols) {
      sectorMap[symbol.sector] = symbol;
    }

    final StringBuffer buffer = StringBuffer()
      ..writeln(
        'Ultra-detailed cinematic memory-palace illustration.',
      )
      ..writeln()
      ..writeln(
        'A $environment structured around symbolic landmarks.',
      )
      ..writeln();

    for (final GridSector sector in _promptOrder) {
      final PalaceSymbol? symbol = sectorMap[sector];
      if (symbol != null) {
        buffer
          ..writeln(sector.label)
          ..writeln(symbol.symbolDescription)
          ..writeln();
      }
    }

    buffer
      ..writeln('No text labels.')
      ..writeln('No grid lines.')
      ..writeln('No repeated objects.')
      ..writeln('No decorative clutter.')
      ..writeln()
      ..writeln(
        'Wide cinematic composition, clear spatial separation between symbols.',
      );

    return buffer.toString().trimRight();
  }

  /// Builds a formatted symbol legend from a list of symbols.
  static String buildLegend(List<PalaceSymbol> symbols) {
    final StringBuffer buffer = StringBuffer()
      ..writeln('SYMBOL LEGEND')
      ..writeln('${'=' * 50}');

    for (final PalaceSymbol symbol in symbols) {
      final String sizeLabel = switch (symbol.size) {
        SymbolSize.dominant => '[DOMINANT]',
        SymbolSize.primary => '[PRIMARY]',
        SymbolSize.secondary => '[SECONDARY]',
      };
      buffer.writeln(
        '${symbol.sector.label}: ${symbol.symbolDescription} '
        '-> ${symbol.concept} $sizeLabel',
      );
    }

    return buffer.toString().trimRight();
  }

  /// Creates a complete [MemoryPalaceScene] from its components.
  static MemoryPalaceScene createScene({
    required String id,
    required String title,
    required String environment,
    required AnalysisPerspective perspective,
    required List<PalaceSymbol> symbols,
    required String explanatoryText,
  }) {
    final String imagePrompt = buildImagePrompt(
      environment: environment,
      symbols: symbols,
    );

    return MemoryPalaceScene(
      id: id,
      title: title,
      environment: environment,
      perspective: perspective,
      symbols: symbols,
      imagePrompt: imagePrompt,
      explanatoryText: explanatoryText,
    );
  }
}
