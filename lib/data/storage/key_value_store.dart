import 'package:shared_preferences/shared_preferences.dart';

/// Narrow storage seam so repositories can be tested without a platform.
abstract class KeyValueStore {
  String? getString(String key);
  Future<void> setString(String key, String value);
  Future<void> remove(String key);
}

/// Production store backed by SharedPreferences.
class SharedPrefsStore implements KeyValueStore {
  SharedPrefsStore._(this._prefs);

  final SharedPreferences _prefs;

  static Future<SharedPrefsStore> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SharedPrefsStore._(prefs);
  }

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  @override
  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }
}

/// Test-friendly in-memory store.
class InMemoryStore implements KeyValueStore {
  InMemoryStore([Map<String, String>? values])
      : _values = values == null ? <String, String>{} : Map.of(values);

  final Map<String, String> _values;

  @override
  String? getString(String key) => _values[key];

  @override
  Future<void> setString(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }
}