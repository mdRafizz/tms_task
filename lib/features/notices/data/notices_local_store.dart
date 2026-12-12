import 'package:shared_preferences/shared_preferences.dart';

/// Persists read flags so they survive an app restart.
class NoticesLocalStore {
  NoticesLocalStore(this._prefs);

  static const _key = 'read_notice_ids';
  final SharedPreferences _prefs;

  Set<String> readIds() => (_prefs.getStringList(_key) ?? const []).toSet();

  Future<void> addReadIds(Iterable<String> ids) async {
    final all = readIds()..addAll(ids);
    await _prefs.setStringList(_key, all.toList());
  }
}
