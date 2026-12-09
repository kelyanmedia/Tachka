import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../firebase_options.dart';
import 'firebase_bootstrap.dart';
import 'push_notification_router.dart';

const androidNotificationChannelId = 'carpro_default';
const androidNotificationChannelName = 'CARPRO';
const androidNotificationIcon = '@drawable/ic_notification';
const androidNotificationAccentColor = Color(0xFFC09360);

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

    // Notification payloads are shown by the OS. Data-only needs a local show.
    if (message.notification != null) {
      if (kDebugMode) {
        debugPrint('FCM background notification: ${message.messageId}');
      }
      return;
    }

    final title = _readPayloadString(message.data, 'title') ??
        _readPayloadString(message.data, 'notification_title');
    final body = _readPayloadString(message.data, 'body') ??
        _readPayloadString(message.data, 'message') ??
        _readPayloadString(message.data, 'notification_body');

    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      if (kDebugMode) {
        debugPrint('FCM background data-only (no UI): ${message.messageId}');
      }
      return;
    }

    final plugin = FlutterLocalNotificationsPlugin();
    const androidSettings =
        AndroidInitializationSettings(androidNotificationIcon);
    await plugin.initialize(
      settings: const InitializationSettings(android: androidSettings),
    );

    const channel = AndroidNotificationChannel(
      androidNotificationChannelId,
      androidNotificationChannelName,
      description: 'Order updates and promotions',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );
    await plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    final androidDetails = AndroidNotificationDetails(
      androidNotificationChannelId,
      androidNotificationChannelName,
      channelDescription: 'Order updates and promotions',
      importance: Importance.high,
      priority: Priority.high,
      icon: androidNotificationIcon,
      color: androidNotificationAccentColor,
      playSound: true,
      enableVibration: true,
    );

    await plugin.show(
      id: message.messageId?.hashCode ??
          DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(android: androidDetails),
      payload: jsonEncode(message.data),
    );
  } catch (error, stackTrace) {
    await FirebaseBootstrap.recordError(error, stackTrace);
    if (kDebugMode) {
      debugPrint('FCM background handler error: $error');
      debugPrint('$stackTrace');
    }
  }
}

