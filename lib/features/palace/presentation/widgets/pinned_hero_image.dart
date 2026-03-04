import 'dart:typed_data';

import 'package:flutter/material.dart';

/// The three display states for the hero image overlay.
enum HeroImageState {
  /// Default: top-right thumbnail overlay.
  overlay,

  /// Full-screen maximised view.
  maximised,

  /// Hidden with a small restore button visible.
  hidden,
}

class PinnedHeroImage extends StatelessWidget {
  const PinnedHeroImage({
    super.key,
    this.imageAssetPath,
    this.imageBytes,
    required this.title,
    required this.state,
    required this.onStateChange,
    required this.overlayWidth,
    required this.overlayHeight,
    required this.onResize,
  });

  /// Asset path for bundled images (used as fallback).
  final String? imageAssetPath;

  /// Raw bytes for generated images (takes priority over asset path).
  final Uint8List? imageBytes;

  final String title;
  final HeroImageState state;
  final ValueChanged<HeroImageState> onStateChange;
  final double overlayWidth;
  final double overlayHeight;
  final ValueChanged<Size> onResize;

  static const double minOverlayWidth = 120.0;
  static const double minOverlayHeight = 90.0;
  static const double maxOverlayWidth = 500.0;
  static const double maxOverlayHeight = 400.0;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      HeroImageState.hidden => _HiddenHandle(
          onTap: () => onStateChange(HeroImageState.overlay),
        ),
      HeroImageState.overlay => _OverlayThumbnail(
          imageAssetPath: imageAssetPath,
          imageBytes: imageBytes,
          overlayWidth: overlayWidth,
          overlayHeight: overlayHeight,
          onResize: onResize,
          onMaximise: () => onStateChange(HeroImageState.maximised),
          onHide: () => onStateChange(HeroImageState.hidden),
        ),
      HeroImageState.maximised => _MaximisedView(
          imageAssetPath: imageAssetPath,
          imageBytes: imageBytes,
          title: title,
          onRestore: () => onStateChange(HeroImageState.overlay),
        ),
    };
  }
}

/// Builds the appropriate image widget from either bytes or asset path.
Widget _buildImage({
  String? imageAssetPath,
  Uint8List? imageBytes,
  required BoxFit fit,
  required Key? key,
}) {
  if (imageBytes != null && imageBytes.isNotEmpty) {
    return Image.memory(
      imageBytes,
      key: key,
      fit: fit,
      errorBuilder: (_, __, ___) => _imagePlaceholder(imageAssetPath),
    );
  }
  if (imageAssetPath != null && imageAssetPath.isNotEmpty) {
    return Image.asset(
      imageAssetPath,
      key: key,
      fit: fit,
      errorBuilder: (_, __, ___) => _imagePlaceholder(imageAssetPath),
    );
  }
  return _imagePlaceholder(null);
}

Widget _imagePlaceholder(String? hint) {
  return Container(
    color: const Color(0xFF102243),
    alignment: Alignment.center,
    padding: const EdgeInsets.all(8),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        const Icon(Icons.castle, size: 36, color: Color(0xFF4BA3FF)),
        const SizedBox(height: 8),
        Text(
          hint != null ? 'No image:\n$hint' : 'Awaiting image generation',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFFCAE2FF), fontSize: 10),
        ),
      ],
    ),
  );
}

