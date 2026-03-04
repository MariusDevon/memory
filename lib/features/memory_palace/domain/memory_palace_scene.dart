import 'package:memory/features/memory_palace/domain/analysis_perspective.dart';
import 'package:memory/features/memory_palace/domain/palace_symbol.dart';
import 'package:memory/features/memory_palace/domain/symbol_size.dart';

/// A complete memory palace scene containing symbols, legend, image prompt,
/// and explanatory text.
class MemoryPalaceScene {
  const MemoryPalaceScene({
    required this.id,
    required this.title,
    required this.environment,
    required this.perspective,
    required this.symbols,
    required this.imagePrompt,
    required this.explanatoryText,
  });

  /// Unique identifier for this scene.
  final String id;

  /// Human-readable title (e.g. "The Iran-Iraq War").
  final String title;

  /// Environment description (e.g. "desert battlefield").
  final String environment;

  /// The analytical perspective used for size weighting.
  final AnalysisPerspective perspective;

  /// All symbols placed in the scene (9–15 recommended).
  final List<PalaceSymbol> symbols;

  /// The complete image generation prompt.
  final String imagePrompt;

  /// Supporting explanatory text for the scene.
  final String explanatoryText;

  /// Validates that the scene follows memory palace rules.
  List<String> validate() {
    final List<String> issues = <String>[];

    if (symbols.length < 9) {
      issues.add('Too few symbols: ${symbols.length} (minimum 9)');
    }
    if (symbols.length > 15) {
      issues.add('Too many symbols: ${symbols.length} (maximum 15)');
    }

    final Set<String> usedSectors = <String>{};
    for (final PalaceSymbol symbol in symbols) {
      if (!usedSectors.add(symbol.sector.label)) {
        issues.add('Duplicate sector: ${symbol.sector.label}');
      }
    }

    final int dominantCount = symbols
        .where(
          (PalaceSymbol s) => s.size == SymbolSize.dominant,
        )
        .length;
    if (dominantCount != 1) {
      issues.add('Must have exactly 1 dominant monument, found $dominantCount');
    }

    return issues;
  }
}