String? _readPayloadString(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

/// FCM + local notifications. All public methods are crash-safe.
class PushNotificationService {
  PushNotificationService._();

  static final PushNotificationService instance = PushNotificationService._();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  bool _listenersAttached = false;

  Future<void> initialize() async {
    if (_isInitialized || kIsWeb || !FirebaseBootstrap.isReady) {
      return;
    }

    try {
      await _initializeLocalNotifications();
      await _configureForegroundPresentation();
      await _createAndroidNotificationChannel();
      _listenForMessages();
      await _handleLaunchFromLocalNotification();
      _isInitialized = true;
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('PushNotificationService.initialize failed: $error');
        debugPrint('$stackTrace');
      }
    }
  }

  Future<String?> getToken() async {
    if (kIsWeb || !FirebaseBootstrap.isReady) {
      return null;
    }

    try {
      // iOS: FCM token is unavailable until APNs registration completes.
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        if (apnsToken == null || apnsToken.isEmpty) {
          if (kDebugMode) {
            debugPrint('FCM getToken skipped: APNs token not ready yet');
          }
          return null;
        }
      }
      return await FirebaseMessaging.instance.getToken();
    } catch (error) {
      if (kDebugMode) {
        debugPrint('FCM getToken failed: $error');
      }
      return null;
    }
  }

  /// Retries because iOS often returns null until APNs finishes.
  Future<String?> getTokenWithRetry({
    int attempts = 12,
    Duration delay = const Duration(seconds: 2),
  }) async {
    for (var i = 0; i < attempts; i++) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        return token;
      }
      if (kDebugMode && i == 0) {
        debugPrint('FCM token not ready, retrying (iOS APNs)...');
      }
      if (i < attempts - 1) {
        await Future<void>.delayed(delay);
      }
    }
    return null;
  }

  Stream<String> get onTokenRefresh {
    if (!FirebaseBootstrap.isReady) {
      return const Stream<String>.empty();
    }
    return FirebaseMessaging.instance.onTokenRefresh;
  }

  Future<AuthorizationStatus?> getAuthorizationStatus() async {
    if (kIsWeb || !FirebaseBootstrap.isReady) {
      return null;
    }
    try {
      final settings =
          await FirebaseMessaging.instance.getNotificationSettings();
      return settings.authorizationStatus;
    } catch (error) {
      if (kDebugMode) {
        debugPrint('FCM getNotificationSettings failed: $error');
      }
      return null;
    }
  }

  Future<bool> hasNotificationPermission() async {
    final status = await getAuthorizationStatus();
    return status == AuthorizationStatus.authorized ||
        status == AuthorizationStatus.provisional;
  }

  /// Requests permission when needed. Safe to call multiple times.
  Future<bool> requestPermission() async {
    if (kIsWeb || !FirebaseBootstrap.isReady) {
      return false;
    }

    try {
      if (await hasNotificationPermission()) {
        return true;
      }

      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (defaultTargetPlatform == TargetPlatform.android) {
        await _localNotifications
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      }

      final status = settings.authorizationStatus;
      final granted = status == AuthorizationStatus.authorized ||
          status == AuthorizationStatus.provisional;

      if (kDebugMode) {
        debugPrint('FCM permission status: $status');
      }
      return granted;
    } catch (error) {
      if (kDebugMode) {
        debugPrint('FCM requestPermission failed: $error');
      }
      return false;
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings(androidNotificationIcon);
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _localNotifications.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
      onDidReceiveNotificationResponse: (response) {
        _openFromLocalPayload(response.payload);
      },
    );
  }

  Future<void> _handleLaunchFromLocalNotification() async {
    try {
      final details =
          await _localNotifications.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp != true) {
        return;
      }
      _openFromLocalPayload(details!.notificationResponse?.payload);
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Local notification launch details failed: $error');
      }
    }
  }

  void _openFromLocalPayload(String? payload) {
    if (payload == null || payload.isEmpty) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (payload.startsWith('{')) {
        try {
          final decoded = jsonDecode(payload);
          if (decoded is Map<String, dynamic>) {
            PushNotificationRouter.openFromData(decoded);
            return;
          }
          if (decoded is Map) {
            PushNotificationRouter.openFromData(
              decoded.map((key, value) => MapEntry('$key', value)),
            );
            return;
          }
        } catch (_) {
          // Fall through to route payload.
        }
      }
      PushNotificationRouter.openFromPayload(payload);
    });
  }

  Future<void> _configureForegroundPresentation() async {
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  Future<void> _createAndroidNotificationChannel() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    const channel = AndroidNotificationChannel(
      androidNotificationChannelId,
      androidNotificationChannelName,
      description: 'Order updates and promotions',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
      showBadge: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  void _listenForMessages() {
    if (_listenersAttached) {
      return;
    }
    _listenersAttached = true;

    FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleOpenedMessage);

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        _handleOpenedMessage(message);
      }
    }).catchError((Object error) {
      if (kDebugMode) {
        debugPrint('FCM getInitialMessage failed: $error');
      }
    });
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    try {
      final notification = message.notification;
      final title = notification?.title ??
          _readDataString(message.data, 'title') ??
          _readDataString(message.data, 'notification_title');
      final body = notification?.body ??
          _readDataString(message.data, 'body') ??
          _readDataString(message.data, 'message') ??
          _readDataString(message.data, 'notification_body');

      if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
        return;
      }

      // iOS already banners notification payloads via
      // setForegroundNotificationPresentationOptions — avoid duplicates.
      // Still show a local notification for data-only pushes.
      if ((defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.macOS) &&
          notification != null) {
        return;
      }

      final payload = jsonEncode(message.data);
      final androidDetails = AndroidNotificationDetails(
        androidNotificationChannelId,
        androidNotificationChannelName,
        channelDescription: 'Order updates and promotions',
        importance: Importance.high,
        priority: Priority.high,
        icon: androidNotificationIcon,
        color: androidNotificationAccentColor,
        colorized: false,
        playSound: true,
        enableVibration: true,
        channelShowBadge: true,
      );
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      await _localNotifications.show(
        id: _notificationIdFor(message),
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: androidDetails,
          iOS: iosDetails,
        ),
        payload: payload,
      );
    } catch (error) {
      if (kDebugMode) {
        debugPrint('FCM foreground notification failed: $error');
      }
    }
  }

  int _notificationIdFor(RemoteMessage message) {
    final messageId = message.messageId;
    if (messageId != null && messageId.isNotEmpty) {
      return messageId.hashCode & 0x7fffffff;
    }
    final notification = message.notification;
    if (notification != null) {
      return notification.hashCode & 0x7fffffff;
    }
    return DateTime.now().millisecondsSinceEpoch & 0x7fffffff;
  }

  void _handleOpenedMessage(RemoteMessage message) {
    try {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        PushNotificationRouter.openFromData(message.data);
      });
    } catch (error) {
      if (kDebugMode) {
        debugPrint('FCM open message failed: $error');
      }
    }
  }

  String? _readDataString(Map<String, dynamic> data, String key) {
    return _readPayloadString(data, key);
  }
}