/// Small button shown when image is hidden, allowing restore.
class _HiddenHandle extends StatelessWidget {
  const _HiddenHandle({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 8,
      right: 8,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const Key('hero_handle_restore'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xCC0D1F3D),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0x444BA3FF)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.image, size: 16, color: Color(0xFFBFD8FF)),
                SizedBox(width: 4),
                Text(
                  'Show image',
                  style: TextStyle(fontSize: 12, color: Color(0xFFBFD8FF)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Default state: top-right overlay thumbnail.
class _OverlayThumbnail extends StatefulWidget {
  const _OverlayThumbnail({
    required this.imageAssetPath,
    required this.imageBytes,
    required this.overlayWidth,
    required this.overlayHeight,
    required this.onResize,
    required this.onMaximise,
    required this.onHide,
  });

  final String? imageAssetPath;
  final Uint8List? imageBytes;
  final double overlayWidth;
  final double overlayHeight;
  final ValueChanged<Size> onResize;
  final VoidCallback onMaximise;
  final VoidCallback onHide;

  @override
  State<_OverlayThumbnail> createState() => _OverlayThumbnailState();
}

class _OverlayThumbnailState extends State<_OverlayThumbnail> {
  final GlobalKey _containerKey = GlobalKey();
  Offset? _anchorTopRight;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 8,
      right: 8,
      child: Material(
        color: Colors.transparent,
        elevation: 8,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          key: _containerKey,
          width: widget.overlayWidth,
          height: widget.overlayHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0x444BA3FF), width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: _buildImage(
                  imageAssetPath: widget.imageAssetPath,
                  imageBytes: widget.imageBytes,
                  fit: BoxFit.cover,
                  key: ValueKey<String>(
                    widget.imageAssetPath ?? 'bytes_${widget.imageBytes?.length}',
                  ),
                ),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: _SmallIconButton(
                  key: const Key('hero_handle_maximise'),
                  icon: Icons.fullscreen,
                  tooltip: 'Maximise image',
                  onPressed: widget.onMaximise,
                ),
              ),
              Positioned(
                top: 2,
                left: 2,
                child: _SmallIconButton(
                  key: const Key('hero_handle_collapse'),
                  icon: Icons.close,
                  tooltip: 'Hide image',
                  onPressed: widget.onHide,
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                child: MouseRegion(
                  cursor: SystemMouseCursors.resizeUpLeftDownRight,
                  child: GestureDetector(
                    key: const Key('hero_resize_handle'),
                    onPanStart: (DragStartDetails details) {
                      final RenderBox? box = _containerKey.currentContext
                          ?.findRenderObject() as RenderBox?;
                      if (box != null) {
                        final Offset topLeft =
                            box.localToGlobal(Offset.zero);
                        _anchorTopRight =
                            topLeft + Offset(box.size.width, 0);
                      }
                    },
                    onPanUpdate: (DragUpdateDetails details) {
                      if (_anchorTopRight == null) return;
                      final Offset pointer = details.globalPosition;
                      final double newWidth =
                          (_anchorTopRight!.dx - pointer.dx).clamp(
                        PinnedHeroImage.minOverlayWidth,
                        PinnedHeroImage.maxOverlayWidth,
                      );
                      final double newHeight =
                          (pointer.dy - _anchorTopRight!.dy).clamp(
                        PinnedHeroImage.minOverlayHeight,
                        PinnedHeroImage.maxOverlayHeight,
                      );
                      widget.onResize(Size(newWidth, newHeight));
                    },
                    child: Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.bottomLeft,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(6),
                        ),
                        color: Color(0x88000000),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(3),
                        child: Icon(
                          Icons.open_in_full,
                          size: 14,
                          color: Color(0xFFBFD8FF),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-screen maximised image with a restore button.
class _MaximisedView extends StatelessWidget {
  const _MaximisedView({
    required this.imageAssetPath,
    required this.imageBytes,
    required this.title,
    required this.onRestore,
  });

  final String? imageAssetPath;
  final Uint8List? imageBytes;
  final String title;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Material(
        color: const Color(0xF0030A1A),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: _buildImage(
                imageAssetPath: imageAssetPath,
                imageBytes: imageBytes,
                fit: BoxFit.contain,
                key: ValueKey<String>(
                  'max_${imageAssetPath ?? 'bytes_${imageBytes?.length}'}',
                ),
              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 80,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[Color(0x00000000), Color(0xCC000000)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 60,
              bottom: 16,
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: IconButton(
                key: const Key('hero_handle_restore_from_max'),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0x88000000),
                  foregroundColor: const Color(0xFFE8F1FF),
                ),
                onPressed: onRestore,
                icon: const Icon(Icons.fullscreen_exit),
                tooltip: 'Restore to overlay',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallIconButton extends StatelessWidget {
  const _SmallIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: IconButton(
        padding: EdgeInsets.zero,
        iconSize: 18,
        style: IconButton.styleFrom(
          backgroundColor: const Color(0x88000000),
          foregroundColor: const Color(0xFFE8F1FF),
        ),
        onPressed: onPressed,
        icon: Icon(icon),
        tooltip: tooltip,
      ),
    );
  }
}
