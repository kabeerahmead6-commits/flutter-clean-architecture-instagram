import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get_storage/get_storage.dart';
import 'package:instagram/core/utility/constant.dart';
import 'package:instagram/core/utility/injector.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

Future<String?> initializeDefaultValues() async {
  try {
    if (kIsWeb) {
      // Replace with your real Firebase Web config when ready
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: 'AIzaSyDummyKeyForWebPreview123456789',
          appId: '1:123456789012:web:abcdef1234567890',
          messagingSenderId: '123456789012',
          projectId: 'dummy-project-id',
          authDomain: 'dummy-project-id.firebaseapp.com',
          storageBucket: 'dummy-project-id.appspot.com',
        ),
      );
    } else {
      await Firebase.initializeApp();
    }
  } catch (e) {
    if (kDebugMode) {
      print('Firebase init warning: $e');
    }
  }

  try {
    await Future.wait([
      initializeDependencies(),
      GetStorage.init("AppLang"),
      if (!kIsWeb) _crashlytics(),
    ]);
  } catch (e) {
    if (kDebugMode) {
      print('Init dependencies warning: $e');
    }
  }

  if (!kIsWeb) {
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitDown, DeviceOrientation.portraitUp]);
    try {
      FirebaseMessaging.onBackgroundMessage(_backgroundHandler);
    } catch (e) {
      if (kDebugMode) {
        print('Messaging background handler warning: $e');
      }
    }
  }

  try {
    final sharePrefs = injector<SharedPreferences>();
    String? myId = sharePrefs.getString("myPersonalId");
    if (myId != null) myPersonalId = myId;
    return myId;
  } catch (e) {
    if (kDebugMode) {
      print('SharedPreferences read warning: $e');
    }
    return null;
  }
}

Future<void> _crashlytics() async {
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
  if (kDebugMode) {
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
  } else {
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
  }
}

Future<void> _backgroundHandler(RemoteMessage message) async {
  if (kDebugMode) {
    print(message.data.toString());
    print(message.notification?.title);
  }
}
