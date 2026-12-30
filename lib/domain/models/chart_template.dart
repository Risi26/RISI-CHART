import 'package:flutter/foundation.dart';

/// Recursive node blueprint used to populate starter templates.
@immutable
class TemplateNodeSpec {
  const TemplateNodeSpec({
    required this.title,
    this.description = '',
    this.children = const [],
  });

  final String title;
  final String description;
  final List<TemplateNodeSpec> children;
}

/// Built-in starter template presented when creating a new project.
@immutable
class ChartTemplate {
  const ChartTemplate({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.defaultGoalTitle,
    required this.rootDescription,
    required this.pillars,
    this.isBlank = false,
  });

  final String id;
  final String name;
  final String subtitle;
  final String defaultGoalTitle;
  final String rootDescription;
  final List<TemplateNodeSpec> pillars;
  final bool isBlank;
}
