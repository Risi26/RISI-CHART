import 'package:flutter/foundation.dart';

import '../../../../data/repositories/mandala_repository.dart';
import '../../../../domain/models/mandala_node.dart';
import '../../../../domain/models/mandala_project.dart';

class ChartViewModel extends ChangeNotifier {
  ChartViewModel({
    required MandalaRepository repository,
    required this.projectId,
  }) : _repository = repository;

  final MandalaRepository _repository;
  final String projectId;

  MandalaProject? _project;
  MandalaProject? get project => _project;

  List<MandalaNode> _allNodes = const [];
  List<MandalaNode> get allNodes => _allNodes;

  String? _currentNodeId;
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  MandalaNode? get currentNode {
    final id = _currentNodeId;
    if (id == null) return null;
    for (final node in _allNodes) {
      if (node.id == id) return node;
    }
    return null;
  }

  List<MandalaNode> get breadcrumbPath {
    final id = _currentNodeId;
    if (id == null) return const [];
    return MandalaRepository.buildPathToNode(id, _allNodes);
  }

  /// Returns the 8 surrounding slots (0..7) beneath any [parentId].
  List<MandalaNode?> slotsFor(String parentId) {
    final slots = List<MandalaNode?>.filled(8, null);
    for (final node in _allNodes) {
      if (node.parentId == parentId &&
          node.slotIndex >= 0 &&
          node.slotIndex < 8) {
        slots[node.slotIndex] = node;
      }
    }
    return slots;
  }

  /// Exactly 8 surrounding slots (0..7); null means empty slot.
  List<MandalaNode?> get surroundingSlots {
    final centerId = _currentNodeId;
    if (centerId == null) return List<MandalaNode?>.filled(8, null);
    return slotsFor(centerId);
  }

  List<({MandalaNode node, List<MandalaNode> path, bool matchedInDescription})>
  search(String query) {
    return MandalaRepository.searchNodes(query, _allNodes);
  }

  NodeProgress progressFor(String nodeId) {
    return MandalaRepository.computeNodeProgress(nodeId, _allNodes);
  }

  NodeProgress get currentProgress {
    final id = _currentNodeId;
    if (id == null) return NodeProgress.empty;
    return progressFor(id);
  }

  bool get canNavigateUp {
    final current = currentNode;
    return current != null && current.parentId != null;
  }

  Future<void> load({String? focusNodeId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _project = await _repository.getProject(projectId);
      _allNodes = await _repository.getProjectNodes(projectId);
      if (focusNodeId != null && _allNodes.any((n) => n.id == focusNodeId)) {
        _currentNodeId = focusNodeId;
      } else if (_currentNodeId == null ||
          !_allNodes.any((n) => n.id == _currentNodeId)) {
        _currentNodeId = _project?.rootNodeId;
      }
    } catch (e) {
      _error = 'Could not load chart: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void openNode(String nodeId) {
    if (_allNodes.any((n) => n.id == nodeId)) {
      _currentNodeId = nodeId;
      notifyListeners();
    }
  }

  bool navigateUp() {
    final parentId = currentNode?.parentId;
    if (parentId == null) return false;
    _currentNodeId = parentId;
    notifyListeners();
    return true;
  }

  Future<void> createSlotNode({
    required int slotIndex,
    required String title,
    String description = '',
  }) async {
    final center = currentNode;
    if (center == null || title.trim().isEmpty) return;

    await _repository.createChildNode(
      projectId: projectId,
      parentId: center.id,
      slotIndex: slotIndex,
      title: title,
      description: description,
    );
    await load(focusNodeId: center.id);
  }

  Future<void> updateNodeDetails({
    required MandalaNode node,
    String? title,
    String? description,
    bool? isDone,
  }) async {
    final nextTitle = (title ?? node.title).trim();
    if (nextTitle.isEmpty) return;

    await _repository.updateNode(
      node.copyWith(
        title: nextTitle,
        description: description ?? node.description,
        isDone: isDone ?? node.isDone,
      ),
    );
    await load(focusNodeId: _currentNodeId);
  }

  Future<void> toggleDone(MandalaNode node) async {
    await _repository.toggleNodeDone(node);
    await load(focusNodeId: _currentNodeId);
  }

  Future<void> swapSlots(int slotA, int slotB) async {
    final center = currentNode;
    if (center == null || slotA == slotB) return;

    await _repository.swapSlotPositions(
      projectId: projectId,
      parentId: center.id,
      slotA: slotA,
      slotB: slotB,
    );
    await load(focusNodeId: center.id);
  }

  Future<void> deleteNode(MandalaNode node) async {
    final centerId = _currentNodeId;
    await _repository.deleteNodeSubtree(
      projectId: projectId,
      nodeId: node.id,
    );
    await load(focusNodeId: centerId == node.id ? node.parentId : centerId);
  }
}
