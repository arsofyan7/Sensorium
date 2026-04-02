import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:intl/intl.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'sensor_service.dart';
import 'api_service.dart';

class MissionProvider extends ChangeNotifier {
  final SensorService _sensorService;
  final ApiService _apiService;
  
  bool _isRecording = false;
  bool _isGhostModeEnabled = false;
  List<Map<String, dynamic>> _tempBuffer = [];
  Timer? _pollingTimer;
  DateTime? _missionStartTime;
  String? _currentMissionCategory;

  // New Sensor Instances for Snapshotting
  final Battery _battery = Battery();
  double _lastPressure = 0.0;
  int _lastBatteryLevel = 0;
  StreamSubscription<BarometerEvent>? _pressureSub;

  // Telemetry trackers
  double _maxAccel = 0.0;
  double _minAccel = double.infinity;
  double get peakToPeakAccel => _isRecording ? (_maxAccel == 0.0 && _minAccel == double.infinity ? 0.0 : _maxAccel - _minAccel) : 0.0;

  // Track uploading states: {filename: isSyncing}
  final Map<String, bool> syncingStates = {};

  MissionProvider(this._sensorService, this._apiService);

  bool get isRecording => _isRecording;
  bool get isGhostModeEnabled => _isGhostModeEnabled;

  void toggleGhostMode(bool value) {
    _isGhostModeEnabled = value;
    notifyListeners();
  }

  void startMission({String category = 'GENERAL'}) {
    if (_isRecording) return;
    
    _isRecording = true;
    _currentMissionCategory = category.toUpperCase();
    _tempBuffer.clear();
    _maxAccel = 0.0;
    _minAccel = double.infinity;
    _missionStartTime = DateTime.now();
    
    // Start pressure listener for caching during mission
    _pressureSub = barometerEventStream().listen((p) => _lastPressure = p.pressure);

    notifyListeners();

    if (_isGhostModeEnabled) {
      FlutterBackgroundService().startService();
    }

    _pollingTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      _captureSnapshot();
    });
  }

  void stopMission(BuildContext context) async {
    if (!_isRecording) return;

    _isRecording = false;
    _pollingTimer?.cancel();
    _pressureSub?.cancel();
    
    if (_isGhostModeEnabled) {
      FlutterBackgroundService().invoke('stopService');
    }
    
    notifyListeners();

    final endTime = DateTime.now();
    await _saveLogAsCSV(context, endTime);
  }

  void _captureSnapshot() async {
    final accelHistory = _sensorService.accelHistory;
    final gyroHistory = _sensorService.gyroHistory;
    final magHistory = _sensorService.magHistory;

    final accel = accelHistory.isNotEmpty ? accelHistory.last : null;
    final gyro = gyroHistory.isNotEmpty ? gyroHistory.last : null;
    final mag = magHistory.isNotEmpty ? magHistory.last : null;

    if (accel != null) {
      if (accel.magnitude > _maxAccel) _maxAccel = accel.magnitude;
      if (accel.magnitude < _minAccel) _minAccel = accel.magnitude;
      notifyListeners(); // Update peak-to-peak UI dynamically
    }

    final snapshot = {
      'timestamp': DateTime.now().toIso8601String(),
      'accelerometer': {
        'x': accel?.x ?? 0.0,
        'y': accel?.y ?? 0.0,
        'z': accel?.z ?? 0.0,
        'magnitude': accel?.magnitude ?? 0.0,
      },
      'gyroscope': {
        'x': gyro?.x ?? 0.0,
        'y': gyro?.y ?? 0.0,
        'z': gyro?.z ?? 0.0,
        'magnitude': gyro?.magnitude ?? 0.0,
      },
      'magnetometer': {
        'x': mag?.x ?? 0.0,
        'y': mag?.y ?? 0.0,
        'z': mag?.z ?? 0.0,
        'magnitude': mag?.magnitude ?? 0.0,
      },
      'environment': {
        'pressure_hpa': _lastPressure,
        'battery_level': _lastBatteryLevel,
      }
    };

    // Update battery level in background
    _battery.batteryLevel.then((level) => _lastBatteryLevel = level);

    if (_isGhostModeEnabled && _tempBuffer.isNotEmpty) {
      final latest = _tempBuffer.last;
      final accelMag = latest['accelerometer']['magnitude'].toStringAsFixed(2);
      final lux = _lastPressure > 0 ? _lastPressure.toStringAsFixed(1) : "N/A";
      
      FlutterBackgroundService().invoke('update', {
        'title': 'RECORDING: $_currentMissionCategory',
        'content': 'Accel: $accelMag | Lux: $lux | Buff: ${_tempBuffer.length}',
      });
    }

    _tempBuffer.add(snapshot);
  }

  Future<void> _saveLogAsCSV(BuildContext context, DateTime endTime) async {
    final dateStr = DateFormat('yyyyMMdd').format(_missionStartTime!);
    final timeStr = DateFormat('HHmm').format(_missionStartTime!);
    final fileName = 'SNSR_${_currentMissionCategory}_${dateStr}_${timeStr}.csv';

    final StringBuffer csvContent = StringBuffer();
    // Headers
    csvContent.writeln('timestamp,accel_x,accel_y,accel_z,accel_mag,gyro_x,gyro_y,gyro_z,mag_x,mag_y,mag_z,pressure_hpa,battery');

    for (var row in _tempBuffer) {
      csvContent.writeln([
        row['timestamp'],
        row['accelerometer']['x'],
        row['accelerometer']['y'],
        row['accelerometer']['z'],
        row['accelerometer']['magnitude'],
        row['gyroscope']['x'],
        row['gyroscope']['y'],
        row['gyroscope']['z'],
        row['magnetometer']['x'],
        row['magnetometer']['y'],
        row['magnetometer']['z'],
        row['environment']['pressure_hpa'],
        row['environment']['battery_level'],
      ].join(','));
    }

    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(csvContent.toString());

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Mission Saved as CSV: $fileName'),
            backgroundColor: const Color(0xFF00FFCC),
          ),
        );
      }
    } catch (e) {
      debugPrint("Error saving mission CSV: $e");
    }
  }

  Future<void> uploadMission(String filePath, String fileName, BuildContext context) async {
    syncingStates[fileName] = true;
    notifyListeners();

    try {
      final file = File(filePath);
      
      // FormData construct for CSV upload
      final formData = FormData.fromMap({
        'mission_name': fileName.replaceAll('.csv', ''),
        'category': fileName.split('_')[1], 
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
      });

      // Execute Dio Post 
      final response = await _apiService.client.post('/missions', data: formData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Validation success -> Rename local file to mark as Synced
        final directory = await getApplicationDocumentsDirectory();
        if (!fileName.startsWith('SYNCED_')) {
          final newPath = '${directory.path}/SYNCED_$fileName';
          await file.rename(newPath);
        }

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Uplink Success: CSV secured in HQ.'),
              backgroundColor: Color(0xFF00FF00),
            ),
          );
        }
      }
    } on DioException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Uplink Failed. Check network uplink.'),
            backgroundColor: const Color(0xFFFF3333),
          ),
        );
      }
      debugPrint('Sync Failed DioError: ${e.message}');
    } catch (e) {
      debugPrint('Sync Error: $e');
    } finally {
      syncingStates[fileName] = false;
      notifyListeners();
    }
  }
}
