import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../../core/services/hardware_service.dart';
import '../../core/services/sensor_service.dart';
import '../../core/services/dashboard_provider.dart';

class Module {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final String category;
  final Color accentColor;

  const Module({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.category,
    required this.accentColor,
  });
}

const List<Module> availableModules = [
  // ⚡ KINETICS
  Module(
    id: 'vibration',
    title: 'VIBRATION // SEISMIC',
    description: 'Menggunakan Accelerometer untuk mengukur getaran mekanik dan g-force pada 3 sumbu (XYZ).',
    icon: Icons.vibration,
    category: '⚡ KINETICS',
    accentColor: Color(0xFFFF3131),
  ),
  Module(
    id: 'horizon',
    title: 'GYRO // ORIENTATION',
    description: 'Mengukur kecepatan sudut posisi perangkat di ruang 3D, dikalibrasikan sebagai instrumen navigasi.',
    icon: Icons.screen_rotation,
    category: '⚡ KINETICS',
    accentColor: Color(0xFFFF3131),
  ),
  Module(
    id: 'magneto',
    title: 'MAGNETOMETRY SCAN',
    description: 'Mendeteksi dan mengukur anomali medan elektromagnetik dan kepadatan logam terdekat (µT).',
    icon: Icons.radar,
    category: '⚡ KINETICS',
    accentColor: Color(0xFFFF3131),
  ),

  // 🌦️ AMBIENT
  Module(
    id: 'acoustic',
    title: 'SONIC ANALYZER',
    description: 'Mengukur level tekanan suara (dB) dan deteksi kebisingan lingkungan via mikrofon.',
    icon: Icons.graphic_eq,
    category: '🌦️ AMBIENT',
    accentColor: Color(0xFF00D1FF),
  ),
  Module(
    id: 'lux',
    title: 'PHOTOMETRY SCAN',
    description: 'Mengukur intensitas cahaya (Lux) secara real-time menggunakan sensor ambient light.',
    icon: Icons.lightbulb_outline,
    category: '🌦️ AMBIENT',
    accentColor: Color(0xFF00D1FF),
  ),
  Module(
    id: 'baro',
    title: 'BARO // PRESSURE',
    description: 'Mendeteksi tekanan atmosfer (hPa) dan estimasi perubahan cuaca lokal.',
    icon: Icons.speed,
    category: '🌦️ AMBIENT',
    accentColor: Color(0xFF00D1FF),
  ),

  // 🛰️ NAVIGATION
  Module(
    id: 'geo',
    title: 'GEO-COORD SCAN',
    description: 'Pelacakan koordinat GPS mutlak, altitudo, dan kecepatan pergerakan secara real-time.',
    icon: Icons.public,
    category: '🛰️ NAVIGATION',
    accentColor: Color(0xFF50C878),
  ),
  Module(
    id: 'compass',
    title: 'TACTICAL COMPASS',
    description: 'Navigasi arah mata angin presisi menggunakan sensor Magnetometer & Accelerometer.',
    icon: Icons.explore,
    category: '🛰️ NAVIGATION',
    accentColor: Color(0xFF50C878),
  ),
  Module(
    id: 'pedometer',
    title: 'STEALTH TRACKER',
    description: 'Menghitung langkah kaki secara hardware-level untuk navigasi indoor.',
    icon: Icons.directions_walk,
    category: '🛰️ NAVIGATION',
    accentColor: Color(0xFF50C878),
  ),

  // 📡 INFRA
  Module(
    id: 'battery',
    title: 'POWER MONITOR',
    description: 'Audit kesehatan baterai, voltase, suhu, dan arus pengisian real-time.',
    icon: Icons.battery_std,
    category: '📡 INFRA',
    accentColor: Color(0xFFBF00FF),
  ),
  Module(
    id: 'wifi',
    title: 'SIGNAL ANALYZER',
    description: 'Memantau kekuatan sinyal WiFi & Seluler (dBm) untuk audit konektivitas.',
    icon: Icons.wifi,
    category: '📡 INFRA',
    accentColor: Color(0xFFBF00FF),
  ),
  Module(
    id: 'storage',
    title: 'DATA AUDIT',
    description: 'Monitor kapasitas penyimpanan dan kesehatan sistem file untuk log misi.',
    icon: Icons.storage,
    category: '📡 INFRA',
    accentColor: Color(0xFFBF00FF),
  ),
  Module(
    id: 'network',
    title: 'IP COMMANDER',
    description: 'Audit parameter jaringan (IP, MAC, Gateway) untuk pemindaian konektivitas lokal.',
    icon: Icons.settings_ethernet,
    category: '📡 INFRA',
    accentColor: Color(0xFFBF00FF),
  ),

  // 📏 MEASURES
  Module(
    id: 'inclinometer',
    title: 'PRECISION LEVEL',
    description: 'Waterpas digital 3-axis untuk memastikan kerataan permukaan secara absolut.',
    icon: Icons.architecture,
    category: '📏 MEASURES',
    accentColor: Color(0xFFFFD300),
  ),
  Module(
    id: 'protractor',
    title: 'PROTRACTOR // ANGLE',
    description: 'Alat ukur sudut kemiringan dan rotasi untuk kebutuhan teknis & konstruksi.',
    icon: Icons.architecture,
    category: '📏 MEASURES',
    accentColor: Color(0xFFFFD300),
  ),
  Module(
    id: 'proximity',
    title: 'OBJECT RADAR',
    description: 'Deteksi jarak objek fisik di depan perangkat untuk keamanan atau penghitung otomatis.',
    icon: Icons.radar,
    category: '📏 MEASURES',
    accentColor: Color(0xFFFFD300),
  ),
];

