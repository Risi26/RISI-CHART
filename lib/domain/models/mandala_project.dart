import 'package:flutter/foundation.dart';

import 'mandala_node.dart';

/// Represents a top-level Mandala Chart project shown on the Home screen.
@immutable
class MandalaProject {
  const MandalaProject({
    required this.id,
    required this.rootNodeId,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String rootNodeId;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;

  MandalaProject copyWith({
    String? id,
    String? rootNodeId,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MandalaProject(
      id: id ?? this.id,
      rootNodeId: rootNodeId ?? this.rootNodeId,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toDbMap() {
    return {
      'id': id,
      'root_node_id': rootNodeId,
      'name': name,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory MandalaProject.fromDbMap(Map<String, Object?> map) {
    return MandalaProject(
      id: map['id']! as String,
      rootNodeId: map['root_node_id']! as String,
      name: map['name']! as String,
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rootNodeId': rootNodeId,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory MandalaProject.fromJson(Map<String, dynamic> json) {
    return MandalaProject(
      id: json['id'] as String,
      rootNodeId: json['rootNodeId'] as String,
      name: json['name'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}

/// A project paired with its aggregated progress for the Home screen.
@immutable
class ProjectSummary {
  const ProjectSummary({
    required this.project,
    required this.progress,
  });

  final MandalaProject project;
  final NodeProgress progress;
}
