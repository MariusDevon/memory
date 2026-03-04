import 'package:memory/features/palace/domain/grid_sector.dart';
import 'package:memory/features/palace/domain/palace_symbol.dart';
import 'package:memory/features/palace/domain/symbol_size.dart';

/// Generates image prompts and formatted legends from palace symbols
/// following the 12-sector memory palace grid system.
class PalaceGenerator {
  PalaceGenerator._();

  /// Builds a complete image generation prompt from symbols and environment.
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
      ..writeln('Ultra-detailed cinematic memory-palace illustration.')
      ..writeln()
      ..writeln('A $environment structured around symbolic landmarks.')
      ..writeln('The scene is a single cohesive environment where symbolic')
      ..writeln('objects are placed naturally — NOT in a visible grid.')
      ..writeln();

    for (final GridSector sector in GridSector.walkOrder) {
      final PalaceSymbol? symbol = sectorMap[sector];
      if (symbol != null) {
        final String sizeHint = switch (symbol.size) {
          SymbolSize.dominant => '(DOMINANT — largest, central monument)',
          SymbolSize.primary => '(PRIMARY — medium, clearly visible)',
          SymbolSize.secondary => '(SECONDARY — small, contextual detail)',
        };
        buffer
          ..writeln('${sector.label} $sizeHint')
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
      )
      ..writeln(
        'Environment itself forms the sectors via terrain, buildings, '
        'horizon, and landmarks.',
      );

    return buffer.toString().trimRight();
  }

  /// Builds a formatted symbol legend.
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
}
