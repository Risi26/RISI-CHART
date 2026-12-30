import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/chart_template.dart';
import '../../domain/models/mandala_node.dart';
import '../../domain/models/mandala_project.dart';
import '../services/database_service.dart';

/// Single source of truth for all Mandala projects and unlimited-depth trees.
class MandalaRepository {
  MandalaRepository({
    required DatabaseService databaseService,
    Uuid? uuid,
  }) : _databaseService = databaseService,
       _uuid = uuid ?? const Uuid();

  static const int backupSchemaVersion = 1;

  final DatabaseService _databaseService;
  final Uuid _uuid;

  Future<Database> get _db => _databaseService.database;

  Future<List<ProjectSummary>> getProjectSummaries() async {
    final db = await _db;
    final projectRows = await db.query(
      'projects',
      orderBy: 'updated_at DESC',
    );
    if (projectRows.isEmpty) return const [];

    final nodeRows = await db.query('nodes');
    final nodesByProject = <String, List<MandalaNode>>{};
    for (final row in nodeRows) {
      final node = MandalaNode.fromDbMap(row);
      nodesByProject.putIfAbsent(node.projectId, () => []).add(node);
    }

    return projectRows.map((row) {
      final project = MandalaProject.fromDbMap(row);
      final nodes = nodesByProject[project.id] ?? const [];
      final progress = computeNodeProgress(project.rootNodeId, nodes);
      return ProjectSummary(project: project, progress: progress);
    }).toList();
  }

