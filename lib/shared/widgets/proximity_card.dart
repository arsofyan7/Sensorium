import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:proximity_sensor/proximity_sensor.dart';
import 'package:flutter/foundation.dart';

class ProximityCard extends StatefulWidget {
  const ProximityCard({super.key});

  @override
  State<ProximityCard> createState() => _ProximityCardState();
}

class _ProximityCardState extends State<ProximityCard> with SingleTickerProviderStateMixin {
  bool _isNear = false;
  StreamSubscription<int>? _subscription;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _listen();
  }

  Future<void> _listen() async {
    // Proximity sensor events: 0 = far, 1 = near (usually)
    // Some devices might use different values, but proximity_sensor package normalizes to int
    _subscription = ProximitySensor.events.listen((int event) {
      if (!mounted) return;
      setState(() {
        _isNear = (event > 0);
      });
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _isNear ? Colors.redAccent : const Color(0xFF00FFCC);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.5), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                   Icon(Icons.radar, color: statusColor, size: 20),
                   const SizedBox(width: 8),
                   Text(
                     'OBJECT RADAR',
                     style: GoogleFonts.shareTechMono(color: Colors.white, fontWeight: FontWeight.bold),
                   ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _isNear ? 'NEAR' : 'CLEAR',
                  style: GoogleFonts.shareTechMono(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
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
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Pulse Rings
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return Container(
                              width: 80 * _pulseController.value,
                              height: 80 * _pulseController.value,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: statusColor.withOpacity(1.0 - _pulseController.value),
                                  width: 2,
                                ),
                              ),
                            );
                          },
                        ),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.2),
                            shape: BoxShape.circle,
                            border: Border.all(color: statusColor, width: 2),
                            boxShadow: [
                              BoxShadow(color: statusColor.withOpacity(0.4), blurRadius: 10)
                            ],
                          ),
                          child: Icon(
                            _isNear ? Icons.warning : Icons.settings_remote,
                            color: statusColor,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isNear ? 'PROXIMITY_ALERT' : 'NO_OBJECTS_DETECTED',
                        style: GoogleFonts.shareTechMono(
                          color: statusColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'SENSOR: INFRARED_EMITTER',
                        style: GoogleFonts.shareTechMono(color: Colors.white24, fontSize: 10),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isNear ? 'TRIPWIRE_ENGAGED' : 'TRIPWIRE_STATUS: LISTENING',
                        style: GoogleFonts.shareTechMono(
                          color: _isNear ? Colors.redAccent.withOpacity(0.5) : Colors.white54,
                          fontSize: 10
                        ),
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
