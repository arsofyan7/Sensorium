import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/services/sensor_service.dart';

class CompassCard extends StatefulWidget {
  const CompassCard({super.key});

  @override
  State<CompassCard> createState() => _CompassCardState();
}

class _CompassCardState extends State<CompassCard> {
  @override
  Widget build(BuildContext context) {
    final sensorService = context.watch<SensorService>();
    final double magneticStrength = sensorService.magHistory.isNotEmpty 
        ? sensorService.magHistory.last.magnitude 
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withOpacity(0.5), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                   Icon(Icons.explore, color: Colors.amber, size: 20),
                   const SizedBox(width: 8),
                   Text(
                     'TACTICAL COMPASS',
                     style: GoogleFonts.shareTechMono(
                       color: Colors.white,
                       fontWeight: FontWeight.bold,
                     ),
                   ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'MAGN: ${magneticStrength.toStringAsFixed(1)}μT',
                  style: GoogleFonts.shareTechMono(color: Colors.amber, fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<CompassEvent>(
              stream: FlutterCompass.events,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
                }

                double? direction = snapshot.data?.heading;

                // If hardware not available
                if (direction == null) {
                  return Center(child: Text('COMPASS HARDWARE N/A', style: GoogleFonts.shareTechMono(color: Colors.white24)));
                }

                return Stack(
                  children: [
                    Center(
                      child: Transform.rotate(
                        angle: (direction * (math.pi / 180) * -1),
                        child: CustomPaint(
                          size: const Size(180, 180),
                          painter: CompassPainter(),
                        ),
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${direction.toInt().abs()}°',
                            style: GoogleFonts.shareTechMono(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(color: Colors.amber.withOpacity(0.8), blurRadius: 10)
                              ]
                            ),
                          ),
                          Text(
                            _getCardinal(direction),
                            style: GoogleFonts.shareTechMono(
                              color: Colors.amber,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Sharp Needle Indicator at Top
                    Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: [
                            BoxShadow(color: Colors.amber.withOpacity(0.5), blurRadius: 4)
                          ]
                        ),
                      ),
                    )
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getCardinal(double direction) {
    direction = direction % 360;
    if (direction < 0) direction += 360;

    if (direction >= 337.5 || direction < 22.5) return 'N';
    if (direction >= 22.5 && direction < 67.5) return 'NE';
    if (direction >= 67.5 && direction < 112.5) return 'E';
    if (direction >= 112.5 && direction < 157.5) return 'SE';
    if (direction >= 157.5 && direction < 202.5) return 'S';
    if (direction >= 202.5 && direction < 247.5) return 'SW';
    if (direction >= 247.5 && direction < 292.5) return 'W';
    if (direction >= 292.5 && direction < 337.5) return 'NW';
    return 'N';
  }
}

class CompassPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paintCircle = Paint()
      ..color = Colors.white10
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final paintTick = Paint()
      ..color = Colors.amber.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final paintText = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    // Draw background circle
    canvas.drawCircle(center, radius, paintCircle);
    canvas.drawCircle(center, radius * 0.8, paintCircle);

    // Draw Ticks & Letters
    for (int i = 0; i < 360; i += 10) {
      final double angle = i * math.pi / 180;
      final bool isMajor = i % 90 == 0;
      final bool isMedium = i % 30 == 0;

      final startOffset = Offset(
        center.dx + (radius * (isMajor ? 0.7 : (isMedium ? 0.75 : 0.8))) * math.cos(angle - math.pi / 2),
        center.dy + (radius * (isMajor ? 0.7 : (isMedium ? 0.75 : 0.8))) * math.sin(angle - math.pi / 2),
      );
      final endOffset = Offset(
        center.dx + radius * 0.9 * math.cos(angle - math.pi / 2),
        center.dy + radius * 0.9 * math.sin(angle - math.pi / 2),
      );

      paintTick.color = isMajor ? Colors.amber : Colors.amber.withOpacity(0.3);
      paintTick.strokeWidth = isMajor ? 3 : 1;
      canvas.drawLine(startOffset, endOffset, paintTick);

      if (isMajor) {
        String label = '';
        switch (i) {
          case 0: label = 'N'; break;
          case 90: label = 'E'; break;
          case 180: label = 'S'; break;
          case 270: label = 'W'; break;
        }

        paintText.text = TextSpan(
          text: label,
          style: GoogleFonts.shareTechMono(
            color: label == 'N' ? Colors.redAccent : Colors.amber,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        );
        paintText.layout();
        paintText.paint(
          canvas,
          Offset(
            center.dx + (radius * 0.55) * math.cos(angle - math.pi / 2) - paintText.width / 2,
            center.dy + (radius * 0.55) * math.sin(angle - math.pi / 2) - paintText.height / 2,
          ),
        );
      }
    }

    // Draw Crosshair lines
    final paintCross = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(center.dx - radius, center.dy), Offset(center.dx + radius, center.dy), paintCross);
    canvas.drawLine(Offset(center.dx, center.dy - radius), Offset(center.dx, center.dy + radius), paintCross);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
