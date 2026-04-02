import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mission_preset.dart';

class DashboardProvider extends ChangeNotifier {
  final List<String> _activeWidgets = [];
  int _tabIndex = 0; // 0 = Explore, 1 = Chat
  String? _activeMissionId;
  List<MissionPreset> _customPresets = [];
  bool _isInit = false;

  List<String> get activeWidgets => List.unmodifiable(_activeWidgets);
  int get tabIndex => _tabIndex;
  String? get activeMissionId => _activeMissionId;
  
  List<MissionPreset> get allPresets => [
    ...MissionPreset.availablePresets,
    ..._customPresets,
  ];

  DashboardProvider() {
    _init();
  }

  Future<void> _init() async {
    if (_isInit) return;
    await loadCustomPresets();
    _isInit = true;
  }

  Future<void> loadCustomPresets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? encoded = prefs.getString('custom_missions');
      if (encoded != null) {
        final List<dynamic> decoded = jsonDecode(encoded);
        _customPresets = decoded.map((m) => MissionPreset.fromMap(m)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('[DASHBOARD_PROV] Load error: $e');
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_customPresets.map((p) => p.toMap()).toList());
      await prefs.setString('custom_missions', encoded);
    } catch (e) {
      debugPrint('[DASHBOARD_PROV] Save error: $e');
    }
  }

  void setTabIndex(int index) {
    _tabIndex = index;
    notifyListeners();
  }

  void addWidget(String id) {
    if (!_activeWidgets.contains(id)) {
      _activeWidgets.add(id);
      notifyListeners();
    }
  }

  void removeWidget(String id) {
    if (_activeWidgets.contains(id)) {
      _activeWidgets.remove(id);
      notifyListeners();
    }
  }

  void clearDashboard() {
    _activeWidgets.clear();
    _activeMissionId = null;
    notifyListeners();
  }

  void activateMissionState(String presetId, List<String> moduleIds) {
    _activeWidgets.clear();
    _activeWidgets.addAll(moduleIds);
    _activeMissionId = presetId;
    notifyListeners();
  }

  void exitMissionState() {
    _activeWidgets.clear();
    _activeMissionId = null;
    notifyListeners();
  }

  Future<void> addCustomMission(String name, List<String> moduleIds) async {
    final id = 'custom_${DateTime.now().millisecondsSinceEpoch}';
    final newPreset = MissionPreset(
      id: id,
      name: name,
      icon: Icons.assignment_turned_in, // Default icon for custom
      color: Colors.blueAccent,
      moduleIds: moduleIds,
      isCustom: true,
    );
    _customPresets.add(newPreset);
    await _saveToPrefs();
    notifyListeners();
  }

  Future<void> updateCustomMission(MissionPreset updated) async {
    final index = _customPresets.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      _customPresets[index] = updated;
      await _saveToPrefs();
      notifyListeners();
    }
  }

  Future<void> deleteCustomMission(String id) async {
    _customPresets.removeWhere((p) => p.id == id);
    if (_activeMissionId == id) {
      exitMissionState();
    }
    await _saveToPrefs();
    notifyListeners();
  }
}
