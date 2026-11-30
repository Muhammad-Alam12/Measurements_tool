import 'package:flutter/material.dart';

enum ToolCategory { geometry, level, sensors, location, utility }

extension ToolCategoryX on ToolCategory {
  String get label => switch (this) {
    ToolCategory.geometry => 'Length & Angle',
    ToolCategory.level => 'Level & Tilt',
    ToolCategory.sensors => 'Sensors',
    ToolCategory.location => 'Location',
    ToolCategory.utility => 'Utility',
  };
}

class ToolItem {
  const ToolItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
    required this.category,
    this.keywords = const [],
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;
  final ToolCategory category;
  final List<String> keywords;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) ||
        subtitle.toLowerCase().contains(q) ||
        keywords.any((k) => k.contains(q));
  }
}
