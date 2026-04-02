import 'package:flutter/material.dart';

class MissionPreset {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final List<String> moduleIds;
  final bool isCustom;

  const MissionPreset({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.moduleIds,
    this.isCustom = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon.codePoint,
      'color': color.value,
      'moduleIds': moduleIds,
      'isCustom': isCustom,
    };
  }

  factory MissionPreset.fromMap(Map<String, dynamic> map) {
    return MissionPreset(
      id: map['id'] as String,
      name: map['name'] as String,
      icon: IconData(map['icon'] as int, fontFamily: 'MaterialIcons'),
      color: Color(map['color'] as int),
      moduleIds: List<String>.from(map['moduleIds'] as List),
      isCustom: map['isCustom'] as bool? ?? false,
    );
  }

  static const List<MissionPreset> availablePresets = [
    MissionPreset(
      id: 'driving',
      name: 'Driving Mode',
      icon: Icons.directions_car,
      color: Colors.orange,
      moduleIds: ['geo', 'vibration', 'acoustic', 'compass'],
    ),
    MissionPreset(
      id: 'health',
      name: 'Device Health',
      icon: Icons.health_and_safety,
      color: Colors.cyan,
      moduleIds: ['vibration', 'lux', 'magneto'], 
    ),
    MissionPreset(
      id: 'audit',
      name: 'Site Audit',
      icon: Icons.location_city,
      color: Colors.lime,
      moduleIds: ['magneto', 'acoustic', 'vibration', 'protractor'],
    ),
  ];
}
