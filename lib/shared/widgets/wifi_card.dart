import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class WiFiCard extends StatefulWidget {
  const WiFiCard({super.key});

  @override
  State<WiFiCard> createState() => _WiFiCardState();
}

class _WiFiCardState extends State<WiFiCard> {
  final Connectivity _connectivity = Connectivity();
  final NetworkInfo _networkInfo = NetworkInfo();
  String _networkName = 'OFFLINE';
  ConnectivityResult _connectionStatus = ConnectivityResult.none;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initConnectivity();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  Future<void> _initConnectivity() async {
    late List<ConnectivityResult> result;
    try {
      result = await _connectivity.checkConnectivity();
    } catch (e) {
      debugPrint('[WIFI] Connectivity failure: $e');
      return;
    }
    if (!mounted) return;
    _updateConnectionStatus(result);
  }

  Future<void> _updateConnectionStatus(List<ConnectivityResult> result) async {
    setState(() {
      _connectionStatus = result.first;
      _isLoading = false;
    });
    
    if (_connectionStatus == ConnectivityResult.wifi) {
      await _getWifiDetails();
    } else {
      setState(() {
        _networkName = _connectionStatus == ConnectivityResult.mobile ? 'CELLULAR' : 'OFFLINE';
      });
    }
  }

  Future<void> _getWifiDetails() async {
    // SSID requires Location permission on Android 10+
    final status = await Permission.locationWhenInUse.request();
    if (status.isGranted) {
      final name = await _networkInfo.getWifiName();
      if (!mounted) return;
      setState(() {
        _networkName = name ?? 'WIFI (HIDDEN)';
      });
    } else {
      if (!mounted) return;
      setState(() {
        _networkName = 'WIFI (NO PERM)';
      });
    }
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isOnline = _connectionStatus != ConnectivityResult.none;
    final color = isOnline ? const Color(0xFF00FFCC) : Colors.redAccent;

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
                   Icon(isOnline ? Icons.signal_wifi_4_bar : Icons.signal_wifi_off, color: color, size: 20),
                   const SizedBox(width: 8),
                   Text(
                     'SIGNAL // ANALYZER',
                     style: GoogleFonts.shareTechMono(color: Colors.white, fontWeight: FontWeight.bold),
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
                  isOnline ? 'STABLE' : 'DROPPED',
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
                         _connectionStatus == ConnectivityResult.wifi ? Icons.wifi : (_connectionStatus == ConnectivityResult.mobile ? Icons.cell_tower : Icons.cloud_off),
                         size: 56,
                         color: color,
                       ),
                       const SizedBox(height: 12),
                       FittedBox(
                         child: Text(
                           _networkName,
                           style: GoogleFonts.shareTechMono(color: color, fontSize: 18, fontWeight: FontWeight.bold),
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
                      _buildSignalRow('BANDWIDTH', isOnline ? 'LINK_UP' : 'NULL', color),
                      _buildSignalRow('PROTOCOL', _connectionStatus.name.toUpperCase(), Colors.white),
                      _buildSignalRow('ENC', 'SECURED', const Color(0xFF0099FF)),
                      _buildSignalRow('STATUS', isOnline ? 'SECURED' : 'BROKEN_LINK', isOnline ? const Color(0xFF00FFCC) : Colors.red),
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

  Widget _buildSignalRow(String label, String value, Color valueColor) {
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
