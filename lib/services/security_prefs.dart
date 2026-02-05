import 'package:shared_preferences/shared_preferences.dart';

class SecurityPrefs {
  static const _kLockApp = 'security_lock_app';
  static const _kHideSensitive = 'security_hide_sensitive';

  static Future<bool> getLockEnabled() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_kLockApp) ?? false;
  }

  static Future<void> setLockEnabled(bool v) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kLockApp, v);
  }

  static Future<bool> getHideSensitive() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_kHideSensitive) ?? true;
  }

  static Future<void> setHideSensitive(bool v) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kHideSensitive, v);
  }
}
