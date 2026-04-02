import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class GeoCard extends StatefulWidget {
  const GeoCard({super.key});

  @override
  State<GeoCard> createState() => _GeoCardState();
}

class _GeoCardState extends State<GeoCard> {
  bool _permissionGranted = false;
  bool _isMetricSpeed = false; // false = m/s, true = km/h
  Position? _currentPosition;
  StreamSubscription<Position>? _positionStream;

  @override
  void initState() {
    super.initState();
    _checkPermissionAndStart();
  }

  Future<void> _checkPermissionAndStart() async {
    PermissionStatus status = await Permission.locationWhenInUse.request();
    if (status.isGranted) {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
         setState(() {
           _permissionGranted = false;
         });
         return;
      }
      setState(() {
        _permissionGranted = true;
      });
      _startListening();
    } else {
      setState(() {
        _permissionGranted = false;
      });
    }
  }

  void _startListening() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 0,
    );
    _positionStream = Geolocator.getPositionStream(locationSettings: locationSettings)
        .listen((Position? position) {
      if (!mounted) return;
      setState(() {
        _currentPosition = position;
      });
    });
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_permissionGranted) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF121212),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.withOpacity(0.5)),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_disabled, color: Colors.red, size: 32),
              const SizedBox(height: 16),
              Text(
                'LOCATION SERVICE PERMISSION REQUIRED',
                style: GoogleFonts.shareTechMono(color: Colors.red),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _checkPermissionAndStart,
                child: const Text('ENABLE GPS'),
              ),
            ],
          ),
        ),
      );
    }

    final double lat = _currentPosition?.latitude ?? 0.0;
    final double lng = _currentPosition?.longitude ?? 0.0;
    final double alt = _currentPosition?.altitude ?? 0.0;
    final double rawSpeed = _currentPosition?.speed ?? 0.0; // m/s
    final double displaySpeed = _isMetricSpeed ? (rawSpeed * 3.6) : rawSpeed;
    final String speedUnit = _isMetricSpeed ? 'KM/H' : 'M/S';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF00FFCC).withOpacity(0.5), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.satellite_alt, color: Color(0xFF00FFCC), size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'GEO // NAV',
                    style: GoogleFonts.shareTechMono(
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      setState(() {
                        _isMetricSpeed = !_isMetricSpeed;
                      });
                      HapticFeedback.lightImpact();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.purpleAccent.withOpacity(0.2),
                        border: Border.all(color: Colors.purpleAccent),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'UNIT: $speedUnit',
                        style: GoogleFonts.shareTechMono(
                          color: Colors.purpleAccent,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: _currentPosition != null
                          ? const Color(0xFF00FFCC).withOpacity(0.2)
                          : Colors.orange.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _currentPosition != null ? 'TRACKING' : 'ACQUIRING...',
                      style: GoogleFonts.shareTechMono(
                        color: _currentPosition != null ? const Color(0xFF00FFCC) : Colors.orange,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'LATITUDE',
                        style: GoogleFonts.shareTechMono(color: Colors.white54, fontSize: 10),
                      ),
                      Text(
                        lat.toStringAsFixed(6),
                        style: GoogleFonts.shareTechMono(color: const Color(0xFF0099FF), fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'LONGITUDE',
                        style: GoogleFonts.shareTechMono(color: Colors.white54, fontSize: 10),
                      ),
                      Text(
                        lng.toStringAsFixed(6),
                        style: GoogleFonts.shareTechMono(color: const Color(0xFF0099FF), fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'ALTITUDE',
                        style: GoogleFonts.shareTechMono(color: Colors.white54, fontSize: 10),
                      ),
                      Text(
                        '${alt.toStringAsFixed(1)} m',
                        style: GoogleFonts.shareTechMono(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'SPEED',
                        style: GoogleFonts.shareTechMono(color: Colors.white54, fontSize: 10),
                      ),
                      Text(
                        displaySpeed.toStringAsFixed(1),
                        style: GoogleFonts.shareTechMono(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.copy, size: 14),
              label: Text('COPY COORDINATES', style: GoogleFonts.shareTechMono(fontSize: 12)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF00FFCC),
                side: const BorderSide(color: Color(0xFF00FFCC)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: "$lat, $lng"));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('COORDINATES COPIED TO CLIPBOARD'),
                    backgroundColor: Color(0xFF00FFCC),
                    duration: Duration(seconds: 1),
                  ),
                );
                HapticFeedback.lightImpact();
              },
            ),
          )
        ],
      ),
    );
  }
}
