import 'package:flutter/material.dart';
import 'package:memory/features/memory_palace/domain/grid_sector.dart';
import 'package:memory/features/memory_palace/domain/palace_symbol.dart';
import 'package:memory/features/memory_palace/domain/symbol_size.dart';

/// Displays an interactive 3x3 grid visualisation of the memory palace
/// symbol placement. Tapping a cell shows the symbol detail.
class SectorGridVisualiser extends StatelessWidget {
  const SectorGridVisualiser({
    super.key,
    required this.symbols,
    required this.onSectorTap,
  });

  final List<PalaceSymbol> symbols;
  final ValueChanged<PalaceSymbol> onSectorTap;

  static const List<List<GridSector>> _gridLayout = <List<GridSector>>[
    <GridSector>[
      GridSector.northWest,
      GridSector.north,
      GridSector.northEast,
    ],
    <GridSector>[
      GridSector.west,
      GridSector.center,
      GridSector.east,
    ],
    <GridSector>[
      GridSector.southWest,
      GridSector.south,
      GridSector.southEast,
    ],
  ];

  PalaceSymbol? _symbolForSector(GridSector sector) {
    for (final PalaceSymbol symbol in symbols) {
      if (symbol.sector == sector) {
        return symbol;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.2,
      child: Column(
        children: <Widget>[
          for (int row = 0; row < _gridLayout.length; row++) ...<Widget>[
            Expanded(
              child: Row(
                children: <Widget>[
                  for (int col = 0;
                      col < _gridLayout[row].length;
                      col++) ...<Widget>[
                    Expanded(
                      child: _SectorCell(
                        sector: _gridLayout[row][col],
                        symbol: _symbolForSector(_gridLayout[row][col]),
                        onTap: onSectorTap,
                      ),
                    ),
                    if (col < 2) const SizedBox(width: 4),
                  ],
                ],
              ),
            ),
            if (row < 2) const SizedBox(height: 4),
          ],
        ],
      ),
    );
  }
}

class _SectorCell extends StatelessWidget {
  const _SectorCell({
    required this.sector,
    required this.symbol,
    required this.onTap,
  });

  final GridSector sector;
  final PalaceSymbol? symbol;
  final ValueChanged<PalaceSymbol> onTap;

  @override
  Widget build(BuildContext context) {
    final bool isCenter = sector == GridSector.center;
    final bool hasSymbol = symbol != null;

    final Color bgColor = hasSymbol
        ? (isCenter
            ? const Color(0xFF1A3A5C)
            : const Color(0xFF0E2240))
        : const Color(0xFF060E1A);

    final Color borderColor = hasSymbol
        ? (isCenter
            ? const Color(0xFF4BA3FF)
            : const Color(0xFF1B6FA8))
        : const Color(0xFF152030);

    return GestureDetector(
      onTap: hasSymbol ? () => onTap(symbol!) : null,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: borderColor,
            width: isCenter ? 2 : 1,
          ),
        ),
        padding: const EdgeInsets.all(6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              sector.label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: hasSymbol
                    ? const Color(0xFF4BA3FF)
                    : const Color(0xFF3A4A5C),
              ),
            ),
            if (hasSymbol) ...<Widget>[
              const SizedBox(height: 4),
              Icon(
                _iconForSize(symbol!.size),
                size: _sizeForLevel(symbol!.size),
                color: const Color(0xFFBFD8FF),
              ),
              const SizedBox(height: 2),
              Text(
                symbol!.concept,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 8,
                  color: Color(0xFFBFD8FF),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _iconForSize(SymbolSize size) {
    return switch (size) {
      SymbolSize.dominant => Icons.account_balance,
      SymbolSize.primary => Icons.stars,
      SymbolSize.secondary => Icons.circle,
    };
  }

  double _sizeForLevel(SymbolSize size) {
    return switch (size) {
      SymbolSize.dominant => 28,
      SymbolSize.primary => 20,
      SymbolSize.secondary => 14,
    };
  }
}
