import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/services/sensor_service.dart';
import '../../core/services/mission_provider.dart';

class VibrationCard extends StatelessWidget {
  const VibrationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<SensorService, MissionProvider>(
      builder: (context, sensorService, missionProvider, child) {
        return StreamBuilder<SensorReading>(
          stream: sensorService.accelerometers,
          builder: (context, snapshot) {
            final data = snapshot.data;
            final history = sensorService.accelHistory;
            final double magnitude = data?.magnitude ?? 0.0;
            final double pitch = data?.pitch ?? 0.0;
            final double roll = data?.roll ?? 0.0;
            final double gForce = magnitude / 9.81;
            
            final double p2p = missionProvider.peakToPeakAccel / 9.81; // in G

            bool isVibrating = gForce > 1.2 && gForce < 2.5;
            bool isImpact = gForce >= 2.5;
            bool isStable = gForce <= 1.2;

            Color statusColor = const Color(0xFF00FF00); // STABLE
            String statusText = 'STATUS: STABLE';
            if (isImpact) {
              statusColor = const Color(0xFFFF3333); // IMPACT
              statusText = 'STATUS: IMPACT DETECTED';
            } else if (isVibrating) {
              statusColor = const Color(0xFFFFCC00); // VIBRATING
              statusText = 'STATUS: VIBRATING';
            }

            final accentColor = const Color(0xFF0099FF); // Cyber Blue

            return Container(
              decoration: BoxDecoration(
                color: const Color(0xFF121212),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isStable ? accentColor.withOpacity(0.3) : statusColor.withOpacity(0.8),
                  width: isStable ? 1 : 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isStable ? accentColor.withOpacity(0.05) : statusColor.withOpacity(0.3),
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
                          Icon(Icons.vibration, color: accentColor, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'VIBRATION / SEISMIC',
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
                          fontWeight: isStable ? FontWeight.normal : FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white10),
                  Expanded(
                    child: Row(
                      children: [
                        // Numerical Data
                        Expanded(
                          flex: 2,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TOTAL G-FORCE',
                                style: GoogleFonts.shareTechMono(
                                  color: Colors.white54,
                                  fontSize: 10,
                                ),
                              ),
                              Text(
                                '${gForce.toStringAsFixed(2)} G',
                                style: GoogleFonts.shareTechMono(
                                  color: statusColor,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _MiniDataRow(label: 'P2P', value: '${p2p.toStringAsFixed(2)} G', color: const Color(0xFFFFCC00)),
                              _MiniDataRow(label: 'PITCH', value: '${pitch.toStringAsFixed(1)}°', color: accentColor),
                              _MiniDataRow(label: 'ROLL', value: '${roll.toStringAsFixed(1)}°', color: accentColor),
                            ],
                          ),
                        ),
                        // Sparkline
                        Expanded(
                          flex: 3,
                          child: Container(
                            padding: const EdgeInsets.only(top: 10, bottom: 10, left: 10),
                            child: LineChart(
                              LineChartData(
                                gridData: const FlGridData(show: false),
                                titlesData: const FlTitlesData(show: false),
                                borderData: FlBorderData(show: false),
                                lineBarsData: [
                                  LineChartBarData(
                                    spots: history.asMap().entries.map((e) {
                                      return FlSpot(e.key.toDouble(), e.value.magnitude);
                                    }).toList(),
                                    isCurved: true,
                                    color: statusColor,
                                    barWidth: 2,
                                    isStrokeCapRound: true,
                                    dotData: const FlDotData(show: false),
                                    belowBarData: BarAreaData(
                                      show: true,
                                      color: statusColor.withOpacity(0.15),
                                    ),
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
}

class _MiniDataRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniDataRow({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.0),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '$label:',
              style: GoogleFonts.shareTechMono(color: Colors.white54, fontSize: 10),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.shareTechMono(color: color, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
