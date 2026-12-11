import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferências do app guardadas no aparelho (lembretes e tema).
class AppSettings {
  static const _kReminder = 'reminder_enabled';
  static const _kHour = 'reminder_hour';
  static const _kMinute = 'reminder_minute';
  static const _kDeadline = 'deadline_alerts';
  static const _kTheme = 'theme_mode';

  SharedPreferences? _prefs;

  /// Tema escolhido; o AppWidget escuta para trocar na hora.
  final themeMode = ValueNotifier<ThemeMode>(ThemeMode.system);

  Future<SharedPreferences> get _p async =>
      _prefs ??= await SharedPreferences.getInstance();

  Future<void> load() async {
    final p = await _p;
    themeMode.value = ThemeMode.values[p.getInt(_kTheme) ?? 0];
  }

  Future<bool> get reminderEnabled async =>
      (await _p).getBool(_kReminder) ?? false;

  Future<TimeOfDay> get reminderTime async {
    final p = await _p;
    return TimeOfDay(
        hour: p.getInt(_kHour) ?? 18, minute: p.getInt(_kMinute) ?? 0);
  }

  Future<bool> get deadlineAlerts async =>
      (await _p).getBool(_kDeadline) ?? true;

  Future<void> setReminder(bool enabled, TimeOfDay time) async {
    final p = await _p;
    await p.setBool(_kReminder, enabled);
    await p.setInt(_kHour, time.hour);
    await p.setInt(_kMinute, time.minute);
  }

  Future<void> setDeadlineAlerts(bool enabled) async =>
      (await _p).setBool(_kDeadline, enabled);

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    await (await _p).setInt(_kTheme, mode.index);
  }
}
