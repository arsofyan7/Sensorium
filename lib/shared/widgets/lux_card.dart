import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:light_sensor/light_sensor.dart';

class LuxCard extends StatefulWidget {
  const LuxCard({super.key});

  @override
  State<LuxCard> createState() => _LuxCardState();
}

class _LuxCardState extends State<LuxCard> {
  int _lux = 0;
  StreamSubscription<int>? _luxSubscription;
  bool _isStreaming = false;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    try {
      // light_sensor 3.0.x API
      _luxSubscription = LightSensor.luxStream().listen((int lux) {
        if (!mounted) return;
        setState(() {
          _lux = lux;
          _isStreaming = true;
        });
      }, onError: (e) {
        debugPrint('[LUX] Error: $e');
      });
    } catch (e) {
      debugPrint('[LUX] Stream failed: $e');
    }
  }

  @override
  void dispose() {
    _luxSubscription?.cancel();
    super.dispose();
  }

  String _getEnvironmentLabel(int lux) {
    if (lux < 50) return 'DARK ROOM';
    if (lux < 250) return 'DIM LIGHT';
    if (lux < 800) return 'OFFICE AREA';
    if (lux < 10000) return 'OVERCAST // CLOUDY';
    return 'DIRECT DAYLIGHT';
  }

  Color _getEnvironmentColor(int lux) {
    if (lux < 50) return const Color(0xFF666666); // Dark
    if (lux < 250) return const Color(0xFF0099FF); // Blueish
    if (lux < 800) return const Color(0xFF00FFCC); // Default Neon
    if (lux < 10000) return const Color(0xFFFFCC00); // Yellow/Sun
    return const Color(0xFFFFFFFF); // Blinding White
  }

  @override
  Widget build(BuildContext context) {
    final label = _getEnvironmentLabel(_lux);
    final indicatorColor = _getEnvironmentColor(_lux);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: indicatorColor.withOpacity(0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: indicatorColor.withOpacity(0.05),
            blurRadius: 15,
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
                  Icon(Icons.lightbulb_outline, color: indicatorColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'PHOTOMETRY // LUX',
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
                  color: _isStreaming ? const Color(0xFF00FFCC).withOpacity(0.2) : Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _isStreaming ? 'LIVE' : 'OFFLINE',
                  style: GoogleFonts.shareTechMono(
                    color: _isStreaming ? const Color(0xFF00FFCC) : Colors.red,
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
                        _lux.toString(),
                        style: GoogleFonts.shareTechMono(
                          color: indicatorColor,
                          fontSize: 48,
                          height: 1.0,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(color: indicatorColor, blurRadius: 10)
                          ]
                        ),
                      ),
                      Text(
                        'LUX RATING',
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
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: indicatorColor.withOpacity(0.1),
                        border: Border.all(color: indicatorColor),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.shareTechMono(
                          color: indicatorColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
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
