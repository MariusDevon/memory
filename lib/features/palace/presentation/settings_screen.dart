import 'package:flutter/material.dart';
import 'package:memory/features/palace/data/settings_store.dart';

/// Settings screen for configuring the Gemini API key.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _apiKeyController = TextEditingController();
  bool _obscureKey = true;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final String? savedKey = SettingsStore.loadApiKey();
    if (savedKey != null) {
      _apiKeyController.text = savedKey;
    }
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  void _saveApiKey() {
    final String key = _apiKeyController.text.trim();
    if (key.isEmpty) {
      SettingsStore.clearApiKey();
    } else {
      SettingsStore.saveApiKey(key);
    }
    setState(() => _saved = true);
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _saved = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF030A1A),
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFF0A1628),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Gemini API Key',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFFF2F6FF),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Required for symbol extraction and image generation. '
              'Get a free key from Google AI Studio.',
              style: TextStyle(fontSize: 13, color: Color(0xFF6A8AB0)),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _apiKeyController,
                    obscureText: _obscureKey,
                    style: const TextStyle(
                      color: Color(0xFFF2F6FF),
                      fontFamily: 'monospace',
                      fontSize: 13,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Paste your Gemini API key here',
                      hintStyle: const TextStyle(color: Color(0xFF3A5A80)),
                      filled: true,
                      fillColor: const Color(0xFF0A1628),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                            const BorderSide(color: Color(0xFF1B3A5C)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                            const BorderSide(color: Color(0xFF1B3A5C)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                            const BorderSide(color: Color(0xFF4BA3FF)),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureKey
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: const Color(0xFF6A8AB0),
                        ),
                        onPressed: () =>
                            setState(() => _obscureKey = !_obscureKey),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                FilledButton.icon(
                  onPressed: _saveApiKey,
                  icon: Icon(_saved ? Icons.check : Icons.save),
                  label: Text(_saved ? 'Saved' : 'Save'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _saved
                        ? const Color(0xFF4CAF50)
                        : const Color(0xFF1B6FA8),
                  ),
                ),
                const SizedBox(width: 12),
                if (_apiKeyController.text.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      _apiKeyController.clear();
                      SettingsStore.clearApiKey();
                      setState(() {});
                    },
                    child: const Text(
                      'Clear',
                      style: TextStyle(color: Color(0xFFFF5252)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            const Divider(color: Color(0xFF1B3A5C)),
            const SizedBox(height: 16),
            const Text(
              'About',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFFF2F6FF),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Memory Palace transforms text into spatial memory scenes '
              'using a 12-sector grid system (3x3 spatial + 3 depth layers). '
              'Gemini extracts key concepts, maps them to symbolic objects, '
              'and generates immersive scene images for recall.',
              style: TextStyle(fontSize: 13, color: Color(0xFF6A8AB0)),
            ),
          ],
        ),
      ),
    );
  }
}
