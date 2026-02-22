// ignore: avoid_web_libraries_in_flutter
import 'dart:html' show window;

(double, double) loadOverlayDimensions() {
  final String? w = window.localStorage['overlay_width'];
  final String? h = window.localStorage['overlay_height'];
  final double width = w != null ? (double.tryParse(w) ?? 220.0) : 220.0;
  final double height = h != null ? (double.tryParse(h) ?? 160.0) : 160.0;
  return (width, height);
}

void saveOverlayDimensions(double width, double height) {
  window.localStorage['overlay_width'] = width.toString();
  window.localStorage['overlay_height'] = height.toString();
}
