import 'package:shared_preferences/shared_preferences.dart';

class CalendarPreferenceService {
  static const String _prefix = 'calendar_disabled_';

  Future<bool> isItemEnabled(String id) async {
    final prefs = await SharedPreferences.getInstance();
    // Default to true (enabled) if not set
    return !(prefs.getBool('$_prefix$id') ?? false);
  }

  Future<void> setItemEnabled(String id, bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    // We store 'disabled' state so that default (null) is enabled
    await prefs.setBool('$_prefix$id', !enabled);
  }
}
