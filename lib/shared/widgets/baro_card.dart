import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:fl_chart/fl_chart.dart';

class BaroCard extends StatefulWidget {
  const BaroCard({super.key});

  @override
  State<BaroCard> createState() => _BaroCardState();
}

class _BaroCardState extends State<BaroCard> {
  double _pressure = 0.0;
  final List<double> _history = [];
  StreamSubscription<BarometerEvent>? _subscription;
  bool _isAvailable = false;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    _subscription = barometerEventStream().listen((event) {
      if (!mounted) return;
      if (!_isAvailable) {
        setState(() { _isAvailable = true; });
      }
      setState(() {
        _pressure = event.pressure;
        _history.add(event.pressure);
        if (_history.length > 50) _history.removeAt(0);
      });
    }, onError: (e) {
      debugPrint('[BARO] Stream error: $e');
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAvailable) {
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
              const Icon(Icons.cloud_off, color: Colors.white24, size: 32),
              const SizedBox(height: 8),
              Text(
                'BAROMETER HARDWARE NOT DETECTED',
                style: GoogleFonts.shareTechMono(color: Colors.white24, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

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
                  Icon(Icons.speed, color: accentColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'BARO // PRESSURE',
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
                  color: accentColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'hPa',
                  style: GoogleFonts.shareTechMono(color: accentColor, fontSize: 10),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _pressure.toStringAsFixed(1),
                        style: GoogleFonts.shareTechMono(
                          color: Colors.white,
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'ATMOSPHERIC PRESSURE',
                        style: GoogleFonts.shareTechMono(color: Colors.white54, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Container(
                    padding: const EdgeInsets.only(top: 10, bottom: 10),
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _history.asMap().entries.map((e) {
                              return FlSpot(e.key.toDouble(), e.value);
                            }).toList(),
                            isCurved: true,
                            color: accentColor,
                            barWidth: 2,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(show: true, color: accentColor.withOpacity(0.1)),
                          ),
                        ],
                        minY: (_history.isEmpty) ? 900 : _history.reduce((a, b) => a < b ? a : b) - 2,
                        maxY: (_history.isEmpty) ? 1100 : _history.reduce((a, b) => a > b ? a : b) + 2,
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
