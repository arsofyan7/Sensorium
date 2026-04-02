import 'dart:async';
import 'dart:math' as math;
import 'package:sensors_plus/sensors_plus.dart';
import 'package:flutter/foundation.dart';

class SensorReading {
  final double rawX;
  final double rawY;
  final double rawZ;
  
  final double x;
  final double y;
  final double z;
  
  final double magnitude;
  final DateTime timestamp;
  
  // Advanced Telemetry
  final bool isStable;
  final double pitch;
  final double roll;

  SensorReading({
    required this.rawX,
    required this.rawY,
    required this.rawZ,
    required this.x,
    required this.y,
    required this.z,
    required this.magnitude,
    required this.timestamp,
    this.isStable = true,
    this.pitch = 0.0,
    this.roll = 0.0,
  });

  factory SensorReading.fromValues({
    required double rx, required double ry, required double rz,
    required double fx, required double fy, required double fz,
    bool isStable = true,
    double pitch = 0.0,
    double roll = 0.0,
  }) {
    return SensorReading(
      rawX: rx, rawY: ry, rawZ: rz,
      x: fx, y: fy, z: fz,
      magnitude: math.sqrt(fx * fx + fy * fy + fz * fz),
      timestamp: DateTime.now(),
      isStable: isStable,
      pitch: pitch,
      roll: roll,
    );
  }

  SensorReading operator -(SensorReading other) {
    return SensorReading(
      rawX: rawX, rawY: rawY, rawZ: rawZ,
      x: x - other.x,
      y: y - other.y,
      z: z - other.z,
      magnitude: math.sqrt(math.pow(x - other.x, 2) + math.pow(y - other.y, 2) + math.pow(z - other.z, 2)),
      timestamp: timestamp,
      isStable: isStable,
      pitch: pitch,
      roll: roll,
    );
  }
}

class SensorService {
  final _accelController = StreamController<SensorReading>.broadcast();
  final _gyroController = StreamController<SensorReading>.broadcast();
  final _magController = StreamController<SensorReading>.broadcast();

  Stream<SensorReading> get accelerometers => _accelController.stream;
  Stream<SensorReading> get gyroscopes => _gyroController.stream;
  Stream<SensorReading> get magnetometers => _magController.stream;

  SensorReading? _accelOffset;
  SensorReading? _gyroOffset;
  SensorReading? _magOffset;

  SensorReading? _fAccel;
  SensorReading? _fGyro;
  SensorReading? _fMag;
  
  double _alpha = 0.1; // Filter smoothness (0.0 to 1.0)
  
  // Storage for UI Dispatcher
  SensorReading? _uiAccel;
  SensorReading? _uiGyro;
  SensorReading? _uiMag;
  Timer? _uiDispatcher;

  final double _accelThreshold = 2.0; 
  final double _gyroThreshold = 1.0;  
  final double _magThreshold = 50.0; // Huge EMF spike

  final List<SensorReading> _accelHistory = [];
  final List<SensorReading> _gyroHistory = [];
  final List<SensorReading> _magHistory = [];

  double globalMaxMag = 0.0; // Max Strength Tracker

  List<SensorReading> get accelHistory => List.unmodifiable(_accelHistory);
  List<SensorReading> get gyroHistory => List.unmodifiable(_gyroHistory);
  List<SensorReading> get magHistory => List.unmodifiable(_magHistory);

  StreamSubscription? _accelSub;
  StreamSubscription? _gyroSub;
  StreamSubscription? _magSub;

  // Gyro Integration (Artificial Horizon Data)
  double gyroPitch = 0.0;
  double gyroRoll = 0.0;
  double gyroYaw = 0.0;
  DateTime? _lastGyroTime;

  // Mocking Infrastructure
  final Map<String, bool> isMocked = {
    'vibration': false,
    'horizon': false,
    'magneto': false,
    'compass': false,
    'protractor': false,
  };

  SensorService() {
    _init();
  }

  void setAlpha(double value) {
    _alpha = value.clamp(0.01, 1.0);
  }

  void enableMockData(String id) {
    if (isMocked.containsKey(id)) {
      isMocked[id] = true;
      debugPrint('[SENSOR_SVC] Mock Sine-Wave Data Activated for: $id');
    }
  }

  SensorReading _applyLPF(double rx, double ry, double rz, SensorReading? previous, double threshold, {bool isAccel = false}) {
    if (previous == null) {
       return SensorReading.fromValues(
         rx: rx, ry: ry, rz: rz, 
         fx: rx, fy: ry, fz: rz,
       );
    }
    
    // Low-Pass Filter (EMA)
    double fx = (rx * _alpha) + (previous.x * (1 - _alpha));
    double fy = (ry * _alpha) + (previous.y * (1 - _alpha));
    double fz = (rz * _alpha) + (previous.z * (1 - _alpha));

    double currentMag = math.sqrt(fx*fx + fy*fy + fz*fz);
    double delta = (currentMag - previous.magnitude).abs();
    bool stable = delta < threshold;

    // Advanced Pitch and Roll if Accelerometer
    double pitch = 0.0;
    double roll = 0.0;
    if (isAccel) {
      // Calculate from filtered gravity vector
      pitch = math.atan2(fy, math.sqrt(fx*fx + fz*fz)) * 180 / math.pi;
      roll = math.atan2(-fx, fz) * 180 / math.pi;
    }

    return SensorReading.fromValues(
      rx: rx, ry: ry, rz: rz,
      fx: fx, fy: fy, fz: fz,
      isStable: stable,
      pitch: pitch,
      roll: roll,
    );
  }

