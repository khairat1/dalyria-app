import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/places/data/discover_filters.dart';

/// Settings kept on the phone (not in the database): language, the
/// notifications switch and the default area. Saved with shared_preferences.
class AppSettings {
  /// null = follow the phone's language (Arabic when it is not Arabic/English).
  final ValueNotifier<Locale?> locale = ValueNotifier<Locale?>(null);
  final ValueNotifier<bool> notifications = ValueNotifier<bool>(true);
  final ValueNotifier<int?> defaultAreaId = ValueNotifier<int?>(null);

  SharedPreferences? _prefs;

  /// Call once before runApp. If reading fails, defaults are used.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _prefs = prefs;
      final code = prefs.getString('language');
      locale.value = code == null ? null : Locale(code);
      notifications.value = prefs.getBool('notifications') ?? true;
      defaultAreaId.value = prefs.getInt('default_area');
      // The default area is where Home and Discover start.
      discoverFilters.areaId.value = defaultAreaId.value;
    } catch (_) {}
  }

  void setLocale(Locale? value) {
    locale.value = value;
    if (value == null) {
      _prefs?.remove('language');
    } else {
      _prefs?.setString('language', value.languageCode);
    }
  }

  void setNotifications(bool value) {
    notifications.value = value;
    _prefs?.setBool('notifications', value);
  }

  void setDefaultArea(int? areaId) {
    defaultAreaId.value = areaId;
    if (areaId == null) {
      _prefs?.remove('default_area');
    } else {
      _prefs?.setInt('default_area', areaId);
    }
  }
}

final AppSettings appSettings = AppSettings();
