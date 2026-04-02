import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/services/sensor_service.dart';

class ArtificialHorizonCard extends StatelessWidget {
  const ArtificialHorizonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SensorService>(
      builder: (context, sensorService, child) {
        return StreamBuilder<SensorReading>(
          stream: sensorService.accelerometers,
          builder: (context, snapshot) {
            final data = snapshot.data;
            // From our Gyro integration, we get pitch and roll in degrees
            final double pitch = data?.pitch ?? 0.0;
            final double roll = data?.roll ?? 0.0;
            final double yaw = data?.rawZ ?? 0.0; // Raw yaw rate for display if needed

            final accentColor = const Color(0xFFFFCC00); // Industrial Amber

            return Container(
              decoration: BoxDecoration(
                color: const Color(0xFF121212),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: accentColor.withOpacity(0.3), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withOpacity(0.05),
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
                          Icon(Icons.screen_rotation, color: accentColor, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'GYRO // ORIENTATION',
                            style: GoogleFonts.shareTechMono(
                              color: accentColor,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'STATUS: CALIBRATED',
                        style: GoogleFonts.shareTechMono(
                          color: const Color(0xFF00FF00),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white10),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Telemetry Data
                        Expanded(
                          flex: 1,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                             _TelemetryRow(label: 'PITCH', value: pitch, unit: '°', color: const Color(0xFF0099FF)),
                             _TelemetryRow(label: 'ROLL', value: roll, unit: '°', color: const Color(0xFF00FFCC)),
                             _TelemetryRow(label: 'YAW RT', value: yaw, unit: '°/s', color: const Color(0xFFFF3366)),
                            ],
                          ),
                        ),
                        // The Artificial Horizon
                        Expanded(
                          flex: 1,
                          child: Center(
                            child: _buildHorizon(pitch, roll),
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

  Widget _buildHorizon(double pitch, double roll) {
    // Math to convert pitch degrees into pixel translation
    // Let's assume 1 degree = 1 pixel translation for simplicity
    final double pitchOffset = pitch.clamp(-45.0, 45.0); 
    final double rollRad = -roll * math.pi / 180.0;

    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24, width: 2),
        color: const Color(0xFF0A0A0A),
      ),
      child: ClipOval(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Rotated and Translated Background
            Transform.rotate(
              angle: rollRad,
              child: Transform.translate(
                offset: Offset(0, pitchOffset * 1.5), // sensitivity multiplier
                child: Container(
                  width: 200,
                  height: 300, // Extra height so it doesn't clip when translating
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [const Color(0xFF0066CC), const Color(0xFF0099FF)],
                            ),
                          ),
                        ),
                      ),
                      // Horizon Line separator
                      Container(height: 1, color: Colors.white),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [const Color(0xFF663300), const Color(0xFF331A00)],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Fixed Aircraft Crosshair Reference
            CustomPaint(
              size: const Size(120, 120),
              painter: _CrosshairPainter(),
            ),
          ],
        ),
      ),
    );
  }
}

class _CrosshairPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFCC00)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);

    // Draw central dot
    canvas.drawCircle(center, 2.0, paint..style = PaintingStyle.fill);
    
    // Draw wings
    canvas.drawLine(
      Offset(center.dx - 30, center.dy),
      Offset(center.dx - 10, center.dy),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx + 10, center.dy),
      Offset(center.dx + 30, center.dy),
      paint,
    );
    
    // Draw tail
    canvas.drawLine(
      Offset(center.dx, center.dy + 10),
      Offset(center.dx, center.dy + 20),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TelemetryRow extends StatelessWidget {
  final String label;
  final double value;
  final String unit;
  final Color color;

  const _TelemetryRow({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.shareTechMono(color: Colors.white54, fontSize: 10),
          ),
          Text(
            '${value.toStringAsFixed(2)}$unit',
            style: GoogleFonts.shareTechMono(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
