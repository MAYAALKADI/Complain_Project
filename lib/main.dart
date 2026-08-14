import 'package:complain_management/home_screen.dart';
import 'package:complain_management/services/api_service.dart';
import 'package:complain_management/translations_screen.dart';
import 'package:complain_management/welcom_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart'; 

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp();
  await _setupLocalNotifications();
  await _setupFCM();

  final prefs = await SharedPreferences.getInstance();

  // 🔄 فحص واستعادة الجلسة
  final bool isLoggedIn = await ApiService.restoreSession();

  final String? savedLanguageCode = prefs.getString('language_code');
  final Locale initialLocale = savedLanguageCode != null 
      ? Locale(savedLanguageCode) 
      : const Locale('ar');

  final bool isDarkModeSaved = prefs.getBool('is_dark_mode') ?? false;
  final ThemeMode initialThemeMode = isDarkModeSaved ? ThemeMode.dark : ThemeMode.light;

  runApp(MyApp(
    initialLocale: initialLocale,
    initialThemeMode: initialThemeMode,
    isLoggedIn: isLoggedIn,
  ));
}

Future<void> _setupLocalNotifications() async {
  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initSettings = InitializationSettings(
    android: androidSettings,
  );

  await _localNotifications.initialize(initSettings);

  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.max,
  );

  await _localNotifications
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);
}

Future<void> _setupFCM() async {
  try {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    String? token = await messaging.getToken();

    debugPrint("========================================");
    debugPrint("🔥 YOUR FCM TOKEN IS: $token");
    debugPrint("========================================");

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;

      if (notification != null && android != null) {
        _localNotifications.show(
          notification.hashCode,
          notification.title,
          notification.body,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'high_importance_channel',
              'High Importance Notifications',
              channelDescription: 'This channel is used for important notifications.',
              importance: Importance.max,
              priority: Priority.high,
              icon: '@mipmap/ic_launcher',
            ),
          ),
        );
      }
    });

  } catch (e) {
    debugPrint("⚠️ Error getting FCM Token: $e");
  }
}

class MyApp extends StatelessWidget {
  final Locale initialLocale;
  final ThemeMode initialThemeMode;
  final bool isLoggedIn;
  
  const MyApp({
    super.key, 
    required this.initialLocale, 
    required this.initialThemeMode,
    required this.isLoggedIn,
  });

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'CMS App',
      debugShowCheckedModeBanner: false,
      
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        cardColor: Colors.white,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color(0xFF1E293B)),
        ),
      ),

      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        cardColor: const Color(0xFF1E1E1E),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
        ),
      ),
      
      themeMode: initialThemeMode, 
      translations: AppTranslations(), 
      locale: initialLocale, 
      fallbackLocale: const Locale('en'), 
      
      // 🏠 توجيه تلقائي: إذا مسجل يدخل HomeScreen، وإلا WelcomeScreen
      home: isLoggedIn ? const HomeScreen() : const WelcomeScreen(), 
    );
  }
}






//هاد الاصلي بدون ما نعالج فكرة تسجيل الدخول لمرة وحدة 
// import 'package:complain_management/translations_screen.dart';
// import 'package:complain_management/welcom_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:shared_preferences/shared_preferences.dart'; 

// // 🌟 استيراد مكتبات الفايربيز والإشعارات المحلية
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// // 🔔 إنشاء كائن الإشعارات المحلية
// final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

// void main() async {
//   // تأكيد تهيئة الأدوات قبل تشغيل التطبيق
//   WidgetsFlutterBinding.ensureInitialized();
  
//   // 🌟 تهيئة الفايربيز وإعدادات الإشعارات
//   await Firebase.initializeApp();
//   await _setupLocalNotifications(); // تهيئة المكتبة المحلية
//   await _setupFCM();                // تهيئة الفايربيز والاستماع للرسائل

//   // 🌟 الحصول على كائن SharedPreferences وقراءة الإعدادات المحفوظة
//   final prefs = await SharedPreferences.getInstance();
  
//   // 1. قراءة اللغة المحفوظة (أو جعلها عربية افتراضياً)
//   final String? savedLanguageCode = prefs.getString('language_code');
//   final Locale initialLocale = savedLanguageCode != null 
//       ? Locale(savedLanguageCode) 
//       : const Locale('ar');

