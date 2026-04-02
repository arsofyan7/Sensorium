import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:disk_space_plus/disk_space_plus.dart';

class StorageCard extends StatefulWidget {
  const StorageCard({super.key});

  @override
  State<StorageCard> createState() => _StorageCardState();
}

class _StorageCardState extends State<StorageCard> {
  double _total = 0.0;
  double _free = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStorage();
  }

  Future<void> _loadStorage() async {
    try {
      final diskSpacePlus = DiskSpacePlus();
      final total = await diskSpacePlus.getTotalDiskSpace;
      final free = await diskSpacePlus.getFreeDiskSpace;
      if (mounted) {
        setState(() {
          _total = total ?? 0.0;
          _free = free ?? 0.0;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('[STORAGE] Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final used = _total - _free;
    final usedPercentage = _total > 0 ? (used / _total) : 0.0;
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
                   Icon(Icons.storage, color: accentColor, size: 20),
                   const SizedBox(width: 8),
                   Text(
                     'DATA // AUDIT',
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
                  'HEALTH: OK',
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
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 70,
                          height: 70,
                          child: CircularProgressIndicator(
                            value: usedPercentage,
                            strokeWidth: 6,
                            backgroundColor: Colors.white10,
                            color: accentColor,
                          ),
                        ),
                        Text(
                          '${(usedPercentage * 100).toInt()}%',
                          style: GoogleFonts.shareTechMono(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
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
                      _buildStorageRow('TOTAL', '${(_total / 1024).toStringAsFixed(1)} GB', Colors.white),
                      _buildStorageRow('FREE', '${(_free / 1024).toStringAsFixed(1)} GB', accentColor),
                      _buildStorageRow('USED', '${(used / 1024).toStringAsFixed(1)} GB', Colors.orange),
                      const SizedBox(height: 8),
                      Text(
                        'FILE_SYSTEM: EXT4_XF',
                        style: GoogleFonts.shareTechMono(color: Colors.white24, fontSize: 9),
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

  Widget _buildStorageRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.shareTechMono(color: Colors.white54, fontSize: 10)),
          Text(value, style: GoogleFonts.shareTechMono(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
