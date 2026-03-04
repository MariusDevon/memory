import 'dart:convert';

import 'package:memory/features/palace/domain/palace_session.dart';

import 'session_store_stub.dart'
    if (dart.library.html) 'session_store_web.dart' as platform;

/// Persists [PalaceSession]s using platform-appropriate storage.
///
/// Native: writes JSON files via dart:io.
/// Web: uses localStorage.
///
/// This is a simple JSON-based store. It can be replaced with drift / SQLite
/// when build_runner is available.
class SessionStore {
  SessionStore._();

  static const String _storageKey = 'palace_sessions';

  /// Load all saved sessions.
  static List<PalaceSession> loadAll() {
    final String? raw = platform.readString(_storageKey);
    if (raw == null || raw.isEmpty) return <PalaceSession>[];
    try {
      final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((dynamic e) =>
              PalaceSession.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((PalaceSession a, PalaceSession b) =>
            b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return <PalaceSession>[];
    }
  }

  /// Save all sessions (overwrites previous data).
  static void saveAll(List<PalaceSession> sessions) {
    final String encoded = jsonEncode(
      sessions.map((PalaceSession s) => s.toJson()).toList(),
    );
    platform.writeString(_storageKey, encoded);
  }

  /// Save or update a single session.
  static void save(PalaceSession session) {
    final List<PalaceSession> all = loadAll();
    final int index = all.indexWhere(
      (PalaceSession s) => s.id == session.id,
    );
    if (index >= 0) {
      all[index] = session;
    } else {
      all.insert(0, session);
    }
    saveAll(all);
  }

  /// Delete a session by id.
  static void delete(String sessionId) {
    final List<PalaceSession> all = loadAll();
    all.removeWhere((PalaceSession s) => s.id == sessionId);
    saveAll(all);
  }
}
