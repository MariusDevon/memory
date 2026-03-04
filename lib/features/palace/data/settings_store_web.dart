// ignore: avoid_web_libraries_in_flutter
import 'dart:html' show window;

/// Web localStorage-based settings storage.

String? readSetting(String key) {
  return window.localStorage[key];
}

void writeSetting(String key, String value) {
  window.localStorage[key] = value;
}

void deleteSetting(String key) {
  window.localStorage.remove(key);
}
