import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/services/sensor_service.dart';

class ProtractorCard extends StatefulWidget {
  const ProtractorCard({super.key});

  @override
  State<ProtractorCard> createState() => _ProtractorCardState();
}

class _ProtractorCardState extends State<ProtractorCard> {
  double _currentAngle = 0.0;
  bool _isFrozen = false;
  double _frozenAngle = 0.0;
  StreamSubscription<SensorReading>? _subscription;

  @override
  void initState() {
    super.initState();
    final sensorService = context.read<SensorService>();
    _subscription = sensorService.accelerometers.listen((reading) {
      if (!mounted || _isFrozen) return;
      setState(() {
        _currentAngle = reading.roll; // Using Roll for rotation-angle measurement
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
    final double displayAngle = _isFrozen ? _frozenAngle : _currentAngle;
    final accentColor = const Color(0xFF00FFCC);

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
                     'PROTRACTOR // ANGLE',
                     style: GoogleFonts.shareTechMono(
                       color: Colors.white,
                       fontWeight: FontWeight.bold,
                     ),
                   ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    if (!_isFrozen) {
                      _frozenAngle = _currentAngle;
                    }
                    _isFrozen = !_isFrozen;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _isFrozen ? Colors.redAccent.withOpacity(0.2) : accentColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: _isFrozen ? Colors.redAccent : accentColor, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isFrozen ? Icons.lock : Icons.lock_open,
                        color: _isFrozen ? Colors.redAccent : accentColor,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _isFrozen ? 'FROZEN' : 'LIVE',
                        style: GoogleFonts.shareTechMono(
                          color: _isFrozen ? Colors.redAccent : accentColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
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
                  flex: 5,
                  child: Center(
                    child: CustomPaint(
                      size: const Size(200, 100),
                      painter: ProtractorPainter(
                        angle: displayAngle,
                        color: _isFrozen ? Colors.redAccent : accentColor,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${displayAngle.abs().toStringAsFixed(1)}°',
                        style: GoogleFonts.shareTechMono(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                         _isFrozen ? 'HOLD MODE' : 'ROTATION ANGLE',
                        style: GoogleFonts.shareTechMono(color: Colors.white54, fontSize: 10),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'PRECISION: ±0.1°',
                        style: GoogleFonts.shareTechMono(color: accentColor.withOpacity(0.5), fontSize: 10),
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

class ProtractorPainter extends CustomPainter {
  final double angle;
  final Color color;

  ProtractorPainter({required this.angle, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2;

    final paintArc = Paint()
      ..color = Colors.white10
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final paintFill = Paint()
      ..color = color.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    final paintLine = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final paintTick = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1;

    // Draw Semi-circle arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi,
      math.pi,
      false,
      paintArc,
    );

    // Draw Shaded area for current angle
    final double radAngle = (angle % 360) * math.pi / 180;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 1.5,
      radAngle,
      true,
      paintFill,
    );

    // Draw Degree Ticks
    for (int i = 0; i <= 180; i += 10) {
      final double currentRad = (i + 180) * math.pi / 180;
      final bool isMajor = i % 30 == 0;
      
      final start = Offset(
        center.dx + (radius * (isMajor ? 0.8 : 0.9)) * math.cos(currentRad),
        center.dy + (radius * (isMajor ? 0.8 : 0.9)) * math.sin(currentRad),
      );
      final end = Offset(
        center.dx + radius * math.cos(currentRad),
        center.dy + radius * math.sin(currentRad),
      );
      
      paintTick.color = isMajor ? Colors.white38 : Colors.white12;
      canvas.drawLine(start, end, paintTick);
    }

    // Draw Indicator Line
    final indicatorX = center.dx + radius * math.cos(math.pi * 1.5 + radAngle);
    final indicatorY = center.dy + radius * math.sin(math.pi * 1.5 + radAngle);
    canvas.drawLine(center, Offset(indicatorX, indicatorY), paintLine);

    // Center point
    canvas.drawCircle(center, 4, paintLine);
  }

  @override
  bool shouldRepaint(ProtractorPainter oldDelegate) => oldDelegate.angle != angle || oldDelegate.color != color;
}
