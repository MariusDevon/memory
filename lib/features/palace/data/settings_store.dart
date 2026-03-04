import 'settings_store_stub.dart'
    if (dart.library.html) 'settings_store_web.dart' as platform;

/// Stores user settings (e.g. Gemini API key) using platform storage.
class SettingsStore {
  SettingsStore._();

  static const String _apiKeyKey = 'gemini_api_key';

  /// Load the saved Gemini API key, or null if not set.
  static String? loadApiKey() => platform.readSetting(_apiKeyKey);

  /// Save the Gemini API key.
  static void saveApiKey(String apiKey) =>
      platform.writeSetting(_apiKeyKey, apiKey);

  /// Clear the saved API key.
  static void clearApiKey() => platform.deleteSetting(_apiKeyKey);
}
