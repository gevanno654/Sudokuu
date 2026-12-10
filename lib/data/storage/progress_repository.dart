import 'dart:convert';

import '../../core/app_constants.dart';
import '../models/progress.dart';
import 'key_value_store.dart';

class ProgressRepository {
  ProgressRepository(this._store);

  final KeyValueStore _store;

  Future<Progress> load(DateTime now) async {
    final raw = _store.getString(kProgressKey);
    if (raw == null) return Progress.empty(now);
    Progress progress;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return Progress.empty(now);
      progress = Progress.fromJson(json);
    } catch (_) {
      return Progress.empty(now);
    }

    final reset = progress.withMonthlyReset(now);
    if (!identical(reset, progress)) {
      await save(reset);
    }
    return reset;
  }

  Future<void> save(Progress progress) async {
    await _store.setString(kProgressKey, jsonEncode(progress.toJson()));
  }
}