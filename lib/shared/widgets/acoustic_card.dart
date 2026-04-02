import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:noise_meter/noise_meter.dart';
import 'package:permission_handler/permission_handler.dart';

class AcousticCard extends StatefulWidget {
  const AcousticCard({super.key});

  @override
  State<AcousticCard> createState() => _AcousticCardState();
}

class _AcousticCardState extends State<AcousticCard> {
  bool _isRecording = false;
  bool _permissionGranted = false;
  double _currentDecibel = 0.0;
  double _maxDecibel = 0.0;
  StreamSubscription<NoiseReading>? _noiseSubscription;
  late NoiseMeter _noiseMeter;

  @override
  void initState() {
    super.initState();
    _noiseMeter = NoiseMeter();
    _checkPermissionAndStart();
  }

  Future<void> _checkPermissionAndStart() async {
    PermissionStatus status = await Permission.microphone.request();
    if (status.isGranted) {
      setState(() {
        _permissionGranted = true;
      });
      _startListening();
    } else {
      setState(() {
        _permissionGranted = false;
        _isRecording = false;
      });
    }
  }

  void _onData(NoiseReading noiseReading) {
    if (!mounted) return;
    setState(() {
      _currentDecibel = noiseReading.meanDecibel;
      if (_currentDecibel > _maxDecibel) {
        _maxDecibel = _currentDecibel;
      }
    });
  }

  void _onError(Object error) {
    debugPrint('[ACOUSTIC] Error: $error');
    _stopListening();
  }

  void _startListening() {
    try {
      _noiseSubscription = _noiseMeter.noise.listen(_onData, onError: _onError);
      setState(() { _isRecording = true; });
    } catch (e) {
      debugPrint('[ACOUSTIC] Start failed: $e');
    }
  }

  void _stopListening() {
    _noiseSubscription?.cancel();
    setState(() {
      _isRecording = false;
    });
  }

  @override
  void dispose() {
    _noiseSubscription?.cancel();
    super.dispose();
  }

  Color _getDecibelColor(double db) {
    if (db < 50) return const Color(0xFF00FF00); // Green
    if (db < 80) return const Color(0xFFFFCC00); // Yellow
    return const Color(0xFFFF3333); // Red
  }

  @override
  Widget build(BuildContext context) {
    if (!_permissionGranted) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF121212),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.withOpacity(0.5)),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.mic_off, color: Colors.red, size: 32),
              const SizedBox(height: 16),
              Text(
                'MICROPHONE PERMISSION REQUIRED',
                style: GoogleFonts.shareTechMono(color: Colors.red),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _checkPermissionAndStart,
                child: const Text('ENABLE'),
              ),
            ],
          ),
        ),
      );
    }

    final barColor = _getDecibelColor(_currentDecibel);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: barColor.withOpacity(0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: barColor.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.graphic_eq, color: barColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'ACOUSTIC // DB',
                    style: GoogleFonts.shareTechMono(
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: _isRecording ? const Color(0xFF00FFCC).withOpacity(0.2) : Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _isRecording ? 'LIVE' : 'OFFLINE',
                  style: GoogleFonts.shareTechMono(
                    color: _isRecording ? const Color(0xFF00FFCC) : Colors.red,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        _currentDecibel.toStringAsFixed(1),
                        style: GoogleFonts.shareTechMono(
                          color: barColor,
                          fontSize: 48,
                          height: 1.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'PEAK: ${_maxDecibel.toStringAsFixed(1)} dB',
                        style: GoogleFonts.shareTechMono(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // Custom peak meter visualizer
                      final height = constraints.maxHeight;
                      // normalize DB max 120
                      final ratio = (_currentDecibel / 120.0).clamp(0.0, 1.0);
                      final filledHeight = height * ratio;
                      
                      return Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Container(
                            width: 20,
                            height: height,
                            decoration: BoxDecoration(
                              color: Colors.white10,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          Container(
                            width: 20,
                            height: filledHeight,
                            decoration: BoxDecoration(
                              color: barColor,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(color: barColor.withOpacity(0.6), blurRadius: 8),
                              ]
                            ),
                          ),
                        ],
                      );
                    },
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
