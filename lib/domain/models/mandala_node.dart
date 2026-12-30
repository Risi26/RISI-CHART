import 'package:flutter/foundation.dart';

/// Represents a single node in an unlimited-depth 3x3 Mandala tree.
///
/// The root node has [parentId] == null and [slotIndex] == -1.
/// Child nodes occupy one of the 8 surrounding slots (0..7):
/// ```
/// [0] [1] [2]
/// [3] [C] [4]
/// [5] [6] [7]
/// ```
@immutable
class MandalaNode {
  const MandalaNode({
    required this.id,
    required this.projectId,
    required this.parentId,
    required this.slotIndex,
    required this.title,
    this.description = '',
    this.isDone = false,
    this.colorIndex,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String projectId;
  final String? parentId;
  final int slotIndex;
  final String title;
  final String description;
  final bool isDone;
  final int? colorIndex;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isRoot => parentId == null;
  bool get hasDescription => description.trim().isNotEmpty;

  MandalaNode copyWith({
    String? id,
    String? projectId,
    String? Function()? parentId,
    int? slotIndex,
    String? title,
    String? description,
    bool? isDone,
    int? Function()? colorIndex,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MandalaNode(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      parentId: parentId != null ? parentId() : this.parentId,
      slotIndex: slotIndex ?? this.slotIndex,
      title: title ?? this.title,
      description: description ?? this.description,
      isDone: isDone ?? this.isDone,
      colorIndex: colorIndex != null ? colorIndex() : this.colorIndex,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toDbMap() {
    return {
      'id': id,
      'project_id': projectId,
      'parent_id': parentId,
      'slot_index': slotIndex,
      'title': title,
      'description': description,
      'is_done': isDone ? 1 : 0,
      'color_index': colorIndex,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory MandalaNode.fromDbMap(Map<String, Object?> map) {
    return MandalaNode(
      id: map['id']! as String,
      projectId: map['project_id']! as String,
      parentId: map['parent_id'] as String?,
      slotIndex: map['slot_index']! as int,
      title: map['title']! as String,
      description: (map['description'] as String?) ?? '',
      isDone: ((map['is_done'] as int?) ?? 0) == 1,
      colorIndex: map['color_index'] as int?,
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectId': projectId,
      'parentId': parentId,
      'slotIndex': slotIndex,
      'title': title,
      'description': description,
      'isDone': isDone,
      'colorIndex': colorIndex,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory MandalaNode.fromJson(Map<String, dynamic> json) {
    return MandalaNode(
      id: json['id'] as String,
      projectId: json['projectId'] as String,
      parentId: json['parentId'] as String?,
      slotIndex: json['slotIndex'] as int,
      title: json['title'] as String,
      description: (json['description'] as String?) ?? '',
      isDone: (json['isDone'] as bool?) ?? false,
      colorIndex: json['colorIndex'] as int?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}

/// Recursive completion summary for a node and its descendants.
@immutable
class NodeProgress {
  const NodeProgress({
    required this.completed,
    required this.total,
    required this.directChildCount,
    required this.descendantCount,
    required this.maxDepth,
  });

  static const empty = NodeProgress(
    completed: 0,
    total: 0,
    directChildCount: 0,
    descendantCount: 0,
    maxDepth: 0,
  );

  final int completed;
  final int total;
  final int directChildCount;
  final int descendantCount;
  final int maxDepth;

  bool get hasChildren => directChildCount > 0;
  double get ratio => total == 0 ? 0.0 : (completed / total).clamp(0.0, 1.0);
  int get percent => (ratio * 100).round();
  bool get isComplete => total > 0 && completed >= total;
}