class ModuleLibraryScreen extends StatelessWidget {
  const ModuleLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          'MODULE // LIBRARY',
          style: GoogleFonts.shareTechMono(color: const Color(0xFF00FFCC), letterSpacing: 2),
        ),
      ),
      body: Consumer2<HardwareService, DashboardProvider>(
        builder: (context, hardware, dashboard, child) {
          if (hardware.isChecking) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF00FFCC)));
          }

          // Grouping logic
          final Map<String, List<Module>> groupedModules = {};
          for (var module in availableModules) {
            groupedModules.putIfAbsent(module.category, () => []).add(module);
          }

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    groupedModules.entries.expand((entry) {
                      final categoryName = entry.key;
                      final modules = entry.value;
                      final categoryColor = modules.first.accentColor;

                      return [
                        // Category Header
                        Padding(
                          padding: const EdgeInsets.only(top: 24.0, bottom: 12.0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              border: Border(left: BorderSide(color: categoryColor, width: 4)),
                              gradient: LinearGradient(
                                colors: [categoryColor.withOpacity(0.15), Colors.transparent],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                            child: Text(
                              categoryName,
                              style: GoogleFonts.shareTechMono(
                                color: categoryColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                        ),
                        // Category Items
                        ...modules.map((module) {
                          final isReady = hardware.sensorStatus[module.id] ?? false;
                          final isActive = dashboard.activeWidgets.contains(module.id);
                          
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: _ModuleCard(
                              module: module,
                              isReady: isReady,
                              isActive: isActive,
                            ),
                          );
                        }),
                      ];
                    }).toList(),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final Module module;
  final bool isReady;
  final bool isActive;

  const _ModuleCard({
    required this.module,
    required this.isReady,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusText;

    if (isActive) {
      statusColor = const Color(0xFF0099FF);
      statusText = 'ACTIVE';
    } else if (isReady) {
      statusColor = const Color(0xFF00FF00);
      statusText = 'READY';
    } else {
      statusColor = Colors.grey;
      statusText = 'N/A';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.3)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1A1A1A),
            const Color(0xFF0F0F0F),
          ],
        ),
        boxShadow: isActive
            ? [BoxShadow(color: statusColor.withOpacity(0.1), blurRadius: 10)]
            : null,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Category Vertical Accent
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: module.accentColor.withOpacity(0.8),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(module.icon, color: module.accentColor, size: 18),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  module.title,
                                  style: GoogleFonts.shareTechMono(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: statusColor.withOpacity(0.3)),
                          ),
                          child: Text(
                            statusText,
                            style: GoogleFonts.shareTechMono(
                              color: statusColor,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      module.description,
                      style: GoogleFonts.shareTechMono(
                        color: Colors.white60, 
                        fontSize: 11,
                        height: 1.3,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _buildActionButton(context),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context) {
    if (isActive) {
      return OutlinedButton.icon(
        icon: const Icon(Icons.remove_circle_outline, size: 16),
        label: const Text('REMOVE'),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFFF3333),
          side: const BorderSide(color: Color(0xFFFF3333)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        onPressed: () {
          context.read<DashboardProvider>().removeWidget(module.id);
          HapticFeedback.lightImpact();
        },
      );
    } 
    
    if (isReady) {
      return ElevatedButton.icon(
        icon: const Icon(Icons.add_box, size: 16),
        label: const Text('ADD TO EXPLORE'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00FF00).withOpacity(0.2),
          foregroundColor: const Color(0xFF00FF00),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        onPressed: () {
          context.read<DashboardProvider>().addWidget(module.id);
          HapticFeedback.heavyImpact();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${module.title} injected into Exploration array.'),
              backgroundColor: const Color(0xFF00FF00),
              duration: const Duration(seconds: 1),
            ),
          );
        },
      );
    } 
    
    // N/A State -> Enable Mocking Override
    return ElevatedButton.icon(
      icon: const Icon(Icons.bug_report, size: 16),
      label: const Text('MOCK DATA'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.amber.withOpacity(0.2),
        foregroundColor: Colors.amber,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      onPressed: () {
        context.read<SensorService>().enableMockData(module.id);
        context.read<DashboardProvider>().addWidget(module.id); // Also auto-add to explore
        HapticFeedback.heavyImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('SINE-WAVE SIMULATION OVERRIDE ENGAGED for ${module.id}'),
            backgroundColor: Colors.amber,
            duration: const Duration(seconds: 2),
          ),
        );
      },
    );
  }
}
