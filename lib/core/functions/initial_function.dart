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
          apiKey: 'AIzaSyAgT4yXjC2TA7UsXG10DSAlzCnjxuQdNFc',
          appId: '1:1010294340937:web:ebbb5a35bbb2f3e2346e98',
          messagingSenderId: '1010294340937',
          projectId: 'my-instagram-86290',
          authDomain: 'my-instagram-86290.firebaseapp.com',
          storageBucket: 'my-instagram-86290.firebasestorage.app',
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
