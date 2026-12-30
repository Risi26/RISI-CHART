import 'package:flutter/material.dart';

import '../../../../data/services/update_service.dart';
import '../../../core/theme/app_theme.dart';
import '../view_models/settings_view_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.viewModel});

  final SettingsViewModel viewModel;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _checkingUpdate = false;

  Future<void> _configureUpdateToken() async {
    final controller = TextEditingController(
      text: widget.viewModel.settings.githubUpdateToken,
    );
    final updated = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('GitHub Read-Only Token'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Needed only while Risi26/RISI-CHART is private. Create a fine-grained token with Contents: Read-only access for this repo. It stays saved only on this phone.',
              style: TextStyle(
                fontSize: 12.5,
                color: context.risi.subtleText,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(
                labelText: 'Token',
                hintText: 'github_pat_...',
              ),
            ),
          ],
        ),
        actions: [
          if (widget.viewModel.settings.githubUpdateToken.isNotEmpty)
            TextButton(
              onPressed: () => Navigator.of(context).pop(''),
              child: const Text('Clear'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updated != null) {
      await widget.viewModel.setGithubUpdateToken(updated);
    }
  }

  Future<void> _checkForUpdates() async {
    if (_checkingUpdate) return;
    setState(() => _checkingUpdate = true);

    try {
      final result = await widget.viewModel.checkForUpdate();
      if (!mounted) return;
      final update = result.update;
      if (update == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'You are on the latest version (v${widget.viewModel.installedVersion}).',
            ),
          ),
        );
        return;
      }

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _UpdateDownloadDialog(
          viewModel: widget.viewModel,
          release: update,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Update check failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _checkingUpdate = false);
      }
    }
  }

  Future<void> _pickTime() async {
    final current = widget.viewModel.settings.reminderTime;
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked != null) {
      await widget.viewModel.setReminderTime(picked);
    }
  }

  Future<void> _editMessage() async {
    final controller = TextEditingController(
      text: widget.viewModel.settings.reminderMessage,
    );
    final updated = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reminder Message'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Gentle reminder text...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updated != null) {
      await widget.viewModel.setReminderMessage(updated);
    }
  }

  Future<void> _exportBackup() async {
    try {
      await widget.viewModel.exportAllBackup();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup failed: $e')),
        );
      }
    }
  }

  Future<void> _importBackup() async {
    try {
      final count = await widget.viewModel.importBackup();
      if (!mounted || count == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            count == 0
                ? 'No projects found in that backup.'
                : 'Imported $count project(s) successfully.',
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not import backup: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.risi;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, _) {
            final settings = widget.viewModel.settings;
            final timeLabel = settings.reminderTime.format(context);

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  children: [
                    _SectionHeader(label: 'Appearance'),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SegmentedButton<ThemeMode>(
                              segments: const [
                                ButtonSegment(
                                  value: ThemeMode.light,
                                  label: Text('Light'),
                                  icon: Icon(Icons.light_mode_outlined, size: 17),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.dark,
                                  label: Text('Dark'),
                                  icon: Icon(Icons.dark_mode_outlined, size: 17),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.system,
                                  label: Text('Auto'),
                                  icon: Icon(Icons.brightness_auto_outlined, size: 17),
                                ),
                              ],
                              selected: {settings.themeMode},
                              onSelectionChanged: (selection) {
                                widget.viewModel.setThemeMode(selection.first);
                              },
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Color Theme',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: palette.subtleText,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...RisiThemes.presets.map((preset) {
                              final selected =
                                  settings.themePresetId == preset.id;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => widget.viewModel
                                      .setThemePreset(preset.id),
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 160),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? theme.colorScheme.primary
                                              .withValues(alpha: 0.08)
                                          : palette.canvas,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: selected
                                            ? theme.colorScheme.primary
                                            : palette.cellBorder,
                                        width: selected ? 1.5 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        // Mini 3-color theme swatch preview
                                        Container(
                                          width: 36,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                              color: palette.cellBorder,
                                            ),
                                          ),
                                          clipBehavior: Clip.antiAlias,
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Container(
                                                  color: preset.swatchLight,
                                                ),
                                              ),
                                              Expanded(
                                                child: Container(
                                                  color: preset.swatchAccent,
                                                ),
                                              ),
                                              Expanded(
                                                child: Container(
                                                  color: preset.swatchDark,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                preset.name,
                                                style: const TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              Text(
                                                preset.subtitle,
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  color: palette.subtleText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (selected)
                                          Icon(
                                            Icons.check_circle_rounded,
                                            size: 19,
                                            color: theme.colorScheme.primary,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _SectionHeader(label: 'Daily Reminder'),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Column(
                        children: [
                          SwitchListTile(
                            title: const Text('Enable daily reminder'),
                            subtitle: const Text(
                              'Gentle offline notification every day',
                            ),
                            value: settings.reminderEnabled,
                            onChanged: (value) async {
                              final ok = await widget.viewModel
                                  .setReminderEnabled(value);
                              if (!ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Notification permission was denied.',
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.schedule_rounded),
                            title: const Text('Reminder time'),
                            trailing: Text(
                              timeLabel,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            onTap: _pickTime,
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.chat_bubble_outline_rounded),
                            title: const Text('Reminder message'),
                            subtitle: Text(
                              settings.reminderMessage,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: _editMessage,
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.notifications_active_outlined),
                            title: const Text('Send test notification'),
                            onTap: widget.viewModel.sendTestReminder,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _SectionHeader(label: 'Offline Backup & Restore'),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.file_upload_outlined),
                            title: const Text('Export all projects (JSON)'),
                            subtitle: const Text(
                              'Save a complete backup file to share or keep safe',
                            ),
                            onTap: _exportBackup,
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.file_download_outlined),
                            title: const Text('Import backup (JSON)'),
                            subtitle: const Text(
                              'Adds imported charts without overwriting existing ones',
                            ),
                            onTap: _importBackup,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _SectionHeader(label: 'Updates (GitHub Releases)'),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Column(
                        children: [
                          ListTile(
                            leading: _checkingUpdate
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.system_update_rounded),
                            title: const Text('Check for updates'),
                            subtitle: Text(
                              'Installed: v${widget.viewModel.installedVersion}',
                            ),
                            onTap: _checkingUpdate ? null : _checkForUpdates,
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.key_rounded),
                            title: const Text('Private repo access token'),
                            subtitle: Text(
                              settings.githubUpdateToken.isEmpty
                                  ? 'Not set (required for private repo)'
                                  : 'Saved locally on this device',
                            ),
                            trailing: Icon(
                              settings.githubUpdateToken.isEmpty
                                  ? Icons.chevron_right_rounded
                                  : Icons.check_circle_rounded,
                              size: 19,
                              color: settings.githubUpdateToken.isEmpty
                                  ? palette.subtleText
                                  : palette.doneAccent,
                            ),
                            onTap: _configureUpdateToken,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _SectionHeader(label: 'About'),
                    Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        leading: const Icon(Icons.grid_view_rounded),
                        title: const Text('RISI CHART'),
                        subtitle: Text(
                          'Version ${widget.viewModel.installedVersion}  •  100% offline Mandala Chart planner',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _UpdateDownloadDialog extends StatefulWidget {
  const _UpdateDownloadDialog({
    required this.viewModel,
    required this.release,
  });

  final SettingsViewModel viewModel;
  final ReleaseInfo release;

  @override
  State<_UpdateDownloadDialog> createState() => _UpdateDownloadDialogState();
}

class _UpdateDownloadDialogState extends State<_UpdateDownloadDialog> {
  bool _isDownloading = false;
  double _progress = 0;
  String? _downloadedPath;
  String? _error;

  String get _sizeLabel {
    final bytes = widget.release.assetSizeBytes;
    if (bytes <= 0) return '';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _downloadAndInstall() async {
    setState(() {
      _isDownloading = true;
      _error = null;
      _progress = 0;
    });

    try {
      final path = _downloadedPath ??
          await widget.viewModel.downloadUpdateApk(
            widget.release,
            onProgress: (p) {
              if (mounted) setState(() => _progress = p);
            },
          );
      if (!mounted) return;
      setState(() {
        _downloadedPath = path;
        _isDownloading = false;
      });

      final launched = await widget.viewModel.installUpdateApk(path);
      if (!mounted) return;
      if (!launched) {
        setState(() {
          _error =
              'Allow "Install unknown apps" for RISI CHART in Settings, then tap Install APK again.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isDownloading = false;
          _error = 'Download failed: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.risi;
    final notes = widget.release.releaseNotes;
    final percent = (_progress * 100).round();

    return AlertDialog(
      title: Text('Update Available: ${widget.release.tagName}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'v${widget.viewModel.installedVersion}  →  v${widget.release.version}${_sizeLabel.isEmpty ? '' : '  •  $_sizeLabel'}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            if (notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: palette.canvas,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: palette.cellBorder),
                ),
                child: Text(
                  notes,
                  style: const TextStyle(fontSize: 12.5, height: 1.4),
                ),
              ),
            ],
            if (_isDownloading) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(value: _progress > 0 ? _progress : null),
              const SizedBox(height: 6),
              Text(
                _downloadedPath == null
                    ? 'Downloading... $percent%'
                    : 'Opening installer...',
                style: TextStyle(fontSize: 12, color: palette.subtleText),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(
                  fontSize: 12.5,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isDownloading ? null : () => Navigator.of(context).pop(),
          child: const Text('Later'),
        ),
        FilledButton(
          onPressed: _isDownloading ? null : _downloadAndInstall,
          child: Text(_downloadedPath == null ? 'Download & Install' : 'Install APK'),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
          color: context.risi.subtleText,
        ),
      ),
    );
  }
}
