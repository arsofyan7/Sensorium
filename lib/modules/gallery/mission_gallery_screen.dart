import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_filex/open_filex.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/services/mission_provider.dart';

class MissionGalleryScreen extends StatefulWidget {
  const MissionGalleryScreen({super.key});

  @override
  State<MissionGalleryScreen> createState() => _MissionGalleryScreenState();
}

class _MissionGalleryScreenState extends State<MissionGalleryScreen> {
  List<FileSystemEntity> _files = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    setState(() => _isLoading = true);
    try {
      final directory = await getApplicationDocumentsDirectory();
      final allFiles = directory.listSync();
      
      // Filter for our CSV logs
      _files = allFiles.where((f) => f.path.endsWith('.csv') || f.path.contains('SNSR_')).toList();
      
      // Sort by newest first
      _files.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
    } catch (e) {
      debugPrint("Error loading gallery files: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _openFile(String path) async {
    final result = await OpenFilex.open(path);
    if (result.type != ResultType.done && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${result.message}"), backgroundColor: Colors.redAccent),
      );
    }
  }

  Future<void> _shareFile(String path, String name) async {
    await Share.shareXFiles([XFile(path)], text: 'Sensorium Mission Log: $name');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'MISSION // GALLERY',
          style: GoogleFonts.shareTechMono(
            color: const Color(0xFF00FFCC),
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF00FFCC)),
            onPressed: _loadFiles,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00FFCC)))
          : _files.isEmpty
              ? _buildEmptyState()
              : _buildFileList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.folder_open, size: 64, color: Colors.white10),
          const SizedBox(height: 16),
          Text(
            'NO MISSION LOGS DETECTED',
            style: GoogleFonts.shareTechMono(color: Colors.white24, fontSize: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildFileList() {
    return Consumer<MissionProvider>(
      builder: (context, mission, child) {
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _files.length,
          itemBuilder: (context, index) {
            final file = _files[index];
            final name = file.path.split('/').last;
            final stats = file.statSync();
            final date = DateFormat('yyyy-MM-dd HH:mm').format(stats.modified);
            final size = (stats.size / 1024).toStringAsFixed(1);
            final isSynced = name.startsWith('SYNCED_');
            final isSyncing = mission.syncingStates[name] ?? false;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF121212),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSynced 
                    ? const Color(0xFF00FFCC).withOpacity(0.3) 
                    : const Color(0xFF00FFCC).withOpacity(0.1)
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => _openFile(file.path),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: isSynced ? const Color(0xFF00FFCC).withOpacity(0.1) : const Color(0xFF1A1A1A),
                      child: Icon(
                        isSynced ? Icons.cloud_done : Icons.description, 
                        color: const Color(0xFF00FFCC),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      name.replaceAll('SYNCED_', ''),
                      style: GoogleFonts.shareTechMono(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Row(
                      children: [
                        if (isSynced)
                          const Padding(
                            padding: EdgeInsets.only(right: 6.0),
                            child: Icon(Icons.check_circle_outline, color: Color(0xFF00FFCC), size: 10),
                          ),
                        Text(
                          '$date | $size KB',
                          style: GoogleFonts.shareTechMono(color: Colors.white38, fontSize: 12),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isSyncing)
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF00FFCC)),
                          )
                        else if (!isSynced)
                          IconButton(
                            icon: const Icon(Icons.cloud_upload, color: Color(0xFF0099FF), size: 20),
                            onPressed: () => mission.uploadMission(file.path, name, context),
                            tooltip: 'SYNC TO HQ',
                          ),
                        IconButton(
                          icon: const Icon(Icons.share, color: Color(0xFF00FFCC), size: 18),
                          onPressed: () => _shareFile(file.path, name),
                          tooltip: 'SHARE VIA UPLINK',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
