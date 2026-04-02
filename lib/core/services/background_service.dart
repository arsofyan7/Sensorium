import 'dart:async';
import 'dart:ui';
import 'package:flutter/widgets.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class GhostModeService {
  static const String notificationChannelId = 'sensorium_ghost_mode';
  static const int notificationId = 888;

  static Future<void> initializeService() async {
    final service = FlutterBackgroundService();

    // Configure notification channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      notificationChannelId,
      'GHOST MODE SERVICE',
      description: 'Aktif saat perekaman misi di background.',
      importance: Importance.low,
    );

    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: notificationChannelId,
        initialNotificationTitle: 'GHOST MODE ACTIVE',
        initialNotificationContent: 'Initializing tactical link...',
        foregroundServiceNotificationId: notificationId,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );
  }

  @pragma('vm:entry-point')
  static Future<bool> onIosBackground(ServiceInstance service) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    return true;
  }

  @pragma('vm:entry-point')
  static void onStart(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();

    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    if (service is AndroidServiceInstance) {
      service.on('setAsForeground').listen((event) {
        service.setAsForegroundService();
      });

      service.on('setAsBackground').listen((event) {
        service.setAsBackgroundService();
      });
    }

    service.on('stopService').listen((event) {
      service.stopSelf();
    });

    // Listen for data updates from main isolate
    service.on('update').listen((event) {
      if (service is AndroidServiceInstance) {
        if (event != null) {
          final String title = event['title'] ?? 'MISSION ACTIVE';
          final String content = event['content'] ?? 'Recording telemetry...';

          flutterLocalNotificationsPlugin.show(
            notificationId,
            '[GHOST MODE] $title',
            content,
            const NotificationDetails(
              android: AndroidNotificationDetails(
                notificationChannelId,
                'GHOST MODE SERVICE',
                icon: 'ic_bg_service_small', // Make sure to add this icon or use default
                ongoing: true,
                importance: Importance.low,
                priority: Priority.low,
              ),
            ),
          );
        }
      }
    });

    // Basic loop to keep isolate alive and check status
    Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (service is AndroidServiceInstance) {
        if (!(await service.isForegroundService())) {
          return;
        }
      }

      // Logic here if we wanted to poll sensors directly in background, 
      // but usually we receive updates from main isolate for simplicity in Sensorium.
      service.invoke('ping', {'time': DateTime.now().toIso8601String()});
    });
  }
}
