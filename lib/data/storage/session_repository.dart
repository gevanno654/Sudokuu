import 'dart:convert';

import '../../core/app_constants.dart';
import '../models/game_session.dart';
import 'key_value_store.dart';

class SessionRepository {
  SessionRepository(this._store);

  final KeyValueStore _store;

  Future<GameSession?> load() async {
    final raw = _store.getString(kSessionKey);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return null;
      return GameSession.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(GameSession session) async {
    await _store.setString(kSessionKey, jsonEncode(session.toJson()));
  }

  Future<void> clear() async {
    await _store.remove(kSessionKey);
  }
}