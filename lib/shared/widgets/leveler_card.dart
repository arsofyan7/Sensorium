import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sensors_plus/sensors_plus.dart';

class LevelerCard extends StatefulWidget {
  const LevelerCard({super.key});

  @override
  State<LevelerCard> createState() => _LevelerCardState();
}

class _LevelerCardState extends State<LevelerCard> with SingleTickerProviderStateMixin {
  double _pitch = 0.0;
  double _roll = 0.0;
  StreamSubscription<AccelerometerEvent>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = accelerometerEventStream().listen((event) {
       // Calculation for pitch and roll based on accelerometer data
       final x = event.x;
       final y = event.y;
       final z = event.z;

       if (!mounted) return;
       setState(() {
         // pitch = atan2(y, z) / pi * 180
         // roll = atan2(-x, sqrt(y*y + z*z)) / pi * 180
         _pitch = atan2(y, z);
         _roll = atan2(-x, sqrt(y * y + z * z));
       });
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = const Color(0xFF00FFCC);
    // Normalized position for bubble (range -1 to 1)
    // Assuming +/- 45 degrees for sensitivity
    final double maxTilt = pi / 4; 
    final double posX = (_roll / maxTilt).clamp(-1.0, 1.0);
    final double posY = (_pitch / maxTilt).clamp(-1.0, 1.0);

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
                   Icon(Icons.architecture, color: accentColor, size: 20),
                   const SizedBox(width: 8),
                   Text(
                     'PRECISION // LEVEL',
                     style: GoogleFonts.shareTechMono(color: Colors.white, fontWeight: FontWeight.bold),
                   ),
                 ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.purpleAccent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'WATERPAS',
                  style: GoogleFonts.shareTechMono(color: Colors.purpleAccent, fontSize: 10, fontWeight: FontWeight.bold),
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
                  child: Center(
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white30, width: 2),
                      ),
                      child: Stack(
                        children: [
                          Center(child: Container(width: 2, height: 100, color: Colors.white10)),
                          Center(child: Container(width: 100, height: 2, color: Colors.white10)),
                          Center(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 100),
                              curve: Curves.easeOut,
                              alignment: Alignment(posX, posY),
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: accentColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [BoxShadow(color: accentColor.withOpacity(0.6), blurRadius: 10)],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       _buildInfoRow('PITCH', '${(_pitch * 180 / pi).toStringAsFixed(1)}°', const Color(0xFF00FFCC)),
                       _buildInfoRow('ROLL', '${(_roll * 180 / pi).toStringAsFixed(1)}°', const Color(0xFF00FFCC)),
                       _buildInfoRow('STABILITY', _isStable() ? 'OPTIMAL' : 'UNCALIBRATED', _isStable() ? const Color(0xFF00FFCC) : Colors.orange),
                       _buildInfoRow('AXIS', 'TRIPLE_PLANE', Colors.white54),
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

  bool _isStable() {
    return (_pitch * 180 / pi).abs() < 1.0 && (_roll * 180 / pi).abs() < 1.0;
  }

  Widget _buildInfoRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.shareTechMono(color: Colors.white24, fontSize: 10)),
          Text(value, style: GoogleFonts.shareTechMono(color: valueColor, fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
