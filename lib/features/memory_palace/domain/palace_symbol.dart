import 'package:memory/features/memory_palace/domain/grid_sector.dart';
import 'package:memory/features/memory_palace/domain/symbol_size.dart';

/// A single symbol placed within a memory palace scene.
///
/// Each symbol represents exactly one concept and occupies one grid sector.
class PalaceSymbol {
  const PalaceSymbol({
    required this.concept,
    required this.symbolDescription,
    required this.sector,
    required this.size,
    this.grammarKey,
  });

  /// The concept this symbol represents (e.g. "UN diplomacy").
  final String concept;

  /// Visual description of the symbol (e.g. "A glowing UN resolution
  /// document descending from the sky").
  final String symbolDescription;

  /// The grid sector where this symbol is placed.
  final GridSector sector;

  /// The visual size level of this symbol.
  final SymbolSize size;

  /// Optional key into the universal symbol grammar
  /// (e.g. "scroll" for law, "gear" for industry).
  final String? grammarKey;
}
