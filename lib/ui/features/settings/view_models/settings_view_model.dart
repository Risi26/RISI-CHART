import 'package:flutter/material.dart';

import '../../../../data/repositories/mandala_repository.dart';
import '../../../../data/services/export_service.dart';
import '../../../../data/services/notification_service.dart';
import '../../../../data/services/settings_service.dart';
import '../../../../data/services/update_service.dart';
import '../../../../domain/models/app_settings.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({
    required SettingsService settingsService,
    required NotificationService notificationService,
    required MandalaRepository repository,
    required ExportService exportService,
    required UpdateService updateService,
  }) : _settingsService = settingsService,
       _notificationService = notificationService,
       _repository = repository,
       _exportService = exportService,
       _updateService = updateService;

  final SettingsService _settingsService;
  final NotificationService _notificationService;
  final MandalaRepository _repository;
  final ExportService _exportService;
  final UpdateService _updateService;

  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;

  String _installedVersion = '1.3.0';
  String get installedVersion => _installedVersion;

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    _settings = await _settingsService.loadSettings();
    _installedVersion = await _updateService.getInstalledVersion();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _settings = _settings.copyWith(themeMode: mode);
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }

  Future<void> setThemePreset(String presetId) async {
    _settings = _settings.copyWith(themePresetId: presetId);
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }

  /// Enables or disables the daily local reminder. Returns false if notification
  /// permission was denied by the OS.
  Future<bool> setReminderEnabled(bool enabled) async {
    if (enabled) {
      final granted = await _notificationService.requestPermission();
      if (!granted) return false;
      _settings = _settings.copyWith(reminderEnabled: true);
      notifyListeners();
      await _settingsService.saveSettings(_settings);
      await _notificationService.scheduleDailyReminder(
        hour: _settings.reminderHour,
        minute: _settings.reminderMinute,
        message: _settings.reminderMessage,
      );
      return true;
    } else {
      _settings = _settings.copyWith(reminderEnabled: false);
      notifyListeners();
      await _settingsService.saveSettings(_settings);
      await _notificationService.cancelDailyReminder();
      return true;
    }
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    _settings = _settings.copyWith(
      reminderHour: time.hour,
      reminderMinute: time.minute,
    );
    notifyListeners();
    await _settingsService.saveSettings(_settings);
    if (_settings.reminderEnabled) {
      await _notificationService.scheduleDailyReminder(
        hour: time.hour,
        minute: time.minute,
        message: _settings.reminderMessage,
      );
    }
  }

  Future<void> setReminderMessage(String message) async {
    final trimmed = message.trim();
    _settings = _settings.copyWith(
      reminderMessage: trimmed.isEmpty
          ? 'Take 2 minutes to review your Mandala goals today.'
          : trimmed,
    );
    notifyListeners();
    await _settingsService.saveSettings(_settings);
    if (_settings.reminderEnabled) {
      await _notificationService.scheduleDailyReminder(
        hour: _settings.reminderHour,
        minute: _settings.reminderMinute,
        message: _settings.reminderMessage,
      );
    }
  }

  Future<void> sendTestReminder() async {
    await _notificationService.requestPermission();
    await _notificationService.sendTestNotification(
      message: _settings.reminderMessage,
    );
  }

  Future<void> exportAllBackup() async {
    final json = await _repository.exportAllProjectsJson();
    final dateStamp = DateTime.now().toIso8601String().split('T').first;
    await _exportService.shareJson(
      jsonContent: json,
      fileName: 'risi_chart_backup_$dateStamp',
      subject: 'RISI CHART Full Backup ($dateStamp)',
    );
  }

  /// Opens the native file picker and imports projects from JSON.
  /// Returns null if the user cancelled, or the number of imported projects.
  Future<int?> importBackup() async {
    final content = await _exportService.pickJsonBackupContent();
    if (content == null) return null;
    return _repository.importProjectsFromJson(content);
  }

  Future<void> setGithubUpdateToken(String token) async {
    _settings = _settings.copyWith(githubUpdateToken: token.trim());
    notifyListeners();
    await _settingsService.saveSettings(_settings);
  }

  /// Checks GitHub Releases and returns the latest [ReleaseInfo] if newer than
  /// the installed version, or null if already up to date.
  Future<({ReleaseInfo? update, String latestVersion})> checkForUpdate() async {
    final latest = await _updateService.fetchLatestRelease(
      token: _settings.githubUpdateToken,
    );
    final comparison = UpdateService.compareVersions(
      _installedVersion,
      latest.version,
    );
    return (
      update: comparison > 0 ? latest : null,
      latestVersion: latest.version,
    );
  }

  Future<String> downloadUpdateApk(
    ReleaseInfo release, {
    required void Function(double progress) onProgress,
  }) {
    return _updateService.downloadApk(
      release: release,
      token: _settings.githubUpdateToken,
      onProgress: onProgress,
    );
  }

  Future<bool> installUpdateApk(String apkPath) {
    return _updateService.installApk(apkPath);
  }
}
