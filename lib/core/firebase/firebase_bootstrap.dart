import 'dart:isolate';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';
import 'push_notification_service.dart';

/// Crash-safe Firebase startup. Failures are logged; the app continues.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool isReady = false;
  static Future<void>? _inFlight;

  static Future<void> initialize() {
    return _inFlight ??= _initialize();
  }

  static Future<void> _initialize() async {
    if (kIsWeb) {
      return;
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      await _installCrashlytics();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      isReady = true;
      if (kDebugMode) {
        debugPrint('FirebaseBootstrap ready');
      }
    } catch (error, stackTrace) {
      isReady = false;
      if (kDebugMode) {
        debugPrint('FirebaseBootstrap skipped (app continues): $error');
        debugPrint('$stackTrace');
      }
    }
  }

  static Future<void> _installCrashlytics() async {
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);

    FlutterError.onError = (details) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };

    Isolate.current.addErrorListener(
      RawReceivePort((pair) {
        final errorAndStack = pair as List<dynamic>;
        final error = errorAndStack.first;
        final stack = errorAndStack.length > 1 ? errorAndStack[1] : null;
        FirebaseCrashlytics.instance.recordError(
          error,
          stack is StackTrace ? stack : null,
          fatal: true,
        );
      }).sendPort,
    );
  }

  static Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    bool fatal = false,
  }) async {
    try {
      await FirebaseCrashlytics.instance.recordError(
        error,
        stackTrace,
        fatal: fatal,
      );
    } catch (_) {}
  }
}
