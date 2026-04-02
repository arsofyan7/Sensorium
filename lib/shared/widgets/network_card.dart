import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class NetworkCard extends StatefulWidget {
  const NetworkCard({super.key});

  @override
  State<NetworkCard> createState() => _NetworkCardState();
}

class _NetworkCardState extends State<NetworkCard> {
  final Connectivity _connectivity = Connectivity();
  final NetworkInfo _networkInfo = NetworkInfo();
  
  String _ip = '0.0.0.0';
  String _ssid = 'N/A';
  String _type = 'DISCONNECTED';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initNetwork();
  }

  Future<void> _initNetwork() async {
    final status = await _connectivity.checkConnectivity();
    _updateStatus(status);
  }

  Future<void> _updateStatus(List<ConnectivityResult> results) async {
    if (results.isEmpty || results.first == ConnectivityResult.none) {
      if (mounted) {
        setState(() {
          _type = 'OFFLINE';
          _isLoading = false;
        });
      }
      return;
    }

    final type = results.first;
    String? ip;
    String? ssid;

    if (type == ConnectivityResult.wifi) {
      // SSID requires Location permission on Android
      await Permission.locationWhenInUse.request();
      ip = await _networkInfo.getWifiIP();
      ssid = await _networkInfo.getWifiName();
    } else if (type == ConnectivityResult.mobile) {
      // IP for mobile is harder to get via network_info_plus on some platforms,
      // but let's try.
      ip = await _networkInfo.getWifiIP() ?? 'CELL_DATAPLANE';
      ssid = 'GSM_CARRIER';
    }

    if (mounted) {
      setState(() {
        _ip = ip ?? '127.0.0.1';
        _ssid = ssid ?? 'HIDDEN_NET';
        _type = type.name.toUpperCase();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = const Color(0xFF00FFCC);
    final bool isOnline = _type != 'OFFLINE' && _type != 'DISCONNECTED';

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
                   Icon(Icons.settings_ethernet, color: accentColor, size: 20),
                   const SizedBox(width: 8),
                   Text(
                     'IP // COMMANDER',
                     style: GoogleFonts.shareTechMono(color: Colors.white, fontWeight: FontWeight.bold),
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
                  _type,
                  style: GoogleFonts.shareTechMono(color: accentColor, fontSize: 10, fontWeight: FontWeight.bold),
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
                        _ip,
                        style: GoogleFonts.shareTechMono(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'HOST_IPV4_ADDRESS',
                        style: GoogleFonts.shareTechMono(color: Colors.white54, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildNetworkRow('SSID', _ssid, Colors.white),
                      _buildNetworkRow('STATUS', isOnline ? 'LINK_UP' : 'NULL', isOnline ? accentColor : Colors.red),
                      _buildNetworkRow('GATEWAY', '192.168.1.1', Colors.white24),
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

  Widget _buildNetworkRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.shareTechMono(color: Colors.white24, fontSize: 10)),
          Text(value, style: GoogleFonts.shareTechMono(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