  Future<MandalaProject?> getProject(String projectId) async {
    final db = await _db;
    final rows = await db.query(
      'projects',
      where: 'id = ?',
      whereArgs: [projectId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return MandalaProject.fromDbMap(rows.first);
  }

  Future<List<MandalaNode>> getProjectNodes(String projectId) async {
    final db = await _db;
    final rows = await db.query(
      'nodes',
      where: 'project_id = ?',
      whereArgs: [projectId],
      orderBy: 'slot_index ASC',
    );
    return rows.map(MandalaNode.fromDbMap).toList();
  }

  Future<MandalaProject> createProject({
    required String name,
    required ChartTemplate template,
  }) async {
    final db = await _db;
    final now = DateTime.now();
    final trimmedName = name.trim().isEmpty ? 'Untitled Chart' : name.trim();
    final projectId = _uuid.v4();
    final rootNodeId = _uuid.v4();

    final project = MandalaProject(
      id: projectId,
      rootNodeId: rootNodeId,
      name: trimmedName,
      createdAt: now,
      updatedAt: now,
    );

    final nodesToInsert = <MandalaNode>[
      MandalaNode(
        id: rootNodeId,
        projectId: projectId,
        parentId: null,
        slotIndex: -1,
        title: trimmedName,
        description: template.rootDescription,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    void addChildren(String parentId, List<TemplateNodeSpec> specs) {
      for (var i = 0; i < specs.length && i < 8; i++) {
        final spec = specs[i];
        final childId = _uuid.v4();
        nodesToInsert.add(
          MandalaNode(
            id: childId,
            projectId: projectId,
            parentId: parentId,
            slotIndex: i,
            title: spec.title,
            description: spec.description,
            createdAt: now,
            updatedAt: now,
          ),
        );
        if (spec.children.isNotEmpty) {
          addChildren(childId, spec.children);
        }
      }
    }

    if (!template.isBlank) {
      addChildren(rootNodeId, template.pillars);
    }

    await db.transaction((txn) async {
      await txn.insert('projects', project.toDbMap());
      for (final node in nodesToInsert) {
        await txn.insert('nodes', node.toDbMap());
      }
    });

    return project;
  }

  Future<void> renameProject(String projectId, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;

    final db = await _db;
    final now = DateTime.now().toIso8601String();
    await db.transaction((txn) async {
      final rows = await txn.query(
        'projects',
        where: 'id = ?',
        whereArgs: [projectId],
        limit: 1,
      );
      if (rows.isEmpty) return;
      final rootId = rows.first['root_node_id']! as String;

      await txn.update(
        'projects',
        {'name': trimmed, 'updated_at': now},
        where: 'id = ?',
        whereArgs: [projectId],
      );
      await txn.update(
        'nodes',
        {'title': trimmed, 'updated_at': now},
        where: 'id = ?',
        whereArgs: [rootId],
      );
    });
  }

  Future<MandalaProject> duplicateProject(String projectId) async {
    final db = await _db;
    final project = await getProject(projectId);
    if (project == null) {
      throw StateError('Project not found: $projectId');
    }
    final oldNodes = await getProjectNodes(projectId);
    final now = DateTime.now();
    final newProjectId = _uuid.v4();
    final idMap = <String, String>{};
    for (final node in oldNodes) {
      idMap[node.id] = _uuid.v4();
    }

    final newName = '${project.name} (Copy)';
    final newRootId = idMap[project.rootNodeId]!;
    final newProject = MandalaProject(
      id: newProjectId,
      rootNodeId: newRootId,
      name: newName,
      createdAt: now,
      updatedAt: now,
    );

    await db.transaction((txn) async {
      await txn.insert('projects', newProject.toDbMap());
      for (final old in oldNodes) {
        final copy = MandalaNode(
          id: idMap[old.id]!,
          projectId: newProjectId,
          parentId: old.parentId == null ? null : idMap[old.parentId],
          slotIndex: old.slotIndex,
          title: old.id == project.rootNodeId ? newName : old.title,
          description: old.description,
          isDone: old.isDone,
          colorIndex: old.colorIndex,
          createdAt: now,
          updatedAt: now,
        );
        await txn.insert('nodes', copy.toDbMap());
      }
    });

    return newProject;
  }

  Future<void> deleteProject(String projectId) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete(
        'nodes',
        where: 'project_id = ?',
        whereArgs: [projectId],
      );
      await txn.delete(
        'projects',
        where: 'id = ?',
        whereArgs: [projectId],
      );
    });
  }

  Future<MandalaNode> createChildNode({
    required String projectId,
    required String parentId,
    required int slotIndex,
    required String title,
    String description = '',
  }) async {
    final db = await _db;
    final now = DateTime.now();
    final node = MandalaNode(
      id: _uuid.v4(),
      projectId: projectId,
      parentId: parentId,
      slotIndex: slotIndex,
      title: title.trim(),
      description: description.trim(),
      createdAt: now,
      updatedAt: now,
    );

    await db.transaction((txn) async {
      await txn.insert('nodes', node.toDbMap());
      await txn.update(
        'projects',
        {'updated_at': now.toIso8601String()},
        where: 'id = ?',
        whereArgs: [projectId],
      );
    });

    return node;
  }

  Future<void> updateNode(MandalaNode node) async {
    final db = await _db;
    final now = DateTime.now();
    final updated = node.copyWith(updatedAt: now);

    await db.transaction((txn) async {
      await txn.update(
        'nodes',
        updated.toDbMap(),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
      final projectUpdate = <String, Object?>{
        'updated_at': now.toIso8601String(),
      };
      if (updated.isRoot) {
        projectUpdate['name'] = updated.title;
      }
      await txn.update(
        'projects',
        projectUpdate,
        where: 'id = ?',
        whereArgs: [updated.projectId],
      );
    });
  }

  Future<void> toggleNodeDone(MandalaNode node) async {
    await updateNode(node.copyWith(isDone: !node.isDone));
  }

  /// Swaps two surrounding slots (0..7) beneath [parentId] atomically.
  Future<void> swapSlotPositions({
    required String projectId,
    required String parentId,
    required int slotA,
    required int slotB,
  }) async {
    if (slotA == slotB) return;
    final db = await _db;
    final now = DateTime.now().toIso8601String();

    await db.transaction((txn) async {
      final rowsA = await txn.query(
        'nodes',
        where: 'project_id = ? AND parent_id = ? AND slot_index = ?',
        whereArgs: [projectId, parentId, slotA],
        limit: 1,
      );
      final rowsB = await txn.query(
        'nodes',
        where: 'project_id = ? AND parent_id = ? AND slot_index = ?',
        whereArgs: [projectId, parentId, slotB],
        limit: 1,
      );

      if (rowsA.isNotEmpty) {
        await txn.update(
          'nodes',
          {'slot_index': slotB, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [rowsA.first['id']],
        );
      }
      if (rowsB.isNotEmpty) {
        await txn.update(
          'nodes',
          {'slot_index': slotA, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [rowsB.first['id']],
        );
      }
      await txn.update(
        'projects',
        {'updated_at': now},
        where: 'id = ?',
        whereArgs: [projectId],
      );
    });
  }

  /// Deletes [nodeId] and every nested descendant inside it.
  Future<void> deleteNodeSubtree({
    required String projectId,
    required String nodeId,
  }) async {
    final db = await _db;
    final allNodes = await getProjectNodes(projectId);
    final childrenMap = <String, List<String>>{};
    for (final node in allNodes) {
      final parent = node.parentId;
      if (parent != null) {
        childrenMap.putIfAbsent(parent, () => []).add(node.id);
      }
    }

    final idsToDelete = <String>[];
    void collect(String id) {
      idsToDelete.add(id);
      for (final childId in childrenMap[id] ?? const <String>[]) {
        collect(childId);
      }
    }

    collect(nodeId);
    final now = DateTime.now().toIso8601String();

    await db.transaction((txn) async {
      for (final id in idsToDelete) {
        await txn.delete('nodes', where: 'id = ?', whereArgs: [id]);
      }
      await txn.update(
        'projects',
        {'updated_at': now},
        where: 'id = ?',
        whereArgs: [projectId],
      );
    });
  }

  /// Exports a single project and all its nodes to JSON.
  Future<String> exportProjectJson(String projectId) async {
    final project = await getProject(projectId);
    if (project == null) throw StateError('Project not found: $projectId');
    final nodes = await getProjectNodes(projectId);

    final payload = {
      'app': 'RISI CHART',
      'schemaVersion': backupSchemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'projects': [
        {
          'project': project.toJson(),
          'nodes': nodes.map((n) => n.toJson()).toList(),
        },
      ],
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Exports every project and node into one offline backup JSON file.
  Future<String> exportAllProjectsJson() async {
    final db = await _db;
    final projectRows = await db.query('projects', orderBy: 'created_at ASC');
    final nodeRows = await db.query('nodes');

    final nodesByProject = <String, List<Map<String, dynamic>>>{};
    for (final row in nodeRows) {
      final node = MandalaNode.fromDbMap(row);
      nodesByProject.putIfAbsent(node.projectId, () => []).add(node.toJson());
    }

    final payload = {
      'app': 'RISI CHART',
      'schemaVersion': backupSchemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'projects': projectRows.map((row) {
        final project = MandalaProject.fromDbMap(row);
        return {
          'project': project.toJson(),
          'nodes': nodesByProject[project.id] ?? const [],
        };
      }).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Imports projects from a JSON backup string, always generating fresh IDs
  /// so existing data is never overwritten. Returns the count imported.
  Future<int> importProjectsFromJson(String jsonString) async {
    final decoded = jsonDecode(jsonString);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid backup file format.');
    }

    final rawProjects = decoded['projects'];
    if (rawProjects is! List) {
      throw const FormatException('Backup file is missing projects list.');
    }

    final db = await _db;
    var importedCount = 0;

    await db.transaction((txn) async {
      for (final item in rawProjects) {
        if (item is! Map<String, dynamic>) continue;
        final projectJson = item['project'];
        final nodesJson = item['nodes'];
        if (projectJson is! Map<String, dynamic> || nodesJson is! List) {
          throw const FormatException('Malformed project entry in backup.');
        }

        final oldProject = MandalaProject.fromJson(projectJson);
        final oldNodes = nodesJson
            .map((e) => MandalaNode.fromJson(e as Map<String, dynamic>))
            .toList();

        if (oldNodes.isEmpty) continue;

        final newProjectId = _uuid.v4();
        final idMap = <String, String>{};
        for (final node in oldNodes) {
          idMap[node.id] = _uuid.v4();
        }
        final newRootId = idMap[oldProject.rootNodeId];
        if (newRootId == null) {
          throw const FormatException('Backup project is missing its root node.');
        }

        final newProject = oldProject.copyWith(
          id: newProjectId,
          rootNodeId: newRootId,
          updatedAt: DateTime.now(),
        );
        await txn.insert('projects', newProject.toDbMap());

        for (final oldNode in oldNodes) {
          final newNode = oldNode.copyWith(
            id: idMap[oldNode.id]!,
            projectId: newProjectId,
            parentId: () =>
                oldNode.parentId == null ? null : idMap[oldNode.parentId],
          );
          await txn.insert('nodes', newNode.toDbMap());
        }
        importedCount++;
      }
    });

    return importedCount;
  }

  /// Pure recursive helper calculating leaf completion and tree depth for any node.
  static NodeProgress computeNodeProgress(
    String nodeId,
    List<MandalaNode> allNodes,
  ) {
    final nodeMap = <String, MandalaNode>{};
    final childrenMap = <String, List<MandalaNode>>{};
    for (final node in allNodes) {
      nodeMap[node.id] = node;
      final parent = node.parentId;
      if (parent != null) {
        childrenMap.putIfAbsent(parent, () => []).add(node);
      }
    }

    final root = nodeMap[nodeId];
    if (root == null) return NodeProgress.empty;

    final directChildren = childrenMap[nodeId] ?? const [];
    if (directChildren.isEmpty) {
      return NodeProgress(
        completed: root.isDone ? 1 : 0,
        total: root.isRoot ? 0 : 1,
        directChildCount: 0,
        descendantCount: 0,
        maxDepth: 0,
      );
    }

    var completed = 0;
    var total = 0;
    var descendants = 0;
    var maxDepth = 0;

    void walk(MandalaNode current, int depth) {
      if (depth > maxDepth) maxDepth = depth;
      final children = childrenMap[current.id] ?? const [];
      if (children.isEmpty) {
        total++;
        if (current.isDone) completed++;
      } else {
        for (final child in children) {
          descendants++;
          walk(child, depth + 1);
        }
      }
    }

    for (final child in directChildren) {
      descendants++;
      walk(child, 1);
    }

    return NodeProgress(
      completed: completed,
      total: total,
      directChildCount: directChildren.length,
      descendantCount: descendants,
      maxDepth: maxDepth,
    );
  }

  /// Pure helper returning the ancestor path from root down to [nodeId].
  static List<MandalaNode> buildPathToNode(
    String nodeId,
    List<MandalaNode> allNodes,
  ) {
    final map = {for (final n in allNodes) n.id: n};
    final path = <MandalaNode>[];
    var current = map[nodeId];
    final visited = <String>{};
    while (current != null && visited.add(current.id)) {
      path.add(current);
      final parentId = current.parentId;
      current = parentId == null ? null : map[parentId];
    }
    return path.reversed.toList();
  }

  /// Pure helper searching titles and hidden descriptions across every depth.
  /// Ranks title matches before description-only matches.
  static List<({MandalaNode node, List<MandalaNode> path, bool matchedInDescription})>
  searchNodes(String query, List<MandalaNode> allNodes) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return const [];

    final results =
        <
          ({
            MandalaNode node,
            List<MandalaNode> path,
            bool matchedInDescription,
            bool matchedInTitle,
          })
        >[];

    for (final node in allNodes) {
      final inTitle = node.title.toLowerCase().contains(needle);
      final inDesc = node.description.toLowerCase().contains(needle);
      if (inTitle || inDesc) {
        results.add((
          node: node,
          path: buildPathToNode(node.id, allNodes),
          matchedInDescription: inDesc,
          matchedInTitle: inTitle,
        ));
      }
    }

    results.sort((a, b) {
      if (a.matchedInTitle != b.matchedInTitle) {
        return a.matchedInTitle ? -1 : 1;
      }
      final depthCompare = a.path.length.compareTo(b.path.length);
      if (depthCompare != 0) return depthCompare;
      return a.node.title.toLowerCase().compareTo(b.node.title.toLowerCase());
    });

    return results
        .map(
          (r) => (
            node: r.node,
            path: r.path,
            matchedInDescription: r.matchedInDescription,
          ),
        )
        .toList();
  }
}
