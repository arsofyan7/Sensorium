import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

class PedometerCard extends StatefulWidget {
  const PedometerCard({super.key});

  @override
  State<PedometerCard> createState() => _PedometerCardState();
}

class _PedometerCardState extends State<PedometerCard> {
  late Stream<StepCount> _stepCountStream;
  late Stream<PedestrianStatus> _pedestrianStatusStream;
  String _status = 'UNKNOWN';
  String _steps = '0';
  bool _hasPermissions = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final status = await Permission.activityRecognition.request();
    if (status.isGranted && mounted) {
      setState(() { _hasPermissions = true; });
      _initPedometer();
    }
  }

  void _initPedometer() {
    _pedestrianStatusStream = Pedometer.pedestrianStatusStream;
    _pedestrianStatusStream.listen(_onPedestrianStatus).onError(_onPedestrianStatusError);

    _stepCountStream = Pedometer.stepCountStream;
    _stepCountStream.listen(_onStepCount).onError(_onStepCountError);
  }

  void _onStepCount(StepCount event) {
    if (mounted) {
      setState(() {
        _steps = event.steps.toString();
      });
    }
  }

  void _onPedestrianStatus(PedestrianStatus event) {
    if (mounted) {
      setState(() {
        _status = event.status.toUpperCase();
      });
    }
  }

  void _onPedestrianStatusError(error) {
    setState(() { _status = 'STATUS_N/A'; });
  }

  void _onStepCountError(error) {
    setState(() { _steps = '0'; });
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = const Color(0xFF00FFCC);
    final distance = (int.tryParse(_steps) ?? 0) * 0.762; // 0.762m average step

    if (!_hasPermissions) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF121212),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.privacy_tip, color: Colors.white24, size: 32),
              const SizedBox(height: 8),
              Text(
                'PERMISSION REQUIRED: ACTIVITY',
                style: GoogleFonts.shareTechMono(color: Colors.white24, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withOpacity(0.5), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                   Icon(Icons.directions_walk, color: accentColor, size: 20),
                   const SizedBox(width: 8),
                   Text(
                     'STEALTH // TRACKER',
                     style: GoogleFonts.shareTechMono(color: Colors.white, fontWeight: FontWeight.bold),
                   ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _status,
                  style: GoogleFonts.shareTechMono(color: accentColor, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _steps,
                        style: GoogleFonts.shareTechMono(
                          color: Colors.white,
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'STEPS COUNT',
                        style: GoogleFonts.shareTechMono(color: Colors.white54, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${distance.toStringAsFixed(1)}m',
                        style: GoogleFonts.shareTechMono(
                          color: accentColor,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'DISTANCE_EST',
                        style: GoogleFonts.shareTechMono(color: Colors.white24, fontSize: 10),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 20,
                        width: 80,
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.05),
                          border: Border.all(color: accentColor.withOpacity(0.2)),
                        ),
                        child: Center(
                          child: Text(
                            'GPS_OFFSETS_DECORRELATED',
                            style: GoogleFonts.shareTechMono(color: Colors.white24, fontSize: 6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
