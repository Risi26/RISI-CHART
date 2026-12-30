import 'package:flutter/foundation.dart';

import '../../../../data/repositories/mandala_repository.dart';
import '../../../../data/repositories/template_repository.dart';
import '../../../../data/services/export_service.dart';
import '../../../../domain/models/chart_template.dart';
import '../../../../domain/models/mandala_project.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required MandalaRepository repository,
    required ExportService exportService,
    TemplateRepository templateRepository = const TemplateRepository(),
  }) : _repository = repository,
       _exportService = exportService,
       _templateRepository = templateRepository;

  final MandalaRepository _repository;
  final ExportService _exportService;
  final TemplateRepository _templateRepository;

  List<ProjectSummary> _projects = const [];
  List<ProjectSummary> get projects => _projects;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  List<ChartTemplate> get templates => TemplateRepository.templates;

  Future<void> loadProjects() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _projects = await _repository.getProjectSummaries();
    } catch (e) {
      _error = 'Could not load projects: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<MandalaProject> createProject({
    required String name,
    required String templateId,
  }) async {
    final template = _templateRepository.getById(templateId);
    final project = await _repository.createProject(
      name: name,
      template: template,
    );
    await loadProjects();
    return project;
  }

  Future<void> renameProject(String projectId, String newName) async {
    await _repository.renameProject(projectId, newName);
    await loadProjects();
  }

  Future<void> duplicateProject(String projectId) async {
    await _repository.duplicateProject(projectId);
    await loadProjects();
  }

  Future<void> deleteProject(String projectId) async {
    await _repository.deleteProject(projectId);
    await loadProjects();
  }

  Future<void> exportProjectBackup(ProjectSummary summary) async {
    final json = await _repository.exportProjectJson(summary.project.id);
    await _exportService.shareJson(
      jsonContent: json,
      fileName: '${summary.project.name}_backup',
      subject: '${summary.project.name} - RISI CHART Backup',
    );
  }
}
