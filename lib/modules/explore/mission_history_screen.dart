import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/services/mission_provider.dart';

class MissionHistoryScreen extends StatefulWidget {
  const MissionHistoryScreen({super.key});

  @override
  State<MissionHistoryScreen> createState() => _MissionHistoryScreenState();
}

class _MissionHistoryScreenState extends State<MissionHistoryScreen> {
  Future<List<File>> _getMissionFiles() async {
    final directory = await getApplicationDocumentsDirectory();
    final files = directory.listSync().whereType<File>().where((file) {
      return file.path.endsWith('.json');
    }).toList();

    // Sort descending by modified date
    files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    return files;
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        title: Text(
          'MISSION // GALLERY',
          style: GoogleFonts.shareTechMono(
            color: const Color(0xFF00FFCC),
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Consumer<MissionProvider>(
        builder: (context, provider, child) {
          return FutureBuilder<List<File>>(
            future: _getMissionFiles(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF00FFCC)),
                );
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Text(
                    'NO DATA ARCHIVES FOUND',
                    style: GoogleFonts.shareTechMono(
                      color: Colors.white54,
                      fontSize: 16,
                    ),
                  ),
                );
              }

              final files = snapshot.data!;
              return ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: files.length,
                itemBuilder: (context, index) {
                  final file = files[index];
                  final fileName = file.uri.pathSegments.last;
                  final isSynced = fileName.startsWith('SYNCED_');
                  final fileSize = _formatSize(file.lengthSync());
                  final lastMod = DateFormat('yyyy-MM-dd HH:mm').format(file.lastModifiedSync());
                  
                  final isCurrentlySyncing = provider.syncingStates[fileName] ?? false;

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF121212),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSynced ? const Color(0xFF00FF00).withOpacity(0.3) : const Color(0xFF0099FF).withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        if (isCurrentlySyncing)
                          const LinearProgressIndicator(
                            color: Color(0xFF00FFCC),
                            backgroundColor: Colors.transparent,
                            minHeight: 2,
                          ),
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: Icon(
                            Icons.insert_drive_file,
                            color: isSynced ? const Color(0xFF00FF00) : const Color(0xFF0099FF),
                            size: 32,
                          ),
                          title: Text(
                            fileName,
                            style: GoogleFonts.shareTechMono(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Row(
                              children: [
                                Text(
                                  lastMod,
                                  style: GoogleFonts.shareTechMono(
                                    color: Colors.white54,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white10,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    fileSize,
                                    style: GoogleFonts.shareTechMono(
                                      color: const Color(0xFFFFCC00),
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          trailing: IconButton(
                            icon: Icon(
                              isSynced ? Icons.cloud_done : Icons.cloud_upload,
                              color: isSynced ? const Color(0xFF00FF00) : Colors.white54,
                            ),
                            onPressed: isSynced || isCurrentlySyncing
                                ? null
                                : () async {
                                    await provider.uploadMission(file.path, fileName, context);
                                    // Trigger rebuild to show updated SYNCED prefix
                                    setState(() {});
                                  },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
