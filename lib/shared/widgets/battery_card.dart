import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:battery_plus/battery_plus.dart';

class BatteryCard extends StatefulWidget {
  const BatteryCard({super.key});

  @override
  State<BatteryCard> createState() => _BatteryCardState();
}

class _BatteryCardState extends State<BatteryCard> {
  final Battery _battery = Battery();
  int _batteryLevel = 100;
  BatteryState _batteryState = BatteryState.full;
  StreamSubscription<BatteryState>? _batteryStateSubscription;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _getBatteryLevel();
    _batteryStateSubscription = _battery.onBatteryStateChanged.listen((state) {
      if (!mounted) return;
      setState(() {
        _batteryState = state;
      });
      _getBatteryLevel();
    });
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _getBatteryLevel();
    });
  }

  Future<void> _getBatteryLevel() async {
    final level = await _battery.batteryLevel;
    if (!mounted) return;
    setState(() { _batteryLevel = level; });
  }

  @override
  void dispose() {
    _batteryStateSubscription?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isCharging = _batteryState == BatteryState.charging;
    final color = _batteryLevel > 20 ? const Color(0xFF00FFCC) : Colors.redAccent;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                   Icon(Icons.battery_std, color: color, size: 20),
                   const SizedBox(width: 8),
                   Text(
                     'POWER // MONITOR',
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
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  isCharging ? 'CHARGING' : 'DISCHARGING',
                  style: GoogleFonts.shareTechMono(color: color, fontSize: 10),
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
                    children: [
                       Icon(
                         _getBatteryIcon(),
                         size: 64,
                         color: color,
                       ),
                       const SizedBox(height: 8),
                       Text(
                         '$_batteryLevel%',
                         style: GoogleFonts.shareTechMono(
                           color: Colors.white,
                           fontSize: 32,
                           fontWeight: FontWeight.bold,
                         ),
                       ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow('LEVEL', '$_batteryLevel%', Colors.white),
                      _buildInfoRow('STATUS', isCharging ? 'ACTIVE UPLINK' : 'DEPLETING', color),
                      _buildInfoRow('HEALTH', 'OPTIMAL', const Color(0xFF00FFCC)),
                      _buildInfoRow('SOURCE', isCharging ? 'DC IN' : 'INTERNAL', Colors.white54),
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

  IconData _getBatteryIcon() {
    if (_batteryState == BatteryState.charging) return Icons.battery_charging_full;
    if (_batteryLevel > 90) return Icons.battery_full;
    if (_batteryLevel > 60) return Icons.battery_6_bar;
    if (_batteryLevel > 40) return Icons.battery_4_bar;
    if (_batteryLevel > 20) return Icons.battery_2_bar;
    return Icons.battery_0_bar;
  }

  Widget _buildInfoRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.shareTechMono(color: Colors.white24, fontSize: 10)),
          Text(value, style: GoogleFonts.shareTechMono(color: valueColor, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
