import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/services/dashboard_provider.dart';
import '../../core/services/sensor_service.dart';
import '../../core/services/mission_provider.dart';
import '../../shared/widgets/vibration_card.dart';
import '../../shared/widgets/metal_detector_card.dart';
import '../../shared/widgets/artificial_horizon_card.dart';
import '../../shared/widgets/acoustic_card.dart';
import '../../shared/widgets/lux_card.dart';
import '../../shared/widgets/geo_card.dart';
import '../../shared/widgets/baro_card.dart';
import '../../shared/widgets/battery_card.dart';
import '../../shared/widgets/wifi_card.dart';
import '../../shared/widgets/leveler_card.dart';
import '../../shared/widgets/compass_card.dart';
import '../../shared/widgets/protractor_card.dart';
import '../../shared/widgets/proximity_card.dart';
import '../../shared/widgets/storage_card.dart';
import '../../shared/widgets/pedometer_card.dart';
import '../../shared/widgets/network_card.dart';
import '../../core/models/mission_preset.dart';
import 'widgets/create_mission_sheet.dart';
import 'mission_history_screen.dart';
import '../gallery/mission_gallery_screen.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: Text(
          'SENSORIUM',
          style: GoogleFonts.shareTechMono(
            color: const Color(0xFF00FFCC),
            letterSpacing: 1,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Consumer2<DashboardProvider, MissionProvider>(
            builder: (context, dashboard, mission, child) {
              if (dashboard.activeMissionId == null) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.exit_to_app, color: Colors.redAccent, size: 20),
                onPressed: () {
                  dashboard.exitMissionState();
                  if (mission.isRecording) {
                    mission.stopMission(context);
                  }
                },
              );
            },
          ),
          Consumer<MissionProvider>(
            builder: (context, mission, child) {
              if (!mission.isRecording) return const SizedBox.shrink();
              return const Padding(
                padding: EdgeInsets.only(right: 8.0),
                child: _RecordingIndicator(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.folder_special, color: Color(0xFF00FFCC)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MissionGalleryScreen()),
              );
            },
            tooltip: 'MISSION GALLERY',
          ),
          IconButton(
            icon: const Icon(Icons.settings_input_component, color: Color(0xFF00FFCC)),
            onPressed: () {
              context.read<SensorService>().calibrate();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('SENSORS CALIBRATED TO ZERO BASELINE'),
                  backgroundColor: Color(0xFF00FFCC),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<DashboardProvider>(
        builder: (context, dashboard, child) {
          final activeWidgets = dashboard.activeWidgets;

          return Column(
            children: [
              _buildGhostModeHeader(context),
              _buildMissionSelector(context, dashboard),
              Expanded(
                child: activeWidgets.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                color: const Color(0xFFFFCC00).withOpacity(0.5),
                                size: 64,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'NO ACTIVE MODULES',
                                style: GoogleFonts.shareTechMono(
                                  color: Colors.white54,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                              ),
                              const SizedBox(height: 32),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.apps_rounded, size: 28),
                                label: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                                  child: Text(
                                    'OPEN LIBRARY',
                                    style: GoogleFonts.shareTechMono(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF00FFCC).withOpacity(0.2),
                                  foregroundColor: const Color(0xFF00FFCC),
                                  side: const BorderSide(color: Color(0xFF00FFCC), width: 2),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  minimumSize: const Size(double.infinity, 0), // Full width
                                ),
                                onPressed: () {
                                  context.read<DashboardProvider>().setTabIndex(2);
                                },
                              ),
                            ],
                          ),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: ListView.builder(
                          itemCount: activeWidgets.length,
                          itemBuilder: (context, index) {
                            final widgetId = activeWidgets[index];

                            Widget cardToRender;
                            if (widgetId == 'vibration') {
                              cardToRender = const VibrationCard();
                            } else if (widgetId == 'magneto') {
                              cardToRender = const MetalDetectorCard();
                            } else if (widgetId == 'horizon') {
                              cardToRender = const ArtificialHorizonCard();
                            } else if (widgetId == 'acoustic') {
                              cardToRender = const AcousticCard();
                            } else if (widgetId == 'lux') {
                              cardToRender = const LuxCard();
                            } else if (widgetId == 'geo') {
                              cardToRender = const GeoCard();
                            } else if (widgetId == 'baro') {
                              cardToRender = const BaroCard();
                            } else if (widgetId == 'battery') {
                              cardToRender = const BatteryCard();
                            } else if (widgetId == 'wifi') {
                              cardToRender = const WiFiCard();
                            } else if (widgetId == 'inclinometer') {
                              cardToRender = const LevelerCard();
                            } else if (widgetId == 'compass') {
                              cardToRender = const CompassCard();
                            } else if (widgetId == 'protractor') {
                              cardToRender = const ProtractorCard();
                            } else if (widgetId == 'proximity') {
                              cardToRender = const ProximityCard();
                            } else if (widgetId == 'storage') {
                              cardToRender = const StorageCard();
                            } else if (widgetId == 'pedometer') {
                              cardToRender = const PedometerCard();
                            } else if (widgetId == 'network') {
                              cardToRender = const NetworkCard();
                            } else {
                              cardToRender = Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white10),
                                ),
                                child: Center(
                                  child: Text(
                                    'MODULE [${widgetId.toUpperCase()}] OFFLINE',
                                    style: GoogleFonts.shareTechMono(color: Colors.white24),
                                  ),
                                ),
                              );
                            }

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: SizedBox(
                                height: 240,
                                child: cardToRender,
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: Consumer<MissionProvider>(
        builder: (context, mission, child) {
          final isRecording = mission.isRecording;
          return FloatingActionButton.extended(
            onPressed: () {
              if (isRecording) {
                mission.stopMission(context);
              } else {
                mission.startMission();
              }
            },
            backgroundColor: isRecording ? const Color(0xFFFF3333) : const Color(0xFF00FFCC),
            icon: Icon(
              isRecording ? Icons.stop : Icons.play_arrow,
              color: isRecording ? Colors.white : Colors.black,
            ),
            label: Text(
              isRecording ? 'STOP & SAVE LOG' : 'RECORD MISSION',
              style: GoogleFonts.shareTechMono(
                color: isRecording ? Colors.white : Colors.black, 
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMissionSelector(BuildContext context, DashboardProvider dashboard) {
    final presets = dashboard.allPresets;

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: presets.length + 1, // +1 for "ADD" card
        itemBuilder: (context, index) {
          if (index == presets.length) {
            return _buildAddMissionCard(context);
          }

          final preset = presets[index];
          final isSelected = dashboard.activeMissionId == preset.id;

          return GestureDetector(
            onLongPress: () {
              HapticFeedback.mediumImpact();
              _showMissionOptions(context, dashboard, preset);
            },
            onTap: () {
              dashboard.activateMissionState(preset.id, preset.moduleIds);
              context.read<MissionProvider>().startMission();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 140,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? preset.color.withOpacity(0.2) : const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? preset.color : Colors.white10,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected ? [
                  BoxShadow(color: preset.color.withOpacity(0.3), blurRadius: 8, spreadRadius: 1)
                ] : [],
              ),
              child: Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          preset.icon,
                          color: isSelected ? preset.color : Colors.white54,
                          size: 28,
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          child: Text(
                            preset.name.toUpperCase(),
                            style: GoogleFonts.shareTechMono(
                              color: isSelected ? preset.color : Colors.white54,
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (preset.isCustom)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Icon(Icons.edit_note, size: 14, color: isSelected ? preset.color : Colors.white24),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAddMissionCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            child: const CreateMissionSheet(),
          ),
        );
      },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF121212),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10, style: BorderStyle.solid),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_circle_outline, color: Color(0xFF00FFCC), size: 32),
            const SizedBox(height: 8),
            Text(
              'NEW MISSION',
              style: GoogleFonts.shareTechMono(color: const Color(0xFF00FFCC), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  void _showMissionOptions(BuildContext context, DashboardProvider dashboard, MissionPreset preset) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF121212),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12), 
          side: BorderSide(color: preset.isCustom ? const Color(0xFF00FFCC) : Colors.white24)
        ),
        title: Text(
          preset.isCustom ? 'MANAGE // CUSTOM OPS' : 'SYSTEM // MISSION',
          style: GoogleFonts.shareTechMono(color: preset.isCustom ? const Color(0xFF00FFCC) : Colors.white)
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              preset.name.toUpperCase(),
              style: GoogleFonts.shareTechMono(color: preset.color, fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              preset.isCustom 
                ? 'Modify telemetry stack or terminate mission code.'
                : 'System missions are read-only. Clone to custom to modify.',
              style: GoogleFonts.shareTechMono(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
        actions: [
          if (preset.isCustom) ...[
            TextButton(
              child: Text('EDIT', style: GoogleFonts.shareTechMono(color: const Color(0xFF00FFCC))),
              onPressed: () {
                Navigator.pop(context);
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => Padding(
                    padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                    child: CreateMissionSheet(editPreset: preset),
                  ),
                );
              },
            ),
            TextButton(
              child: Text('DELETE', style: GoogleFonts.shareTechMono(color: Colors.redAccent)),
              onPressed: () {
                dashboard.deleteCustomMission(preset.id);
                Navigator.pop(context);
              },
            ),
          ] else
            TextButton(
              child: Text('CLONE AS CUSTOM', style: GoogleFonts.shareTechMono(color: const Color(0xFF00FFCC))),
              onPressed: () {
                dashboard.addCustomMission('${preset.name} (Clone)', preset.moduleIds);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('MISSION CLONED TO CUSTOM SLOTS'), backgroundColor: Color(0xFF00FFCC)),
                );
              },
            ),
          TextButton(
            child: Text('CANCEL', style: GoogleFonts.shareTechMono(color: Colors.white24)),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildGhostModeHeader(BuildContext context) {
    return Consumer<MissionProvider>(
      builder: (context, mission, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: mission.isGhostModeEnabled ? const Color(0xFF00FFCC).withOpacity(0.05) : Colors.transparent,
            border: Border(bottom: BorderSide(color: mission.isGhostModeEnabled ? const Color(0xFF00FFCC).withOpacity(0.2) : Colors.white10)),
          ),
          child: Row(
            children: [
              Icon(
                mission.isGhostModeEnabled ? Icons.visibility_off : Icons.visibility,
                size: 16,
                color: mission.isGhostModeEnabled ? const Color(0xFF00FFCC) : Colors.white24,
              ),
              const SizedBox(width: 8),
              Text(
                'GHOST MODE',
                style: GoogleFonts.shareTechMono(
                  color: mission.isGhostModeEnabled ? const Color(0xFF00FFCC) : Colors.white24,
                  fontSize: 12,
                  letterSpacing: 1,
                  fontWeight: mission.isGhostModeEnabled ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              const Spacer(),
              Switch(
                value: mission.isGhostModeEnabled,
                activeColor: const Color(0xFF00FFCC),
                onChanged: (value) {
                  if (value) {
                    _showGhostModeWarning(context, mission);
                  } else {
                    mission.toggleGhostMode(false);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showGhostModeWarning(BuildContext context, MissionProvider mission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF121212),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFFFCC00)),
        ),
        title: Text(
          'WARNING: GHOST_MODE',
          style: GoogleFonts.shareTechMono(color: const Color(0xFFFFCC00)),
        ),
        content: Text(
          'System will run in background. Battery optimization might be affected. Ensuring persistent sensor logging even when minimize.',
          style: GoogleFonts.shareTechMono(color: Colors.white70, fontSize: 13),
        ),
        actions: [
          TextButton(
            child: Text('CANCEL', style: GoogleFonts.shareTechMono(color: Colors.white24)),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: Text('INITIALIZE', style: GoogleFonts.shareTechMono(color: const Color(0xFF00FFCC))),
            onPressed: () {
              mission.toggleGhostMode(true);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

class _RecordingIndicator extends StatefulWidget {
  const _RecordingIndicator();

  @override
  State<_RecordingIndicator> createState() => _RecordingIndicatorState();
}

class _RecordingIndicatorState extends State<_RecordingIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFFF3333).withOpacity(0.2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFFFF3333),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              'REC',
              style: GoogleFonts.shareTechMono(
                color: const Color(0xFFFF3333),
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
