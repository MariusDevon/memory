import 'package:flutter/material.dart';
import 'package:memory/features/memory_palace/data/palace_seed_data.dart';
import 'package:memory/features/memory_palace/domain/memory_palace_scene.dart';
import 'package:memory/features/memory_palace/domain/palace_symbol.dart';
import 'package:memory/features/memory_palace/presentation/widgets/image_prompt_card.dart';
import 'package:memory/features/memory_palace/presentation/widgets/sector_grid_visualiser.dart';
import 'package:memory/features/memory_palace/presentation/widgets/symbol_legend_card.dart';

/// Main screen for the Memory Palace Generator feature.
///
/// Displays memory palace scenes with:
/// - Scene selector
/// - Interactive 3x3 spatial grid
/// - Image generation prompt (copyable)
/// - Symbol legend
/// - Explanatory text
class MemoryPalaceScreen extends StatefulWidget {
  const MemoryPalaceScreen({super.key});

  @override
  State<MemoryPalaceScreen> createState() => _MemoryPalaceScreenState();
}

class _MemoryPalaceScreenState extends State<MemoryPalaceScreen> {
  int _currentSceneIndex = 0;
  PalaceSymbol? _selectedSymbol;

  MemoryPalaceScene get _scene => palaceSeedData[_currentSceneIndex];

  void _onSectorTap(PalaceSymbol symbol) {
    setState(() {
      _selectedSymbol =
          _selectedSymbol == symbol ? null : symbol;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<String> validationIssues = _scene.validate();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Memory Palace',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFFF2F6FF),
          ),
        ),
        backgroundColor: const Color(0xFF030A1A),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFBFD8FF)),
      ),
      backgroundColor: const Color(0xFF030A1A),
      body: CustomScrollView(
        key: const Key('palace_scroll'),
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Scene selector
                  _SceneSelector(
                    scenes: palaceSeedData,
                    currentIndex: _currentSceneIndex,
                    onChanged: (int index) {
                      setState(() {
                        _currentSceneIndex = index;
                        _selectedSymbol = null;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Title and perspective badge
                  Text(
                    _scene.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFF2F6FF),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      _Badge(
                        label: _scene.perspective.label,
                        color: const Color(0xFF4BA3FF),
                      ),
                      const SizedBox(width: 8),
                      _Badge(
                        label: _scene.environment,
                        color: const Color(0xFF6A8AB0),
                      ),
                      const SizedBox(width: 8),
                      _Badge(
                        label: '${_scene.symbols.length} symbols',
                        color: const Color(0xFF6A8AB0),
                      ),
                    ],
                  ),

                  // Validation warnings
                  if (validationIssues.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 12),
                    for (final String issue in validationIssues)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.warning_amber,
                              size: 16,
                              color: Color(0xFFFFAA00),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                issue,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFFFAA00),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],

                  const SizedBox(height: 20),

                  // Section: Spatial Grid
                  const _SectionHeader(title: 'SPATIAL GRID'),
                  const SizedBox(height: 8),
                  SectorGridVisualiser(
                    symbols: _scene.symbols,
                    onSectorTap: _onSectorTap,
                  ),

                  // Selected symbol detail
                  if (_selectedSymbol != null) ...<Widget>[
                    const SizedBox(height: 12),
                    SymbolLegendCard(
                      key: const Key('selected_symbol_detail'),
                      symbol: _selectedSymbol!,
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Section: Image Prompt
                  const _SectionHeader(title: 'IMAGE PROMPT'),
                  const SizedBox(height: 8),
                  ImagePromptCard(prompt: _scene.imagePrompt),

                  const SizedBox(height: 24),

                  // Section: Symbol Legend
                  const _SectionHeader(title: 'SYMBOL LEGEND'),
                  const SizedBox(height: 8),
                  for (final PalaceSymbol symbol in _scene.symbols)
                    SymbolLegendCard(symbol: symbol),

                  const SizedBox(height: 24),

                  // Section: Explanatory Text
                  const _SectionHeader(title: 'EXPLANATORY TEXT'),
                  const SizedBox(height: 8),
                  SelectableText(
                    _scene.explanatoryText,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.55,
                      color: Color(0xFFEAF2FF),
                    ),
                  ),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: const Color(0xFF4BA3FF),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF4BA3FF),
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _SceneSelector extends StatelessWidget {
  const _SceneSelector({
    required this.scenes,
    required this.currentIndex,
    required this.onChanged,
  });

  final List<MemoryPalaceScene> scenes;
  final int currentIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        key: const Key('scene_selector'),
        scrollDirection: Axis.horizontal,
        itemCount: scenes.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final bool isSelected = index == currentIndex;
          return GestureDetector(
            onTap: () => onChanged(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF1B6FA8)
                    : const Color(0xFF0A1628),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF4BA3FF)
                      : const Color(0xFF152030),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                scenes[index].title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight:
                      isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? const Color(0xFFF2F6FF)
                      : const Color(0xFF6A8AB0),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
