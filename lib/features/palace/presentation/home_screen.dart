import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:memory/features/palace/data/ai_service.dart';
import 'package:memory/features/palace/data/palace_generator.dart';
import 'package:memory/features/palace/data/session_store.dart';
import 'package:memory/features/palace/data/settings_store.dart';
import 'package:memory/features/palace/data/text_splitter.dart';
import 'package:memory/features/palace/domain/palace_section.dart';
import 'package:memory/features/palace/domain/palace_session.dart';
import 'package:memory/features/palace/presentation/palace_viewer_screen.dart';
import 'package:memory/features/palace/presentation/settings_screen.dart';
import 'package:memory/features/palace/presentation/widgets/session_drawer.dart';

/// The main home screen — a chat-like interface for pasting text content.
///
/// Users paste text, which is saved as a session. The app then processes the
/// text through the Gemini pipeline (extract symbols → generate images) and
/// lets the user open the resulting memory palace.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _textController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<PalaceSession> _sessions = <PalaceSession>[];
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _loadSessions() {
    setState(() {
      _sessions = SessionStore.loadAll();
    });
  }

  Future<void> _submitText() async {
    final String text = _textController.text.trim();
    if (text.isEmpty) return;

    final String? apiKey = SettingsStore.loadApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      _showSnackBar('Please set your Gemini API key in Settings first.');
      return;
    }

    // Create session.
    final String sessionId = DateTime.now().millisecondsSinceEpoch.toString();
    PalaceSession session = PalaceSession(
      id: sessionId,
      rawText: text,
      createdAt: DateTime.now(),
      status: SessionStatus.processing,
    );
    SessionStore.save(session);
    _textController.clear();
    _loadSessions();

    setState(() => _isProcessing = true);

    try {
      final GeminiService gemini = GeminiService(apiKey: apiKey);

      // Split text into chunks.
      final List<TextChunk> chunks = TextSplitter.split(text);

      final List<PalaceSection> sections = <PalaceSection>[];
      String? sessionTitle;

      for (int i = 0; i < chunks.length; i++) {
        final TextChunk chunk = chunks[i];

        // Extract symbols from chunk.
        final SymbolExtractionResult extraction =
            await gemini.extractSymbols(chunk.text);

        if (i == 0) sessionTitle = extraction.title;

        // Build image prompt.
        final String imagePrompt = PalaceGenerator.buildImagePrompt(
          environment: extraction.environment,
          symbols: extraction.symbols,
        );

        // Generate image.
        List<int>? imageBytes;
        try {
          imageBytes = await gemini.generateImage(imagePrompt);
        } catch (e) {
          // Image generation may fail; continue without image.
          debugPrint('Image generation failed for section $i: $e');
        }

        sections.add(PalaceSection(
          id: '${sessionId}_$i',
          title: extraction.title,
          bodyText: chunk.text,
          symbols: extraction.symbols,
          imagePrompt: imagePrompt,
          imageBytes: imageBytes,
          environment: extraction.environment,
        ));

        // Update session progressively.
        session = session.copyWith(
          title: sessionTitle,
          sections: List<PalaceSection>.from(sections),
          status: SessionStatus.processing,
        );
        SessionStore.save(session);
        if (mounted) _loadSessions();
      }

      // Mark complete.
      session = session.copyWith(status: SessionStatus.complete);
      SessionStore.save(session);
    } catch (e) {
      session = session.copyWith(
        status: SessionStatus.error,
        errorMessage: e.toString(),
      );
      SessionStore.save(session);
      if (mounted) _showSnackBar('Processing failed: $e');
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
        _loadSessions();
      }
    }
  }

  void _openSession(PalaceSession session) {
    if (session.sections.isEmpty) {
      _showSnackBar('This session has no generated sections yet.');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PalaceViewerScreen(session: session),
      ),
    );
  }

  void _deleteSession(String sessionId) {
    SessionStore.delete(sessionId);
    _loadSessions();
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFF030A1A),
      drawer: SessionDrawer(
        sessions: _sessions,
        onSessionTap: (PalaceSession session) {
          Navigator.of(context).pop(); // Close drawer.
          _openSession(session);
        },
        onDeleteSession: _deleteSession,
        onSettingsTap: () {
          Navigator.of(context).pop();
          _openSettings();
        },
      ),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A1628),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text(
          'Memory Palace',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          // Session cards area (scrollable).
          Expanded(
            child: _sessions.isEmpty
                ? _buildEmptyState()
                : _buildSessionList(),
          ),

          // Processing indicator.
          if (_isProcessing)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Extracting symbols and generating images...',
                    style: TextStyle(color: Color(0xFF6A8AB0), fontSize: 13),
                  ),
                ],
              ),
            ),

          // Text input area.
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.castle, size: 64, color: Color(0xFF1B3A5C)),
          SizedBox(height: 16),
          Text(
            'Paste text to create a memory palace',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF6A8AB0),
            ),
          ),
          SizedBox(height: 8),
          Text(
            'The 12-sector grid system will transform\n'
            'your content into spatial memory scenes.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Color(0xFF3A5A80)),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      reverse: true,
      itemCount: _sessions.length,
      itemBuilder: (BuildContext context, int index) {
        // Show in reverse order (oldest first, newest at bottom near input).
        final PalaceSession session =
            _sessions[_sessions.length - 1 - index];
        return _SessionCard(
          session: session,
          onTap: () => _openSession(session),
        );
      },
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(
        color: Color(0xFF0A1628),
        border: Border(
          top: BorderSide(color: Color(0xFF1B3A5C)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200),
                child: TextField(
                  key: const Key('paste_text_input'),
                  controller: _textController,
                  maxLines: null,
                  style: const TextStyle(
                    color: Color(0xFFF2F6FF),
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Paste your text content here...',
                    hintStyle: const TextStyle(color: Color(0xFF3A5A80)),
                    filled: true,
                    fillColor: const Color(0xFF060E1F),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              key: const Key('submit_text_button'),
              onPressed: _isProcessing ? null : _submitText,
              icon: const Icon(Icons.send),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFF1B6FA8),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF1B3A5C),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A card displaying a session in the chat-like list.
class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.session,
    required this.onTap,
  });

  final PalaceSession session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool hasImage = session.sections.isNotEmpty &&
        session.sections.first.imageBytes != null;

    return GestureDetector(
      onTap: session.sections.isNotEmpty ? onTap : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF0A1628),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF1B3A5C)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Title row.
            Row(
              children: <Widget>[
                _statusIcon(),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    session.displayTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFF2F6FF),
                    ),
                  ),
                ),
                if (session.sections.isNotEmpty)
                  Text(
                    '${session.sections.length} scene${session.sections.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF4BA3FF),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            // Preview text.
            Text(
              _previewText(),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF6A8AB0),
                height: 1.4,
              ),
            ),

            // Thumbnail row (if images exist).
            if (hasImage) ...<Widget>[
              const SizedBox(height: 10),
              SizedBox(
                height: 60,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: session.sections.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (BuildContext context, int index) {
                    final PalaceSection section = session.sections[index];
                    if (section.imageBytes == null) {
                      return const SizedBox.shrink();
                    }
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.memory(
                        Uint8List.fromList(section.imageBytes!),
                        width: 80,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    );
                  },
                ),
              ),
            ],

            // Error message.
            if (session.status == SessionStatus.error &&
                session.errorMessage != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                session.errorMessage!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFFFF5252),
                ),
              ),
            ],

            // Open button.
            if (session.sections.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onTap,
                  icon: const Icon(Icons.visibility, size: 16),
                  label: const Text('Open Palace'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF4BA3FF),
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statusIcon() {
    final IconData icon = switch (session.status) {
      SessionStatus.pending => Icons.hourglass_empty,
      SessionStatus.processing => Icons.sync,
      SessionStatus.complete => Icons.check_circle,
      SessionStatus.error => Icons.error_outline,
    };
    final Color color = switch (session.status) {
      SessionStatus.pending => const Color(0xFF6A8AB0),
      SessionStatus.processing => const Color(0xFF4BA3FF),
      SessionStatus.complete => const Color(0xFF4CAF50),
      SessionStatus.error => const Color(0xFFFF5252),
    };
    return Icon(icon, size: 18, color: color);
  }

  String _previewText() {
    final String text = session.rawText;
    if (text.length <= 200) return text;
    return '${text.substring(0, 197)}...';
  }
}
