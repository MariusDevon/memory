import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:memory/features/palace/data/overlay_storage.dart';
import 'package:memory/features/palace/domain/palace_section.dart';
import 'package:memory/features/palace/domain/palace_session.dart';
import 'package:memory/features/palace/presentation/widgets/pinned_hero_image.dart';

/// Displays a processed memory palace session using the scroll-driven
/// layout with the pinned hero image overlay.
///
/// Reuses the timeline's scroll + hero overlay pattern: sections appear in a
/// scrollable list, and the hero image switches to the generated scene image
/// of whichever section is currently at the viewport center.
class PalaceViewerScreen extends StatefulWidget {
  const PalaceViewerScreen({super.key, required this.session});

  final PalaceSession session;

  @override
  State<PalaceViewerScreen> createState() => _PalaceViewerScreenState();
}

class _PalaceViewerScreenState extends State<PalaceViewerScreen> {
  final ScrollController _scrollController = ScrollController();
  late final List<GlobalKey> _sectionKeys;

  int _activeSectionIndex = 0;
  HeroImageState _imageState = HeroImageState.overlay;
  late double _overlayWidth;
  late double _overlayHeight;

  List<PalaceSection> get _sections => widget.session.sections;

  @override
  void initState() {
    super.initState();
    final (double w, double h) = OverlayStorage.load();
    _overlayWidth = w;
    _overlayHeight = h;
    _sectionKeys = List<GlobalKey>.generate(
      _sections.length,
      (_) => GlobalKey(),
    );
    _scrollController.addListener(_updateHeroForViewportPosition);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateHeroForViewportPosition();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateHeroForViewportPosition);
    _scrollController.dispose();
    super.dispose();
  }

  void _updateHeroForViewportPosition() {
    if (!mounted || _sections.isEmpty) return;

    final double screenHalf = MediaQuery.sizeOf(context).height / 2;
    int candidateIndex = 0;

    for (int i = 0; i < _sectionKeys.length; i++) {
      final BuildContext? sectionContext = _sectionKeys[i].currentContext;
      if (sectionContext == null) continue;
      final RenderObject? object = sectionContext.findRenderObject();
      if (object is! RenderBox || !object.attached) continue;

      final double top = object.localToGlobal(Offset.zero).dy;
      if (top.isNaN) continue;
      if (top <= screenHalf) {
        candidateIndex = i;
      } else {
        break;
      }
    }

    if (candidateIndex != _activeSectionIndex) {
      setState(() => _activeSectionIndex = candidateIndex);
    }
  }

  void _onImageStateChange(HeroImageState newState) {
    setState(() => _imageState = newState);
  }

  void _onOverlayResize(Size newSize) {
    setState(() {
      _overlayWidth = newSize.width;
      _overlayHeight = newSize.height;
    });
    OverlayStorage.save(_overlayWidth, _overlayHeight);
  }

  @override
  Widget build(BuildContext context) {
    final PalaceSection activeSection = _sections[_activeSectionIndex];

    // Build image data for hero.
    final Uint8List? imageBytes = activeSection.imageBytes != null
        ? Uint8List.fromList(activeSection.imageBytes!)
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFF030A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A1628),
        title: Text(
          widget.session.displayTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: Stack(
        children: <Widget>[
          // Scrollable section content.
          Positioned.fill(
            child: CustomScrollView(
              key: const Key('palace_scroll'),
              controller: _scrollController,
              slivers: <Widget>[
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                SliverList.builder(
                  itemCount: _sections.length,
                  itemBuilder: (BuildContext context, int index) {
                    final PalaceSection section = _sections[index];
                    return Container(
                      key: _sectionKeys[index],
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          // Section title.
                          Text(
                            section.title,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFF2F6FF),
                            ),
                          ),
                          const SizedBox(height: 4),

                          // Symbol count badge.
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0D1F3D),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFF1B3A5C),
                              ),
                            ),
                            child: Text(
                              '${section.symbols.length} symbols',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF4BA3FF),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Section body text.
                          SelectableText(
                            section.bodyText,
                            style: const TextStyle(
                              height: 1.45,
                              fontSize: 15,
                              color: Color(0xFFEAF2FF),
                            ),
                          ),

                          // Symbol legend for this section.
                          if (section.symbols.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 16),
                            _SymbolLegend(section: section),
                          ],

                          // Section divider.
                          if (index < _sections.length - 1)
                            const _SectionDivider(),
                        ],
                      ),
                    );
                  },
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 48)),
              ],
            ),
          ),

          // Hero image overlay.
          PinnedHeroImage(
            imageBytes: imageBytes,
            title: activeSection.title,
            state: _imageState,
            onStateChange: _onImageStateChange,
            overlayWidth: _overlayWidth,
            overlayHeight: _overlayHeight,
            onResize: _onOverlayResize,
          ),
        ],
      ),
    );
  }
}

/// Displays the symbol legend for a section.
class _SymbolLegend extends StatelessWidget {
  const _SymbolLegend({required this.section});

  final PalaceSection section;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1628),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF1B3A5C)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Row(
            children: <Widget>[
              Icon(Icons.grid_3x3, size: 16, color: Color(0xFF4BA3FF)),
              SizedBox(width: 6),
              Text(
                'SYMBOL GRID',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4BA3FF),
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...section.symbols.map((symbol) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 72,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D1F3D),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      symbol.sector.label,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4BA3FF),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(fontSize: 12, height: 1.3),
                        children: <TextSpan>[
                          TextSpan(
                            text: symbol.concept,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFF2F6FF),
                            ),
                          ),
                          TextSpan(
                            text: ' — ${symbol.symbolDescription}',
                            style: const TextStyle(
                              fontStyle: FontStyle.italic,
                              color: Color(0xFF6A8AB0),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Divider between sections.
class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Row(
        children: <Widget>[
          const Expanded(child: _GradientLine(leftToRight: true)),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14),
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF4BA3FF),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(0xFF4BA3FF).withAlpha(100),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          const Expanded(child: _GradientLine(leftToRight: false)),
        ],
      ),
    );
  }
}

class _GradientLine extends StatelessWidget {
  const _GradientLine({required this.leftToRight});

  final bool leftToRight;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: leftToRight
              ? const <Color>[Color(0x225A86C7), Color(0xFF4BA3FF)]
              : const <Color>[Color(0xFF4BA3FF), Color(0x225A86C7)],
        ),
      ),
    );
  }
}
