import 'overlay_storage_stub.dart'
    if (dart.library.html) 'overlay_storage_web.dart';

/// Loads/saves overlay dimensions in a platform-appropriate way.
/// On web: uses localStorage. On other platforms: no-op (returns defaults).
class OverlayStorage {
  static const double defaultWidth = 220.0;
  static const double defaultHeight = 160.0;

  static (double, double) load() => loadOverlayDimensions();

  static void save(double width, double height) =>
      saveOverlayDimensions(width, height);
}
