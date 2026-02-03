import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/services/firebase_service.dart';
import 'core/services/notification_service.dart';
import 'core/utils/logger.dart';

/// Application entry point.
///
/// Performs all one-time setup before handing control to the widget tree:
///
/// 1. Ensures Flutter bindings are ready.
/// 2. Locks orientation to portrait (mobile-first design).
/// 3. Initialises Firebase.
/// 4. Registers the FCM background message handler.
/// 5. Launches the [App] widget inside a Riverpod [ProviderScope].
Future<void> main() async {
  // 1 – Binding initialisation (must be first).
  WidgetsFlutterBinding.ensureInitialized();

  // 2 – Lock to portrait on phones; landscape is allowed on tablets.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // 3 – Transparent status bar for edge-to-edge dark theme.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFF0D0D1A),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // 4 – Firebase core init.
  try {
    await FirebaseService.initialize();
  } catch (e) {
    AppLogger.error('Could not initialise Firebase. The app will continue '
        'with degraded functionality.', tag: 'Main', error: e);
  }

  // 5 – Register the top-level background message handler.
  //     Must be a top-level or static function.
  FirebaseMessaging.onBackgroundMessage(
    NotificationService.backgroundHandler,
  );

  AppLogger.info('App starting...', tag: 'Main');

  // 6 – Run the app with Riverpod at the root.
  runApp(
    const ProviderScope(
      child: App(),
    ),
  );
}
