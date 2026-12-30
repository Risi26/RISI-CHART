import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/app_settings.dart';

/// Persists lightweight app preferences offline via SharedPreferences.
class SettingsService {
  static const _kThemeMode = 'theme_mode';
  static const _kThemePreset = 'theme_preset_id';
  static const _kReminderEnabled = 'reminder_enabled';
  static const _kReminderHour = 'reminder_hour';
  static const _kReminderMinute = 'reminder_minute';
  static const _kReminderMessage = 'reminder_message';
  static const _kGithubUpdateToken = 'github_update_token';

  Future<AppSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final modeName = prefs.getString(_kThemeMode) ?? 'system';
    final themeMode = switch (modeName) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    return AppSettings(
      themeMode: themeMode,
      themePresetId: prefs.getString(_kThemePreset) ?? 'calm_minimal',
      reminderEnabled: prefs.getBool(_kReminderEnabled) ?? false,
      reminderHour: prefs.getInt(_kReminderHour) ?? 20,
      reminderMinute: prefs.getInt(_kReminderMinute) ?? 0,
      reminderMessage:
          prefs.getString(_kReminderMessage) ??
          'Take 2 minutes to review your Mandala goals today.',
      githubUpdateToken: prefs.getString(_kGithubUpdateToken) ?? '',
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    final modeName = switch (settings.themeMode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };

    await prefs.setString(_kThemeMode, modeName);
    await prefs.setString(_kThemePreset, settings.themePresetId);
    await prefs.setBool(_kReminderEnabled, settings.reminderEnabled);
    await prefs.setInt(_kReminderHour, settings.reminderHour);
    await prefs.setInt(_kReminderMinute, settings.reminderMinute);
    await prefs.setString(_kReminderMessage, settings.reminderMessage);
    await prefs.setString(_kGithubUpdateToken, settings.githubUpdateToken);
  }
}
