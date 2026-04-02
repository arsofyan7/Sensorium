import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../../core/services/sensor_service.dart';

class MetalDetectorCard extends StatefulWidget {
  const MetalDetectorCard({super.key});

  @override
  State<MetalDetectorCard> createState() => _MetalDetectorCardState();
}

class _MetalDetectorCardState extends State<MetalDetectorCard> {
  DateTime _lastHaptic = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Consumer<SensorService>(
      builder: (context, sensorService, child) {
        return StreamBuilder<SensorReading>(
          stream: sensorService.magnetometers,
          builder: (context, snapshot) {
            final data = snapshot.data;
            final double magnitude = data?.magnitude ?? 0.0;
            final bool isStable = data?.isStable ?? true;
            final double maxStrength = sensorService.globalMaxMag;
            
            bool isMetalDetected = magnitude > 80.0;
            bool isExtreme = magnitude > 200.0;
            
            // Overarching EMF Alarm (Sudden jumps)
            bool isEmfSpike = !isStable;

            Color statusColor = const Color(0xFF00FF00); // CLEAR
            String statusText = 'STATUS: NOMINAL';
            
            if (isEmfSpike) {
              statusColor = const Color(0xFFFF3333); 
              statusText = 'EMF INTERFERENCE DETECTED';
              _triggerHaptic(duration: const Duration(milliseconds: 100)); 
            } else if (isExtreme) {
              statusColor = const Color(0xFFFF3333); 
              statusText = 'EXTREME FIELD PROXIMITY';
              _triggerHaptic(duration: const Duration(milliseconds: 100)); 
            } else if (isMetalDetected) {
              statusColor = const Color(0xFFFFCC00); 
              statusText = 'METAL PROXIMITY';
              _triggerHaptic(duration: const Duration(milliseconds: 500)); 
            }

            final accentColor = const Color(0xFFFF3366); // Laser Pink

            return Container(
              decoration: BoxDecoration(
                color: const Color(0xFF121212),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isMetalDetected || isEmfSpike ? statusColor.withOpacity(0.8) : accentColor.withOpacity(0.3),
                  width: isMetalDetected || isEmfSpike ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isMetalDetected || isEmfSpike ? statusColor.withOpacity(0.3) : accentColor.withOpacity(0.05),
                    blurRadius: 10,
                    spreadRadius: 2,
                  )
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.radar, color: accentColor, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'MAGNETOMETRY SCAN',
                            style: GoogleFonts.shareTechMono(
                              color: accentColor,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        statusText,
                        style: GoogleFonts.shareTechMono(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: (isMetalDetected || isEmfSpike) ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white10),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Left Text Data
                        Expanded(
                          flex: 1,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'FIELD STRENGTH',
                                style: GoogleFonts.shareTechMono(
                                  color: Colors.white54,
                                  fontSize: 10,
                                ),
                              ),
                              Text(
                                '${magnitude.toStringAsFixed(1)}',
                                style: GoogleFonts.shareTechMono(
                                  color: statusColor,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'µT (Microteslas)',
                                style: GoogleFonts.shareTechMono(
                                  color: accentColor,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'MAX DETECTED',
                                style: GoogleFonts.shareTechMono(
                                  color: Colors.white54,
                                  fontSize: 10,
                                ),
                              ),
                              Text(
                                '${maxStrength.toStringAsFixed(1)} µT',
                                style: GoogleFonts.shareTechMono(
                                  color: const Color(0xFFFFCC00),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        // Right Circular Indicator
                        Expanded(
                          flex: 1,
                          child: Center(
                            child: SizedBox(
                              height: 80,
                              width: 80,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CircularProgressIndicator(
                                    value: (magnitude / 250.0).clamp(0.0, 1.0),
                                    strokeWidth: 8,
                                    backgroundColor: Colors.white10,
                                    color: statusColor,
                                  ),
                                  Icon(
                                    isExtreme || isEmfSpike ? Icons.warning : Icons.sensors,
                                    color: isMetalDetected || isEmfSpike ? statusColor : Colors.white54,
                                    size: 30,
                                  ),
                                ],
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
          },
        );
      },
    );
  }

  void _triggerHaptic({required Duration duration}) {
    final now = DateTime.now();
    if (now.difference(_lastHaptic) > duration) {
      HapticFeedback.heavyImpact();
      _lastHaptic = now;
    }
  }
}
