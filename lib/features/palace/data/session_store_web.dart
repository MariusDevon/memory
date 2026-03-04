// ignore: avoid_web_libraries_in_flutter
import 'dart:html' show window;

/// Web localStorage-based session storage.

String? readString(String key) {
  return window.localStorage[key];
}

void writeString(String key, String value) {
  window.localStorage[key] = value;
}
