import 'package:flutter/material.dart';

class TacticalPreset {
  final String id;
  final String label;
  final Color accentColor;
  final String description;
  final List<String> modules;
  final List<String> keywords;

  const TacticalPreset({
    required this.id,
    required this.label,
    required this.accentColor,
    required this.description,
    required this.modules,
    required this.keywords,
  });
}
