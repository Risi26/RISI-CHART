import 'package:flutter/material.dart';

/// Persisted user preferences. Structured so new theme presets can be added
/// cleanly in future versions without breaking existing settings.
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.themePresetId = 'calm_minimal',
    this.reminderEnabled = false,
    this.reminderHour = 20,
    this.reminderMinute = 0,
    this.reminderMessage = 'Take 2 minutes to review your Mandala goals today.',
  });

  final ThemeMode themeMode;
  final String themePresetId;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final String reminderMessage;

  TimeOfDay get reminderTime => TimeOfDay(hour: reminderHour, minute: reminderMinute);

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? themePresetId,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    String? reminderMessage,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      themePresetId: themePresetId ?? this.themePresetId,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      reminderMessage: reminderMessage ?? this.reminderMessage,
    );
  }
}
