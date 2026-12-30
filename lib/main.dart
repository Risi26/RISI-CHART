import 'package:flutter/material.dart';

import 'data/repositories/mandala_repository.dart';
import 'data/services/database_service.dart';
import 'data/services/export_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/settings_service.dart';
import 'data/services/update_service.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/core/widgets/sakura_ambient_overlay.dart';
import 'ui/features/home/view_models/home_view_model.dart';
import 'ui/features/home/views/home_screen.dart';
import 'ui/features/settings/view_models/settings_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final databaseService = DatabaseService();
  final settingsService = SettingsService();
  final notificationService = NotificationService();
  final exportService = ExportService();
  final updateService = UpdateService();
  final repository = MandalaRepository(databaseService: databaseService);

  final settingsViewModel = SettingsViewModel(
    settingsService: settingsService,
    notificationService: notificationService,
    repository: repository,
    exportService: exportService,
    updateService: updateService,
  );
  await settingsViewModel.load();

  final homeViewModel = HomeViewModel(
    repository: repository,
    exportService: exportService,
  );

  runApp(
    RisiChartApp(
      repository: repository,
      exportService: exportService,
      homeViewModel: homeViewModel,
      settingsViewModel: settingsViewModel,
    ),
  );
}

class RisiChartApp extends StatelessWidget {
  const RisiChartApp({
    super.key,
    required this.repository,
    required this.exportService,
    required this.homeViewModel,
    required this.settingsViewModel,
  });

  final MandalaRepository repository;
  final ExportService exportService;
  final HomeViewModel homeViewModel;
  final SettingsViewModel settingsViewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settingsViewModel,
      builder: (context, _) {
        final preset = RisiThemes.byId(
          settingsViewModel.settings.themePresetId,
        );
        final isSakura = preset.id == RisiThemes.sakuraId;
        return MaterialApp(
          title: 'RISI CHART',
          debugShowCheckedModeBanner: false,
          theme: preset.light,
          darkTheme: preset.dark,
          themeMode: settingsViewModel.settings.themeMode,
          builder: (context, child) {
            return SakuraAmbientOverlay(
              enabled: isSakura,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: HomeScreen(
            viewModel: homeViewModel,
            repository: repository,
            exportService: exportService,
            settingsViewModel: settingsViewModel,
          ),
        );
      },
    );
  }
}
