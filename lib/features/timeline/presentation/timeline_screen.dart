import 'package:flutter/material.dart';
import 'package:memory/features/timeline/data/overlay_storage.dart';
import 'package:memory/features/timeline/data/timeline_seed_data.dart';
import 'package:memory/features/timeline/presentation/widgets/pinned_hero_image.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  final ScrollController _scrollController = ScrollController();
  late final List<GlobalKey> _sectionKeys;

  int _heroPageIndex = 0;
  HeroImageState _imageState = HeroImageState.overlay;
  late double _overlayWidth;
  late double _overlayHeight;

  @override
  void initState() {
    super.initState();
    final (double w, double h) = OverlayStorage.load();
    _overlayWidth = w;
    _overlayHeight = h;
    _sectionKeys = List<GlobalKey>.generate(
      timelineSeedData.length,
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
    if (!mounted || timelineSeedData.isEmpty) {
      return;
    }

    final double screenHalf = MediaQuery.sizeOf(context).height / 2;
    int candidateIndex = 0;

    for (int i = 0; i < _sectionKeys.length; i++) {
      final BuildContext? sectionContext = _sectionKeys[i].currentContext;
      if (sectionContext == null) {
        continue;
      }
      final RenderObject? object = sectionContext.findRenderObject();
      if (object is! RenderBox) {
        continue;
      }

      if (!object.attached) {
        continue;
      }
      final double top = object.localToGlobal(Offset.zero).dy;
      if (top.isNaN) {
        continue;
      }
      if (top <= screenHalf) {
        candidateIndex = i;
      } else {
        break;
      }
    }

    if (candidateIndex != _heroPageIndex) {
      setState(() {
        _heroPageIndex = candidateIndex;
      });
    }
  }

  void _onImageStateChange(HeroImageState newState) {
    setState(() {
      _imageState = newState;
    });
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
    final currentPage = timelineSeedData[_heroPageIndex];

    return Scaffold(
      body: Stack(
        children: <Widget>[
          // Scrollable text content (full screen, text flows under overlay).
          Positioned.fill(
            child: CustomScrollView(
              key: const Key('timeline_scroll'),
              controller: _scrollController,
              slivers: <Widget>[
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                SliverList.builder(
                  itemCount: timelineSeedData.length,
                  itemBuilder: (BuildContext context, int index) {
                    final page = timelineSeedData[index];
                    return Container(
                      key: _sectionKeys[index],
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            page.title,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFF2F6FF),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SelectableText(
                            page.body,
                            style: const TextStyle(
                              height: 1.45,
                              fontSize: 15,
                              color: Color(0xFFEAF2FF),
                            ),
                          ),
                          if (index < timelineSeedData.length - 1)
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
          // Image overlay (positioned by the PinnedHeroImage children).
          PinnedHeroImage(
            imageAssetPath: currentPage.imageAssetPath,
            title: currentPage.title,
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

/// A visually distinct horizontal divider between timeline sections.
class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: <Widget>[
          Row(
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