//   // 2. 🌙 قراءة حالة الثيم المحفوظة
//   final bool isDarkModeSaved = prefs.getBool('is_dark_mode') ?? false;
//   final ThemeMode initialThemeMode = isDarkModeSaved ? ThemeMode.dark : ThemeMode.light;

//   runApp(MyApp(
//     initialLocale: initialLocale,
//     initialThemeMode: initialThemeMode,
//   ));
// }

// // 🔔 1️⃣ دالة تهيئة مكتبة الإشعارات المحلية (البرداية)
// Future<void> _setupLocalNotifications() async {
//   const AndroidInitializationSettings androidSettings =
//       AndroidInitializationSettings('@mipmap/ic_launcher'); // أيقونة التطبيق

//   const InitializationSettings initSettings = InitializationSettings(
//     android: androidSettings,
//   );

//   await _localNotifications.initialize(initSettings);

//   // إنشاء قناة الإشعارات الخاصة بالأندرويد (ضرورية جداً للأندرويد 8 وما فوق)
//   const AndroidNotificationChannel channel = AndroidNotificationChannel(
//     'high_importance_channel', // id القناة
//     'High Importance Notifications', // اسم القناة
//     description: 'This channel is used for important notifications.',
//     importance: Importance.max,
//   );

//   await _localNotifications
//       .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
//       ?.createNotificationChannel(channel);
// }

// // 🌟 2️⃣ دالة إعداد الفايربيز والاستماع للإشعارات
// Future<void> _setupFCM() async {
//   try {
//     FirebaseMessaging messaging = FirebaseMessaging.instance;

//     // طلب صلاحية استقبال الإشعارات
//     await messaging.requestPermission(
//       alert: true,
//       badge: true,
//       sound: true,
//     );

//     // جلب وطباعة الـ Token
//     String? token = await messaging.getToken();

//     debugPrint("========================================");
//     debugPrint("🔥 YOUR FCM TOKEN IS:");
//     debugPrint(token);
//     debugPrint("========================================");

//     // 📩 الاستماع للإشعارات الواردة أثناء فتح التطبيق (Foreground)
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       debugPrint('🚀 [FCM] وصل إشعار والتطبيق مفتوح: ${message.notification?.title}');

//       RemoteNotification? notification = message.notification;
//       AndroidNotification? android = message.notification?.android;

//       // إذا تضمن الإشعار عنواناً وجزءاً نصياً، نعرضه في البرداية
//       if (notification != null && android != null) {
//         _localNotifications.show(
//           notification.hashCode,
//           notification.title,
//           notification.body,
//           const NotificationDetails(
//             android: AndroidNotificationDetails( // 👈 تم تصحيح اسم الكلاس هنا
//               'high_importance_channel',
//               'High Importance Notifications',
//               channelDescription: 'This channel is used for important notifications.',
//               importance: Importance.max,
//               priority: Priority.high,
//               icon: '@mipmap/ic_launcher',
//             ),
//           ),
//         );
//       }
//     });

//   } catch (e) {
//     debugPrint("⚠️ Error getting FCM Token: $e");
//   }
// }

// class MyApp extends StatelessWidget {
//   final Locale initialLocale;
//   final ThemeMode initialThemeMode;
  
//   const MyApp({
//     super.key, 
//     required this.initialLocale, 
//     required this.initialThemeMode,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       title: 'CMS App',
//       debugShowCheckedModeBanner: false,
      
//       theme: ThemeData.light().copyWith(
//         scaffoldBackgroundColor: const Color(0xFFF8FAFC),
//         cardColor: Colors.white,
//         textTheme: const TextTheme(
//           bodyLarge: TextStyle(color: Color(0xFF1E293B)),
//         ),
//       ),

//       darkTheme: ThemeData.dark().copyWith(
//         scaffoldBackgroundColor: const Color(0xFF121212),
//         cardColor: const Color(0xFF1E1E1E),
//         textTheme: const TextTheme(
//           bodyLarge: TextStyle(color: Colors.white),
//         ),
//       ),
      
//       themeMode: initialThemeMode, 
//       translations: AppTranslations(), 
//       locale: initialLocale, 
//       fallbackLocale: const Locale('en'), 
      
//       home: const WelcomeScreen(), 
//     );
//   }
// }