  void _init() {
    // 1. FASTEST SAMPLING POLLING
    _accelSub = accelerometerEventStream().listen((event) {
      _fAccel = _applyLPF(event.x, event.y, event.z, _fAccel, _accelThreshold, isAccel: true);
      _uiAccel = _accelOffset != null ? _fAccel! - _accelOffset! : _fAccel!;
      
      _accelHistory.add(_uiAccel!);
      if (_accelHistory.length > 50) _accelHistory.removeAt(0);
    });

    _gyroSub = gyroscopeEventStream().listen((event) {
      _fGyro = _applyLPF(event.x, event.y, event.z, _fGyro, _gyroThreshold);
      
      // Calculate Integrated Rotation
      final now = DateTime.now();
      if (_lastGyroTime != null) {
        final dt = now.difference(_lastGyroTime!).inMilliseconds / 1000.0; // seconds
        gyroPitch += event.x * dt * 180 / math.pi;
        gyroRoll += event.y * dt * 180 / math.pi;
        gyroYaw += event.z * dt * 180 / math.pi;
      }
      _lastGyroTime = now;

      _uiGyro = SensorReading.fromValues(
        rx: event.x, ry: event.y, rz: event.z,
        fx: _fGyro!.x, fy: _fGyro!.y, fz: _fGyro!.z,
        pitch: gyroPitch, roll: gyroRoll, isStable: _fGyro!.isStable
      );
      
      if (_gyroOffset != null) {
         // rudimentary subtraction
         _uiGyro = _uiGyro! - _gyroOffset!;
      }

      _gyroHistory.add(_uiGyro!);
      if (_gyroHistory.length > 50) _gyroHistory.removeAt(0);
    });

    _magSub = magnetometerEventStream().listen((event) {
      _fMag = _applyLPF(event.x, event.y, event.z, _fMag, _magThreshold);
      _uiMag = _magOffset != null ? _fMag! - _magOffset! : _fMag!;
      
      if (_uiMag!.magnitude > globalMaxMag) {
         globalMaxMag = _uiMag!.magnitude;
      }

      _magHistory.add(_uiMag!);
      if (_magHistory.length > 50) _magHistory.removeAt(0);
    });

    // 2. UI THROTTLING DISPATCHER (40ms = ~25 FPS)
    _uiDispatcher = Timer.periodic(const Duration(milliseconds: 40), (_) {
      final double t = DateTime.now().millisecondsSinceEpoch / 500.0; // Time scalar for smooth sine

      if (isMocked['vibration'] == true) {
        _uiAccel = SensorReading.fromValues(
          rx: math.sin(t * 2) * 2, ry: math.cos(t * 3), rz: 9.81,
          fx: math.sin(t * 2) * 2, fy: math.cos(t * 3), fz: 9.81,
          pitch: math.sin(t) * 15, roll: math.cos(t) * 15,
          isStable: false,
        );
        _accelHistory.add(_uiAccel!);
        if (_accelHistory.length > 50) _accelHistory.removeAt(0);
      }
      if (isMocked['horizon'] == true) {
        _uiGyro = SensorReading.fromValues(
          rx: math.cos(t) * 0.5, ry: math.sin(t) * 0.5, rz: 0,
          fx: math.cos(t) * 0.5, fy: math.sin(t) * 0.5, fz: 0,
          pitch: math.sin(t * 0.5) * 45, roll: math.cos(t * 0.5) * 45,
          isStable: false,
        );
        _gyroHistory.add(_uiGyro!);
        if (_gyroHistory.length > 50) _gyroHistory.removeAt(0);
      }
      if (isMocked['magneto'] == true) {
        double maxM = 120.0 + (math.sin(t * 4) * 80.0);
        _uiMag = SensorReading.fromValues(
          rx: 0, ry: 0, rz: maxM,
          fx: 0, fy: 0, fz: maxM,
          isStable: false,
        );
        if (_uiMag!.magnitude > globalMaxMag) globalMaxMag = _uiMag!.magnitude;
        _magHistory.add(_uiMag!);
        if (_magHistory.length > 50) _magHistory.removeAt(0);
      }

      if (_uiAccel != null) _accelController.add(_uiAccel!);
      if (_uiGyro != null) _gyroController.add(_uiGyro!);
      if (_uiMag != null) _magController.add(_uiMag!);
    });
  }

  void calibrate() {
    debugPrint('--- SENSOR CALIBRATION NOW ---');
    _accelOffset = _uiAccel;
    _gyroOffset = _uiGyro;
    _magOffset = _uiMag;
    
    // Reset integrated gyro
    gyroPitch = 0.0; 
    gyroRoll = 0.0; 
    gyroYaw = 0.0;
  }

  void dispose() {
    _uiDispatcher?.cancel();
    _accelSub?.cancel();
    _gyroSub?.cancel();
    _magSub?.cancel();
    _accelController.close();
    _gyroController.close();
    _magController.close();
  }
}
