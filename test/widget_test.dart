import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:risi_chart/data/repositories/mandala_repository.dart';
import 'package:risi_chart/data/services/update_service.dart';
import 'package:risi_chart/domain/models/mandala_node.dart';
import 'package:risi_chart/domain/models/mandala_project.dart';
import 'package:risi_chart/ui/core/theme/app_theme.dart';
import 'package:risi_chart/ui/core/widgets/delete_project_dialog.dart';
import 'package:risi_chart/ui/core/widgets/sakura_ambient_overlay.dart';

MandalaNode _node({
  required String id,
  String? parentId,
  int slotIndex = 0,
  String title = 'Node',
  String description = '',
  bool isDone = false,
}) {
  final now = DateTime(2026, 12, 30);
  return MandalaNode(
    id: id,
    projectId: 'p1',
    parentId: parentId,
    slotIndex: slotIndex,
    title: title,
    description: description,
    isDone: isDone,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('Mandala tree helpers', () {
    test('computeNodeProgress handles empty root', () {
      final root = _node(id: 'root', slotIndex: -1, title: 'Main');
      final progress = MandalaRepository.computeNodeProgress('root', [root]);

      expect(progress.total, 0);
      expect(progress.completed, 0);
      expect(progress.descendantCount, 0);
      expect(progress.maxDepth, 0);
    });

    test('computeNodeProgress aggregates recursive unlimited depth leaves', () {
      final nodes = [
        _node(id: 'root', slotIndex: -1, title: 'Main Goal'),
        _node(id: 'sub1', parentId: 'root', slotIndex: 0, title: 'Health'),
        _node(id: 'sub2', parentId: 'root', slotIndex: 1, title: 'Read', isDone: true),
        // Depth 2 under sub1
        _node(id: 'leaf1', parentId: 'sub1', slotIndex: 0, title: 'Run', isDone: true),
        _node(id: 'sub1_b', parentId: 'sub1', slotIndex: 1, title: 'Diet'),
        // Depth 3 under sub1_b
        _node(id: 'd3_1', parentId: 'sub1_b', slotIndex: 0, title: 'Water', isDone: true),
        _node(id: 'd3_2', parentId: 'sub1_b', slotIndex: 1, title: 'Veggies', isDone: false),
      ];

      // Leaves: sub2 (done), leaf1 (done), d3_1 (done), d3_2 (not done) => 3/4
      final rootProgress = MandalaRepository.computeNodeProgress('root', nodes);
      expect(rootProgress.total, 4);
      expect(rootProgress.completed, 3);
      expect(rootProgress.percent, 75);
      expect(rootProgress.descendantCount, 6);
      expect(rootProgress.maxDepth, 3);

      final sub1Progress = MandalaRepository.computeNodeProgress('sub1', nodes);
      expect(sub1Progress.total, 3);
      expect(sub1Progress.completed, 2);
      expect(sub1Progress.maxDepth, 2);
    });

    test('buildPathToNode returns root-to-current breadcrumb order', () {
      final nodes = [
        _node(id: 'root', slotIndex: -1, title: 'Main Goal'),
        _node(id: 's1', parentId: 'root', slotIndex: 0, title: 'Fitness'),
        _node(id: 's2', parentId: 's1', slotIndex: 2, title: 'Cardio'),
      ];

      final path = MandalaRepository.buildPathToNode('s2', nodes);
      expect(path.map((n) => n.title).toList(), ['Main Goal', 'Fitness', 'Cardio']);
    });

    test('MandalaNode and MandalaProject JSON round-trip preserves fields', () {
      final now = DateTime.utc(2026, 12, 30, 12, 30);
      final project = MandalaProject(
        id: 'proj-1',
        rootNodeId: 'root-1',
        name: 'My Chart',
        createdAt: now,
        updatedAt: now,
      );
      final decodedProject = MandalaProject.fromJson(project.toJson());
      expect(decodedProject.id, project.id);
      expect(decodedProject.rootNodeId, project.rootNodeId);
      expect(decodedProject.name, project.name);

      final node = MandalaNode(
        id: 'node-1',
        projectId: 'proj-1',
        parentId: 'root-1',
        slotIndex: 5,
        title: 'Sleep 8 hrs',
        description: 'No screens after 10pm',
        isDone: true,
        colorIndex: 2,
        createdAt: now,
        updatedAt: now,
      );
      final decodedNode = MandalaNode.fromJson(node.toJson());
      expect(decodedNode.id, node.id);
      expect(decodedNode.parentId, node.parentId);
      expect(decodedNode.slotIndex, node.slotIndex);
      expect(decodedNode.title, node.title);
      expect(decodedNode.description, node.description);
      expect(decodedNode.isDone, true);
      expect(decodedNode.colorIndex, 2);
    });

    test('searchNodes finds titles and notes across depths and ranks titles first', () {
      final nodes = [
        _node(id: 'root', slotIndex: -1, title: 'Life Plan'),
        _node(
          id: 'h',
          parentId: 'root',
          slotIndex: 0,
          title: 'Health',
          description: 'Focus on daily run',
        ),
        _node(
          id: 'c',
          parentId: 'h',
          slotIndex: 0,
          title: 'Morning Run',
        ),
      ];

      final hits = MandalaRepository.searchNodes('run', nodes);
      expect(hits.length, 2);
      // Title match ("Morning Run") comes before description-only match ("Health")
      expect(hits[0].node.id, 'c');
      expect(hits[0].path.map((n) => n.title).toList(), [
        'Life Plan',
        'Health',
        'Morning Run',
      ]);
      expect(hits[1].node.id, 'h');
      expect(hits[1].matchedInDescription, isTrue);
    });

    test('theme presets registry contains all 5 calm presets', () {
      expect(RisiThemes.presets.length, 5);
      expect(RisiThemes.byId('warm_paper').id, 'warm_paper');
      expect(RisiThemes.byId('soft_sage').id, 'soft_sage');
      expect(RisiThemes.byId('midnight_oled').id, 'midnight_oled');
      expect(RisiThemes.byId('sakura').id, 'sakura');
      expect(RisiThemes.byId('unknown_id').id, 'calm_minimal');
    });

    test('UpdateService compares semantic versions accurately', () {
      expect(UpdateService.normalizeVersion('v1.2.0+3'), '1.2.0');
      expect(UpdateService.compareVersions('1.1.0', 'v1.2.0'), greaterThan(0));
      expect(UpdateService.compareVersions('1.2.0', 'v1.10.0'), greaterThan(0));
      expect(UpdateService.compareVersions('1.2.0', 'v1.2.0'), 0);
      expect(UpdateService.compareVersions('2.0.0', 'v1.9.9'), lessThan(0));
    });
  });

  testWidgets('3-step delete confirmation enforces all 3 gates', (tester) async {
    final now = DateTime(2026, 12, 30);
    final summary = ProjectSummary(
      project: MandalaProject(
        id: 'p1',
        rootNodeId: 'r1',
        name: 'Focus 2027',
        createdAt: now,
        updatedAt: now,
      ),
      progress: const NodeProgress(
        completed: 4,
        total: 8,
        directChildCount: 8,
        descendantCount: 16,
        maxDepth: 2,
      ),
    );

    bool? deletedResult;
    await tester.pumpWidget(
      MaterialApp(
        theme: RisiThemes.calmMinimal.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                deletedResult = await showThreeStepDeleteProjectDialog(
                  context,
                  summary: summary,
                );
              },
              child: const Text('Open Delete'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Delete'));
    await tester.pumpAndSettle();

    // Step 1
    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(find.text('16'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 2: wrong name keeps Next disabled
    expect(find.text('Step 2 of 3'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Wrong Name');
    await tester.pump();
    final nextDisabled = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Next'),
    );
    expect(nextDisabled.onPressed, isNull);

    // Exact name unlocks Next
    await tester.enterText(find.byType(TextField), 'Focus 2027');
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 3: requires checkbox
    expect(find.text('Step 3 of 3'), findsOneWidget);
    final deleteDisabled = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Delete Forever'),
    );
    expect(deleteDisabled.onPressed, isNull);

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await tester.tap(find.text('Delete Forever'));
    await tester.pumpAndSettle();

    expect(deletedResult, isTrue);
  });

  testWidgets('SakuraAmbientOverlay does not block taps when enabled', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: RisiThemes.sakura.light,
        home: SakuraAmbientOverlay(
          enabled: true,
          child: Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => tapped = true,
                child: const Text('Tap Me'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Tap Me'));
    expect(tapped, isTrue);
  });
}
