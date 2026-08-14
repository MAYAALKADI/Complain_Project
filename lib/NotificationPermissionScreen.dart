import 'package:complain_management/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:complain_management/services/api_service.dart';


class NotificationPermissionScreen extends StatefulWidget {
  const NotificationPermissionScreen({super.key});

  @override
  State<NotificationPermissionScreen> createState() => _NotificationPermissionScreenState();
}

class _NotificationPermissionScreenState extends State<NotificationPermissionScreen> {
  bool _isLoading = false;

  Future<void> _requestAndSendFcmToken() async {
    setState(() => _isLoading = true);

    try {
      // 1️⃣ طلب الصلاحية من نظام الجهاز
      NotificationSettings settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        
        // 2️⃣ جلب الـ Token من الفايربيز
        String? fcmToken = await FirebaseMessaging.instance.getToken();
        debugPrint("🔥 [FCM TOKEN] تم جلب التوكن: $fcmToken");

        if (fcmToken != null) {
          // 3️⃣ إرسال التوكن للباك إند عبر ApiService
          await ApiService.updateFcmToken(fcmToken);
        }
      }
    } catch (e) {
      debugPrint("💥 خطأ أثناء طلب الصلاحية: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        // 4️⃣ الانتقال إلى الشاشة الرئيسية والتخلص من واجهات التسجيل
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false,
        );
      }
    }
  }

  void _skip() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              
              // الأيقونة
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: const Color(0xFF0EA5E9).withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  size: 80,
                  color: Color(0xFF1E40AF),
                ),
              ),
              const SizedBox(height: 30),

              // العنوان
              const Text(
                "تفعيل الإشعارات",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
              const SizedBox(height: 12),

              // الوصف
              Text(
                "احصل على التحديثات والمستجدات الفورية حول حالة شكاواك والردود الصادرة عنها أولاً بأول.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  fontFamily: 'Cairo',
                  height: 1.5,
                ),
              ),
              const Spacer(),

              // زر التفعيل
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _requestAndSendFcmToken,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E40AF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "تفعيل الإشعارات الآن",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: 'Cairo',
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),

              // زر التخطي
              TextButton(
                onPressed: _isLoading ? null : _skip,
                child: const Text(
                  "ربما لاحقاً",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}