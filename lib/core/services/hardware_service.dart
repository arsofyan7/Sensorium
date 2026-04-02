import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'sensor_service.dart';

class HardwareService extends ChangeNotifier {
  final SensorService _sensorService;

  final Map<String, bool> sensorStatus = {
    'vibration': false,  // Accelerometer mapped id
    'horizon': false,    // Gyroscope mapped id
    'magneto': false,    // Magnetometer mapped id
    'acoustic': true,    // Assumed true (Microphone ubiquitous)
    'geo': true,         // Assumed true (GPS ubiquitous)
    'lux': false,        // Ambient Light
    'baro': false,       // Barometer
    'battery': true,     // Always true
    'wifi': true,        // Always true
    'inclinometer': true, // Virtual sensor from accel/gyro
    'compass': false,      // Tactical Compass
    'protractor': true,    // Angle instrument (virtual)
    'proximity': false,    // Object Radar
    'pedometer': false,    // Stealth Tracker
    'storage': true,       // Data Audit (always available)
    'network': true,       // IP Commander (always available)
  };

  bool _isChecking = true;
  bool get isChecking => _isChecking;

  HardwareService(this._sensorService) {
    checkSensorSupport();
  }

  Future<void> checkSensorSupport() async {
    _isChecking = true;
    notifyListeners();

    // Allow the background streams 2 seconds to warm up and fetch real physical values
    await Future.delayed(const Duration(seconds: 2));

    sensorStatus['vibration'] = _sensorService.accelHistory.isNotEmpty;
    sensorStatus['horizon'] = _sensorService.gyroHistory.isNotEmpty;
    sensorStatus['magneto'] = _sensorService.magHistory.isNotEmpty;

    // Acoustic & Geo rely on permissions handled inside their respective widgets,
    // assuming hardware capability exists natively.
    sensorStatus['acoustic'] = true;
    sensorStatus['geo'] = true;

    // Baro check using sensors_plus
    try {
      // Start a brief subscription to see if hardware delivers data
      final baroStream = barometerEventStream();
      final timer = Timer(const Duration(seconds: 1), () {});
      bool received = false;
      
      final sub = baroStream.listen((event) {
        received = true;
      });

      await Future.delayed(const Duration(milliseconds: 500));
      await sub.cancel();
      sensorStatus['baro'] = received;
    } catch (_) {
      sensorStatus['baro'] = false;
    }

    // Lux check (Ambient Light)
    sensorStatus['lux'] = true; 

    if (!sensorStatus['vibration']!) debugPrint('[HARDWARE_SVC] Accelerometer (Vibration) N/A.');
    if (!sensorStatus['horizon']!) debugPrint('[HARDWARE_SVC] Gyroscope (Horizon) N/A.');
    if (!sensorStatus['magneto']!) debugPrint('[HARDWARE_SVC] Magnetometer N/A.');
    if (!sensorStatus['baro']!) debugPrint('[HARDWARE_SVC] Barometer N/A.');

    // Compass and Protractor status mapping
    sensorStatus['compass'] = sensorStatus['magneto']!; // Requires Magnetometer
    sensorStatus['protractor'] = sensorStatus['vibration']!; // Requires Accelerometer
    
    // Proximity and Pedometer are checked via their respective cards usually,
    // but we can set them to true if we assume standard hardware presence
    // or we could add specific package-based checks here if necessary.
    sensorStatus['proximity'] = true; 
    sensorStatus['pedometer'] = true; 

    _isChecking = false;
    notifyListeners();
  }
}
