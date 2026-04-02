import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/services/dashboard_provider.dart';
import '../../../core/models/mission_preset.dart';

class CreateMissionSheet extends StatefulWidget {
  final MissionPreset? editPreset;

  const CreateMissionSheet({super.key, this.editPreset});

  @override
  State<CreateMissionSheet> createState() => _CreateMissionSheetState();
}

class _CreateMissionSheetState extends State<CreateMissionSheet> {
  final _nameController = TextEditingController();
  final List<String> _selectedModules = [];
  final List<Map<String, dynamic>> _availableModules = [
    {'id': 'vibration', 'name': 'Vibration // Seismic', 'icon': Icons.vibration},
    {'id': 'horizon', 'name': 'Gyro // Orientation', 'icon': Icons.screen_rotation},
    {'id': 'magneto', 'name': 'Magnetometry Scan', 'icon': Icons.radar},
    {'id': 'acoustic', 'name': 'Sonic Analyzer', 'icon': Icons.graphic_eq},
    {'id': 'lux', 'name': 'Photometry Scan', 'icon': Icons.lightbulb_outline},
    {'id': 'geo', 'name': 'Geo-Coord Scan', 'icon': Icons.public},
    {'id': 'baro', 'name': 'Barometer // Pressure', 'icon': Icons.speed},
    {'id': 'battery', 'name': 'Power Monitor', 'icon': Icons.battery_std},
    {'id': 'wifi', 'name': 'Signal Analyzer', 'icon': Icons.wifi},
    {'id': 'inclinometer', 'name': 'Precision Level', 'icon': Icons.architecture},
    {'id': 'compass', 'name': 'Tactical Compass', 'icon': Icons.explore},
    {'id': 'protractor', 'name': 'Protractor // Angle', 'icon': Icons.architecture},
    {'id': 'proximity', 'name': 'Object Radar', 'icon': Icons.radar},
    {'id': 'storage', 'name': 'Data Audit', 'icon': Icons.storage},
    {'id': 'pedometer', 'name': 'Stealth Tracker', 'icon': Icons.directions_walk},
    {'id': 'network', 'name': 'IP Commander', 'icon': Icons.settings_ethernet},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.editPreset != null) {
      _nameController.text = widget.editPreset!.name;
      _selectedModules.addAll(widget.editPreset!.moduleIds);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.editPreset != null;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF121212),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        border: Border(top: BorderSide(color: Color(0xFF00FFCC), width: 2)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isEditing ? 'EDIT // MISSION' : 'CREATE // MISSION',
                  style: GoogleFonts.shareTechMono(
                    color: const Color(0xFF00FFCC),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white54),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              style: GoogleFonts.shareTechMono(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'MISSION NAME',
                labelStyle: GoogleFonts.shareTechMono(color: Colors.white54),
                enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF00FFCC))),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'SELECT TELEMETRY STACK',
              style: GoogleFonts.shareTechMono(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _availableModules.length,
                itemBuilder: (context, index) {
                  final module = _availableModules[index];
                  final isSelected = _selectedModules.contains(module['id']);

                  return CheckboxListTile(
                    title: Text(
                      module['name'],
                      style: GoogleFonts.shareTechMono(
                        color: isSelected ? const Color(0xFF00FFCC) : Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    secondary: Icon(module['icon'] as IconData, color: isSelected ? const Color(0xFF00FFCC) : Colors.white54),
                    value: isSelected,
                    activeColor: const Color(0xFF00FFCC),
                    checkColor: Colors.black,
                    tileColor: isSelected ? Colors.white.withOpacity(0.05) : Colors.transparent,
                    onChanged: (val) {
                      setState(() {
                        if (val == true) {
                          _selectedModules.add(module['id'] as String);
                        } else {
                          _selectedModules.remove(module['id'] as String);
                        }
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                if (_nameController.text.trim().isEmpty || _selectedModules.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('NAME AND AT LEAST ONE MODULE REQUIRED')),
                  );
                  return;
                }

                final provider = context.read<DashboardProvider>();
                if (isEditing) {
                  final updated = MissionPreset(
                    id: widget.editPreset!.id,
                    name: _nameController.text.trim(),
                    icon: widget.editPreset!.icon,
                    color: widget.editPreset!.color,
                    moduleIds: _selectedModules,
                    isCustom: true,
                  );
                  provider.updateCustomMission(updated);
                } else {
                  provider.addCustomMission(_nameController.text.trim(), _selectedModules);
                }

                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00FFCC),
                foregroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                isEditing ? 'COMMIT CHANGES' : 'INITIALIZE MISSION',
                style: GoogleFonts.shareTechMono(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
