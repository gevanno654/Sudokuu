import 'dart:convert';

import '../../core/app_constants.dart';
import '../models/settings.dart';
import 'key_value_store.dart';

class SettingsRepository {
  SettingsRepository(this._store);

  final KeyValueStore _store;

  Future<Settings> load() async {
    final raw = _store.getString(kSettingsKey);
    if (raw == null) return const Settings();
    try {
      final json = jsonDecode(raw);
      if (json is Map<String, dynamic>) return Settings.fromJson(json);
    } catch (_) {
      // Corrupt data falls back to defaults rather than blocking startup.
    }
    return const Settings();
  }

  Future<void> save(Settings settings) async {
    await _store.setString(kSettingsKey, jsonEncode(settings.toJson()));
  }
}