import 'dart:convert';
import 'dart:io';

/// Native file-based session storage.
///
/// Stores session JSON in the current directory under `.palace_data/`.

String get _dirPath {
  final String home = Platform.environment['HOME'] ??
      Platform.environment['USERPROFILE'] ??
      '.';
  return '$home/.memory_palace';
}

String? readString(String key) {
  final File file = File('$_dirPath/$key.json');
  if (!file.existsSync()) return null;
  return file.readAsStringSync();
}

void writeString(String key, String value) {
  final Directory dir = Directory(_dirPath);
  if (!dir.existsSync()) dir.createSync(recursive: true);
  File('$_dirPath/$key.json').writeAsStringSync(value);
}
