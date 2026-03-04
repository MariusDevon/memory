import 'dart:convert';
import 'dart:io';

/// Native file-based settings storage.

String get _dirPath {
  final String home = Platform.environment['HOME'] ??
      Platform.environment['USERPROFILE'] ??
      '.';
  return '$home/.memory_palace';
}

String? readSetting(String key) {
  final File file = File('$_dirPath/settings.json');
  if (!file.existsSync()) return null;
  try {
    final Map<String, dynamic> settings =
        jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    return settings[key] as String?;
  } catch (_) {
    return null;
  }
}

void writeSetting(String key, String value) {
  final Directory dir = Directory(_dirPath);
  if (!dir.existsSync()) dir.createSync(recursive: true);
  final File file = File('$_dirPath/settings.json');
  Map<String, dynamic> settings = <String, dynamic>{};
  if (file.existsSync()) {
    try {
      settings = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    } catch (_) {
      // Ignore corrupt file.
    }
  }
  settings[key] = value;
  file.writeAsStringSync(jsonEncode(settings));
}

void deleteSetting(String key) {
  final File file = File('$_dirPath/settings.json');
  if (!file.existsSync()) return;
  try {
    final Map<String, dynamic> settings =
        jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    settings.remove(key);
    file.writeAsStringSync(jsonEncode(settings));
  } catch (_) {
    // Ignore.
  }
}
