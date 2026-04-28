// lib/services/notification_service.dart

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logger/logger.dart';
import '../core/constants/app_constants.dart';
import '../data/models/weather_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final Logger _logger = Logger();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  /// Initialize notifications
  Future<void> initialize() async {
    try {
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestSoundPermission: true,
        requestBadgePermission: true,
        requestAlertPermission: true,
      );

      const settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notificationsPlugin.initialize(settings);

      // Create notification channels
      await _createNotificationChannels();
      _logger.i('Notifications initialized');
    } catch (e) {
      _logger.e('Error initializing notifications: $e');
    }
  }

  /// Create notification channels for Android
  Future<void> _createNotificationChannels() async {
    try {
      const channels = [
        AndroidNotificationChannel(
          id: AppConstants.criticalAlertsChannel,
          name: 'Critical Weather Alerts',
          description: 'Severe weather warnings',
          importance: Importance.max,
          enableVibration: true,
          playSound: true,
        ),
        AndroidNotificationChannel(
          id: AppConstants.weatherUpdatesChannel,
          name: 'Weather Updates',
          description: 'Regular weather forecasts',
          importance: Importance.defaultImportance,
          playSound: true,
        ),
        AndroidNotificationChannel(
          id: AppConstants.informationalChannel,
          name: 'Informational',
          description: 'App information and tips',
          importance: Importance.low,
        ),
      ];

      for (final channel in channels) {
        await _notificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.createNotificationChannel(channel);
      }
    } catch (e) {
      _logger.e('Error creating notification channels: $e');
    }
  }

  /// Show critical weather alert
  Future<void> showCriticalAlert({
    required WeatherAlert alert,
  }) async {
    try {
      await _notificationsPlugin.show(
        alert.hashCode,
        alert.title,
        alert.description,
        NotificationDetails(
          android: AndroidNotificationDetails(
            AppConstants.criticalAlertsChannel,
            'Critical Weather Alerts',
            channelDescription: 'Severe weather warnings',
            importance: Importance.max,
            priority: Priority.high,
            enableVibration: true,
            playSound: true,
            styleInformation: BigTextStyleInformation(alert.description),
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
      _logger.d('Critical alert shown: ${alert.title}');
    } catch (e) {
      _logger.e('Error showing critical alert: $e');
    }
  }

  /// Show weather update notification
  Future<void> showWeatherUpdate({
    required String title,
    required String body,
  }) async {
    try {
      await _notificationsPlugin.show(
        DateTime.now().hashCode,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            AppConstants.weatherUpdatesChannel,
            'Weather Updates',
            channelDescription: 'Regular weather forecasts',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
          ),
        ),
      );
      _logger.d('Weather update shown: $title');
    } catch (e) {
      _logger.e('Error showing weather update: $e');
    }
  }

  /// Show informational notification
  Future<void> showInfo({
    required String title,
    required String body,
  }) async {
    try {
      await _notificationsPlugin.show(
        DateTime.now().hashCode,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            AppConstants.informationalChannel,
            'Informational',
            channelDescription: 'App information and tips',
            importance: Importance.low,
            priority: Priority.low,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: false,
            presentBadge: false,
          ),
        ),
      );
      _logger.d('Info notification shown: $title');
    } catch (e) {
      _logger.e('Error showing info notification: $e');
    }
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    try {
      await _notificationsPlugin.cancelAll();
      _logger.d('All notifications cancelled');
    } catch (e) {
      _logger.e('Error cancelling notifications: $e');
    }
  }

  /// Cancel specific notification
  Future<void> cancelNotification(int id) async {
    try {
      await _notificationsPlugin.cancel(id);
      _logger.d('Notification cancelled: $id');
    } catch (e) {
      _logger.e('Error cancelling notification: $e');
    }
  }
}
