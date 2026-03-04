import 'package:flutter/material.dart';
import 'package:memory/features/memory_palace/data/symbol_grammar.dart';
import 'package:memory/features/memory_palace/domain/palace_symbol.dart';
import 'package:memory/features/memory_palace/domain/symbol_size.dart';

/// Displays a single symbol's legend entry as a styled card.
class SymbolLegendCard extends StatelessWidget {
  const SymbolLegendCard({super.key, required this.symbol});

  final PalaceSymbol symbol;

  @override
  Widget build(BuildContext context) {
    final String? grammarMeaning = symbol.grammarKey != null
        ? SymbolGrammar.meaningFor(symbol.grammarKey!)
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1628),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: symbol.size == SymbolSize.dominant
              ? const Color(0xFF4BA3FF)
              : const Color(0xFF152030),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _sizeColor(symbol.size).withAlpha(30),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _sizeIcon(symbol.size),
              size: 20,
              color: _sizeColor(symbol.size),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B6FA8).withAlpha(80),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        symbol.sector.label,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4BA3FF),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      symbol.size.label,
                      style: TextStyle(
                        fontSize: 10,
                        color: _sizeColor(symbol.size),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  symbol.concept,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFF2F6FF),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  symbol.symbolDescription,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFBFD8FF),
                    fontStyle: FontStyle.italic,
                  ),
                ),
                if (grammarMeaning != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    'Grammar: ${symbol.grammarKey} = $grammarMeaning',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF6A8AB0),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _sizeColor(SymbolSize size) {
    return switch (size) {
      SymbolSize.dominant => const Color(0xFFFFD700),
      SymbolSize.primary => const Color(0xFF4BA3FF),
      SymbolSize.secondary => const Color(0xFF6A8AB0),
    };
  }

  IconData _sizeIcon(SymbolSize size) {
    return switch (size) {
      SymbolSize.dominant => Icons.account_balance,
      SymbolSize.primary => Icons.stars,
      SymbolSize.secondary => Icons.circle,
    };
  }
}
