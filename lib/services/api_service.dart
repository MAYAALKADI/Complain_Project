import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = "http://10.217.242.220:8000/api";

  // 🔑 متغير للاحتفاظ بالـ Token في الذاكرة
  static String? _token;

  // 🔐 1. حفظ الـ Token محلياً
  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // 🔄 2. استرجاع الجلسة والـ Token عند فتح التطبيق
  static Future<bool> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final bool isLoggedIn = prefs.getBool('is_logged_in') ?? false;
    final String? savedToken = prefs.getString('auth_token');

    if (isLoggedIn && savedToken != null && savedToken.isNotEmpty) {
      _token = savedToken;
      debugPrint("🔄 [SESSION] تم استرجاع الـ Token بنجاح: $_token");
      return true;
    }

    await prefs.remove('is_logged_in');
    await prefs.remove('auth_token');
    _token = null;
    debugPrint("🔴 [SESSION] لا توجد جلسة تسجيل دخول محفوظة");
    return false;
  }

  // ✅ 3. تثبيت الدخول كـ مسجل رسمياً (بعد الـ OTP)
  static Future<void> setLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    if (_token != null && _token!.isNotEmpty) {
      await prefs.setString('auth_token', _token!);
      await prefs.setBool('is_logged_in', true);
      debugPrint("✅ [SESSION] تم تفعيل الجلسة وحفظ الـ Token بنجاح");
    }
  }

  // 🗑️ 4. حذف الجلسة بالكامل عند تسجيل الخروج
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('is_logged_in');
    _token = null;
    debugPrint("🗑️ [SESSION] تم مسح البيانات والـ Token بالكامل");
  }

  // 1️⃣ دالة تسجيل الدخول
  static Future<Map<String, dynamic>?> login(String email, String password) async {
    final Uri url = Uri.parse("$baseUrl/login");

    debugPrint("🚀 [LOGIN] جاري إرسال طلب تسجيل الدخول إلى: $url");

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      debugPrint("⏱️ [LOGIN] كود استجابة السيرفر: ${response.statusCode}");
      debugPrint("📄 [LOGIN] محتوى الرد: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (data['token'] != null) {
          _token = data['token'];
          await _saveToken(_token!);
          debugPrint("🔑 [LOGIN] تم حفظ الـ Token مؤقتاً: $_token");
        } else if (data['access_token'] != null) {
          _token = data['access_token'];
          await _saveToken(_token!);
          debugPrint("🔑 [LOGIN] تم حفظ الـ Token مؤقتاً: $_token");
        }
        return data;
      } else {
        return {"status": false, "message": data['message'] ?? "خطأ في تسجيل الدخول"};
      }
    } catch (e) {
      return {"status": false, "message": "تعذر الاتصال بالسيرفر"};
    }
  }

  // 2️⃣ دالة التحقق من الـ OTP
  static Future<Map<String, dynamic>?> verifyEmail(String code) async {
    final Uri url = Uri.parse("$baseUrl/verifyEmail");

    debugPrint("🚀 [VERIFY] جاري إرسال طلب التحقق إلى: $url");
    debugPrint("🔑 [VERIFY] الـ Token المستخدم: $_token");

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({
          'code': int.parse(code),
        }),
      );

      debugPrint("⏱️ [VERIFY] كود استجابة السيرفر: ${response.statusCode}");
      debugPrint("📄 [VERIFY] محتوى الرد: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return data;
      } else {
        return {"status": false, "message": data['message'] ?? "رمز التحقق غير صحيح"};
      }
    } catch (e) {
      return {"status": false, "message": "تعذر الاتصال بالسيرفر"};
    }
  }

  // 3️⃣ 🔄 دالة إعادة إرسال الرمز (Resend Code)
  static Future<Map<String, dynamic>?> resendCode() async {
    final Uri url = Uri.parse("$baseUrl/resendCode");

    debugPrint("🚀 [RESEND] جاري طلب إعادة إرسال الرمز (GET) إلى: $url");
    debugPrint("🔑 [RESEND] الـ Token المرفق: $_token");

    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      debugPrint("⏱️ [RESEND] كود استجابة السيرفر: ${response.statusCode}");
      debugPrint("📄 [RESEND] محتوى الرد: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint("🎉 [RESEND] تم إعادة إرسال الرمز بنجاح!");
        return data;
      } else {
        return {"status": false, "message": data['message'] ?? "فشل إعادة إرسال الرمز"};
      }
    } catch (e) {
      debugPrint("💥 [RESEND] حدث خطأ أثناء الاتصال: $e");
      return {"status": false, "message": "تعذر الاتصال بالسيرفر"};
    }
  }

  // 4️⃣ 🚪 دالة تسجيل الخروج (Logout)
  static Future<Map<String, dynamic>?> logout() async {
    final Uri url = Uri.parse("$baseUrl/logout");

    debugPrint("🚀 [LOGOUT] جاري إرسال طلب تسجيل الخروج إلى: $url");
    debugPrint("🔑 [LOGOUT] الـ Token المرفق: $_token");

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      final data = jsonDecode(response.body);
      await clearSession();

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint("🎉 [LOGOUT] تم تسجيل الخروج بنجاح وتصفير الـ Token.");
        return data;
      } else {
        return {"status": false, "message": data['message'] ?? "فشل تسجيل الخروج من السيرفر"};
      }
    } catch (e) {
      debugPrint("💥 [LOGOUT] حدث خطأ أثناء الاتصال: $e");
      await clearSession();
      return {"status": false, "message": "تعذر الاتصال بالسيرفر"};
    }
  }

  // 5️⃣ 👤 دالة جلب بيانات الملف الشخصي
  static Future<Map<String, dynamic>?> getProfile() async {
    final Uri url = Uri.parse("$baseUrl/profile");

    debugPrint("🚀 [PROFILE] جاري طلب بيانات البروفايل من: $url");
    debugPrint("🔑 [PROFILE] الـ Token المرفق: $_token");

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == true) {
        return data;
      } else {
        return {"status": false, "message": data['message'] ?? "فشل جلب البيانات"};
      }
    } catch (e) {
      debugPrint("💥 [PROFILE] حدث خطأ أثناء الاتصال: $e");
      return {"status": false, "message": "تعذر الاتصال بالسيرفر"};
    }
  }

  // 6️⃣ 📊 دالة جلب إحصائيات لوحة التحكم
  static Future<Map<String, dynamic>?> getDashboardStats() async {
    final Uri url = Uri.parse("$baseUrl/complaintsStatusCount");

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && (data['status'] == true || data['status'] == 1)) {
        return data;
      }
      return {"status": false, "data": []};
    } catch (e) {
      return {"status": false, "data": []};
    }
  }

  // 7️⃣ 📝 دالة إرسال الشكوى
  static Future<bool> storeComplaint({
    required String title,
    required String categoryName,
    required String description, 
    required List<PlatformFile> files, 
    required bool isAnonymous,
  }) async {
    final Uri url = Uri.parse("$baseUrl/store");

    const Map<String, String> categoryToIdMap = {
      'شكاوى لوجيستية': '1',
      'شكاوى تعليمية': '2',
      'شكاوى إدارية': '3',
    };

    final String complaintTypeId = categoryToIdMap[categoryName] ?? '1';

    try {
      var request = http.MultipartRequest('POST', url);

      request.headers.addAll({
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      });

      request.fields['title'] = title; 
      request.fields['complaint_type_id'] = complaintTypeId; 
      request.fields['description'] = description;
      request.fields['sector_id'] = '1';
      request.fields['is_anonymous'] = isAnonymous ? '1' : '0';

      for (var file in files) {
        if (file.bytes != null) {
          request.files.add(http.MultipartFile.fromBytes(
            'attachments[]',
            file.bytes!,
            filename: file.name,
          ));
        } else if (file.path != null) {
          request.files.add(await http.MultipartFile.fromPath(
            'attachments[]',
            file.path!,
            filename: file.name,
          ));
        }
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data['status'] == true || data['status'] == 1;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // 8️⃣ 📂 دالة جلب شكاوى المستخدم الحالي
  static Future<Map<String, dynamic>?> getMyComplaints() async {
    final Uri url = Uri.parse("$baseUrl/myComplaints");

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data; 
      } else {
        return {"status": false, "message": data['message'] ?? "فشل جلب الشكاوى"};
      }
    } catch (e) {
      return {"status": false, "message": "تعذر الاتصال بالسيرفر"};
    }
  }

  // 9️⃣ 🔍 دالة جلب تفاصيل شكوى معينة
  static Future<Map<String, dynamic>?> getComplaintDetails(String complaintId) async {
    final Uri url = Uri.parse("$baseUrl/show/$complaintId");

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == true && data['data'] != null) {
        return data['data'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<List<dynamic>?> getComplaintAttachments(int complaintId) async {
    final Uri url = Uri.parse("$baseUrl/myComplaintAtt?complaint_id=$complaintId");

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == true) {
        return data['data'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // 11️⃣ 📎 دالة إضافة مرفقات جديدة لشكوى معينة
  static Future<Map<String, dynamic>?> addAttachment({
    required int complaintId,
    required List<PlatformFile> files,
  }) async {
    final Uri url = Uri.parse("$baseUrl/addAttachment");

    try {
      var request = http.MultipartRequest('POST', url);

      request.headers.addAll({
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      });

      request.fields['complaint_id'] = complaintId.toString();

      for (var file in files) {
        if (file.bytes != null) {
          request.files.add(http.MultipartFile.fromBytes(
            'attachments[]',
            file.bytes!,
            filename: file.name,
          ));
        } else if (file.path != null) {
          request.files.add(await http.MultipartFile.fromPath(
            'attachments[]',
            file.path!,
            filename: file.name,
          ));
        }
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return data;
      } else {
        return {"status": false, "message": data['message'] ?? "فشل في رفع المرفقات"};
      }
    } catch (e) {
      return {"status": false, "message": "تعذر الاتصال بالسيرفر"};
    }
  }

  // 🔟 📋 دالة جلب آخر 5 شكاوى
  static Future<List<dynamic>?> getLatest5Complaints() async {
    final Uri url = Uri.parse("$baseUrl/Latest5Complains");

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == true) {
        return data['data'];
      } 
      return [];
    } catch (e) {
      return null;
    }
  }

  // 12️⃣ 📲 تحديث FCM Token
  static Future<bool> updateFcmToken(String fcmToken) async {
    final Uri url = Uri.parse("$baseUrl/update-fcm-token");

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({'fcm_token': fcmToken}),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // 13️⃣ 📩 جلب جميع الإشعارات
  static Future<Map<String, dynamic>?> getAllNotifications() async {
    final Uri url = Uri.parse("$baseUrl/all_Notification");

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // 14️⃣ 👁️ تحديد إشعار معين كمقروء
  static Future<bool> markNotificationAsRead(String notificationId) async {
    final Uri url = Uri.parse("$baseUrl/select_Notification/$notificationId");

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // 15️⃣ 🗑️ حذف إشعار محدد
  static Future<bool> deleteNotification(String notificationId) async {
    final Uri url = Uri.parse("$baseUrl/delete_notification/$notificationId");

    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // 16️⃣ 🧹 حذف كافة الإشعارات
  static Future<bool> deleteAllNotifications() async {
    final Uri url = Uri.parse("$baseUrl/delete_all");

    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}




// import 'dart:convert';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;

// class ApiService {
//   static const String baseUrl = "http://10.217.242.220:8000/api";

//   // 🔑 متغير للاحتفاظ بالـ Token في الذاكرة بعد تسجيل الدخول الناجح
//   static String? _token;

//   // 1️⃣ دالة تسجيل الدخول
//   static Future<Map<String, dynamic>?> login(String email, String password) async {
//     final Uri url = Uri.parse("$baseUrl/login");

//     debugPrint("🚀 [LOGIN] جاري إرسال طلب تسجيل الدخول إلى: $url");

//     try {
//       final response = await http.post(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode({
//           'email': email,
//           'password': password,
//         }),
//       );

//       debugPrint("⏱️ [LOGIN] كود استجابة السيرفر: ${response.statusCode}");
//       debugPrint("📄 [LOGIN] محتوى الرد: ${response.body}");

//       final data = jsonDecode(response.body);

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         if (data['token'] != null) {
//           _token = data['token'];
//           debugPrint("🔑 [LOGIN] تم حفظ الـ Token بنجاح: $_token");
//         } else if (data['access_token'] != null) {
//           _token = data['access_token'];
//           debugPrint("🔑 [LOGIN] تم حفظ الـ Token بنجاح: $_token");
//         }
//         return data;
//       } else {
//         return {"status": false, "message": data['message'] ?? "خطأ في تسجيل الدخول"};
//       }
//     } catch (e) {
//       return {"status": false, "message": "تعذر الاتصال بالسيرفر"};
//     }
//   }

//   // 2️⃣ دالة التحقق من الـ OTP
//   static Future<Map<String, dynamic>?> verifyEmail(String code) async {
//     final Uri url = Uri.parse("$baseUrl/verifyEmail");

//     debugPrint("🚀 [VERIFY] جاري إرسال طلب التحقق إلى: $url");
//     debugPrint("🔑 [VERIFY] الـ Token المستخدم: $_token");

//     try {
//       final response = await http.post(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           if (_token != null) 'Authorization': 'Bearer $_token',
//         },
//         body: jsonEncode({
//           'code': int.parse(code),
//         }),
//       );

//       debugPrint("⏱️ [VERIFY] كود استجابة السيرفر: ${response.statusCode}");
//       debugPrint("📄 [VERIFY] محتوى الرد: ${response.body}");

//       final data = jsonDecode(response.body);

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         return data;
//       } else {
//         return {"status": false, "message": data['message'] ?? "رمز التحقق غير صحيح"};
//       }
//     } catch (e) {
//       return {"status": false, "message": "تعذر الاتصال بالسيرفر"};
//     }
//   }

//   // 3️⃣ 🔄 دالة إعادة إرسال الرمز (Resend Code) عبر طلب GET
//   static Future<Map<String, dynamic>?> resendCode() async {
//     final Uri url = Uri.parse("$baseUrl/resendCode");

//     debugPrint("🚀 [RESEND] جاري طلب إعادة إرسال الرمز (GET) إلى: $url");
//     debugPrint("🔑 [RESEND] الـ Token المرفق: $_token");

//     try {
//       final response = await http.get(
//         url,
//         headers: {
//           'Accept': 'application/json',
//           if (_token != null) 'Authorization': 'Bearer $_token',
//         },
//       );

//       debugPrint("⏱️ [RESEND] كود استجابة السيرفر: ${response.statusCode}");
//       debugPrint("📄 [RESEND] محتوى الرد: ${response.body}");

//       final data = jsonDecode(response.body);

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         debugPrint("🎉 [RESEND] تم إعادة إرسال الرمز بنجاح!");
//         return data;
//       } else {
//         return {"status": false, "message": data['message'] ?? "فشل إعادة إرسال الرمز"};
//       }
//     } catch (e) {
//       debugPrint("💥 [RESEND] حدث خطأ أثناء الاتصال: $e");
//       return {"status": false, "message": "تعذر الاتصال بالسيرفر"};
//     }
//   }

//   // 4️⃣ 🚪 دالة تسجيل الخروج (Logout) عبر طلب POST ممرر معه التوكن
//   static Future<Map<String, dynamic>?> logout() async {
//     final Uri url = Uri.parse("$baseUrl/logout");

//     debugPrint("🚀 [LOGOUT] جاري إرسال طلب تسجيل الخروج إلى: $url");
//     debugPrint("🔑 [LOGOUT] الـ Token المرفق: $_token");

//     try {
//       final response = await http.post(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           if (_token != null) 'Authorization': 'Bearer $_token',
//         },
//       );

//       debugPrint("⏱️ [LOGOUT] كود استجابة السيرفر: ${response.statusCode}");
//       debugPrint("📄 [LOGOUT] محتوى الرد: ${response.body}");

//       final data = jsonDecode(response.body);

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         _token = null;
//         debugPrint("🎉 [LOGOUT] تم تسجيل الخروج بنجاح وتصفير الـ Token.");
//         return data;
//       } else {
//         return {"status": false, "message": data['message'] ?? "فشل تسجيل الخروج من السيرفر"};
//       }
//     } catch (e) {
//       debugPrint("💥 [LOGOUT] حدث خطأ أثناء الاتصال: $e");
//       return {"status": false, "message": "تعذر الاتصال بالسيرفر"};
//     }
//   }

//   // 5️⃣ 👤 دالة جلب بيانات الملف الشخصي (Profile) عبر طلب GET ممرر معه التوكن
//   static Future<Map<String, dynamic>?> getProfile() async {
//     final Uri url = Uri.parse("$baseUrl/profile");

//     debugPrint("🚀 [PROFILE] جاري طلب بيانات البروفايل من: $url");
//     debugPrint("🔑 [PROFILE] الـ Token المرفق: $_token");

//     try {
//       final response = await http.get(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           if (_token != null) 'Authorization': 'Bearer $_token',
//         },
//       );

//       debugPrint("⏱️ [PROFILE] كود استجابة السيرفر: ${response.statusCode}");
//       debugPrint("📄 [PROFILE] محتوى الرد: ${response.body}");

//       final data = jsonDecode(response.body);

//       if (response.statusCode == 200 && data['status'] == true) {
//         return data;
//       } else {
//         return {"status": false, "message": data['message'] ?? "فشل جلب البيانات"};
//       }
//     } catch (e) {
//       debugPrint("💥 [PROFILE] حدث خطأ أثناء الاتصال: $e");
//       return {"status": false, "message": "تعذر الاتصال بالسيرفر"};
//     }
//   }

//   // 6️⃣ 📊 دالة جلب إحصائيات لوحة التحكم والشكاوى الأخيرة (GET)
//   static Future<Map<String, dynamic>?> getDashboardStats() async {
//     final Uri url = Uri.parse("$baseUrl/complaintsStatusCount");

//     debugPrint("🚀 [DASHBOARD] جاري جلب بيانات الواجهة الرئيسية من: $url");
//     try {
//       final response = await http.get(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           if (_token != null) 'Authorization': 'Bearer $_token',
//         },
//       );

//       debugPrint("⏱️ [DASHBOARD] كود الاستجابة: ${response.statusCode}");
//       debugPrint("📄 [DASHBOARD] محتوى الرد: ${response.body}");

//       final data = jsonDecode(response.body);

//       if (response.statusCode == 200 && (data['status'] == true || data['status'] == 1)) {
//         return data;
//       }
//       return {"status": false, "data": []};
//     } catch (e) {
//       debugPrint("💥 [DASHBOARD] حدث خطأ: $e");
//       return {"status": false, "data": []};
//     }
//   }
// // 7️⃣ 📝 دالة إرسال الشكوى المحدثة والمربوطة بالـ ID والأقسام بشكل ديناميكي وصحيح
//   static Future<bool> storeComplaint({
//     required String title,
//     required String categoryName,
//     required String description,  
//     required List<PlatformFile> files, 
//     required bool isAnonymous, // 👈 البارامتر موجود وممرر بشكل صحيح
//   }) async {
//     final Uri url = Uri.parse("$baseUrl/store");
//     debugPrint("🚀 [STORE COMPLAINT] جاري الإرسال إلى: $url");

//     // 🗺️ الخارطة المحدثة والمطابقة تماماً لقاعدة بيانات السيرفر الحالية
//     const Map<String, String> categoryToIdMap = {
//       'شكاوى لوجيستية': '1',
//       'شكاوى تعليمية': '2',
//       'شكاوى إدارية': '3',
//     };

//     // جلب الـ ID المقابل للنص، وفي حال عدم وجوده نضع '1' كحماية
//     final String complaintTypeId = categoryToIdMap[categoryName] ?? '1';

//     try {
//       var request = http.MultipartRequest('POST', url);

//       // إضافة الـ Headers والتوكن
//       request.headers.addAll({
//         'Accept': 'application/json',
//         if (_token != null) 'Authorization': 'Bearer $_token',
//       });

//       // 🎯 إرسال الحقول بالأسماء والمفاتيح المطلوبة من السيرفر تماماً
//       request.fields['title'] = title; 
//       request.fields['complaint_type_id'] = complaintTypeId; 
//       request.fields['description'] = description;
//       request.fields['sector_id'] = '1';
      
//       // 🔒 ربط خصوصية الهوية مع اللارافيل (تحويل القيمة المنطقية إلى '1' أو '0')
//       request.fields['is_anonymous'] = isAnonymous ? '1' : '0';

//       // رفع المرفقات
//       for (var file in files) {
//         if (file.bytes != null) {
//           request.files.add(http.MultipartFile.fromBytes(
//             'attachments[]',
//             file.bytes!,
//             filename: file.name,
//           ));
//         } else if (file.path != null) {
//           request.files.add(await http.MultipartFile.fromPath(
//             'attachments[]',
//             file.path!,
//             filename: file.name,
//           ));
//         }
//       }

//       var streamedResponse = await request.send();
//       var response = await http.Response.fromStream(streamedResponse);

//       debugPrint("⏱️ كود الاستجابة: ${response.statusCode}");
//       debugPrint("📄 محتوى الرد: ${response.body}");

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         final data = jsonDecode(response.body);
//         return data['status'] == true || data['status'] == 1;
//       }
//       return false;
//     } catch (e) {
//       debugPrint("💥 خطأ أثناء عملية الرفع: $e");
//       return false;
//     }
//   }

//   // 8️⃣ 📂 دالة جلب شكاوى المستخدم الحالي (GET) مع التوكن
//   static Future<Map<String, dynamic>?> getMyComplaints() async {
//     final Uri url = Uri.parse("$baseUrl/myComplaints");

//     debugPrint("🚀 [MY COMPLAINTS] جاري طلب قائمة الشكاوى من: $url");
//     debugPrint("🔑 [MY COMPLAINTS] الـ Token المرفق: $_token");

//     try {
//       final response = await http.get(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           if (_token != null) 'Authorization': 'Bearer $_token',
//         },
//       );

//       debugPrint("⏱️ [MY COMPLAINTS] كود استجابة السيرفر: ${response.statusCode}");
//       debugPrint("📄 [MY COMPLAINTS] محتوى الرد: ${response.body}");

//       final data = jsonDecode(response.body);

//       if (response.statusCode == 200) {
//         return data; 
//       } else {
//         return {"status": false, "message": data['message'] ?? "فشل جلب الشكاوى"};
//       }
//     } catch (e) {
//       debugPrint("💥 [MY COMPLAINTS] حدث خطأ أثناء الاتصال: $e");
//       return {"status": false, "message": "تعذر الاتصال بالسيرفر"};
//     }
//   }

//   // 9️⃣ 🔍 دالة جلب تفاصيل شكوى معينة (GET) بناءً على الـ ID والمربوطة بالتوكن
//   static Future<Map<String, dynamic>?> getComplaintDetails(String complaintId) async {
//     final Uri url = Uri.parse("$baseUrl/show/$complaintId");

//     debugPrint("🚀 [COMPLAINT DETAILS] جاري طلب تفاصيل الشكوى (GET) من: $url");
//     debugPrint("🔑 [COMPLAINT DETAILS] الـ Token المرفق: $_token");

//     try {
//       final response = await http.get(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           if (_token != null) 'Authorization': 'Bearer $_token',
//         },
//       );

//       debugPrint("⏱️ [COMPLAINT DETAILS] كود استجابة السيرفر: ${response.statusCode}");
//       debugPrint("📄 [COMPLAINT DETAILS] محتوى الرد: ${response.body}");
      
//       final data = jsonDecode(response.body);

//       if (response.statusCode == 200 && data['status'] == true && data['data'] != null) {
//         return data['data']; // إرجاع خريطة البيانات المفصلة مباشرة للواجهة
//       }
//       return null;
//     } catch (e) {
//       debugPrint("💥 [COMPLAINT DETAILS] حدث خطأ أثناء الاتصال: $e");
//       return null;
//     }
//   }

//   static Future<List<dynamic>?> getComplaintAttachments(int complaintId) async {
//     // تمرير الـ ID مع الرابط المطلوب تماماً كـ Query Parameter
//     final Uri url = Uri.parse("$baseUrl/myComplaintAtt?complaint_id=$complaintId");

//     debugPrint("🚀 [ATTACHMENTS] جاري جلب مرفقات الشكوى رقم: $complaintId من: $url");

//     try {
//       final response = await http.get(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           if (_token != null) 'Authorization': 'Bearer $_token',
//         },
//       );

//       debugPrint("⏱️ [ATTACHMENTS] كود استجابة السيرفر: ${response.statusCode}");
//       debugPrint("📄 [ATTACHMENTS] محتوى الرد: ${response.body}");

//       final data = jsonDecode(response.body);

//       if (response.statusCode == 200 && data['status'] == true) {
//         return data['data']; // إرجاع مصفوفة المرفقات الحقيقية
//       }
//       return null;
//     } catch (e) {
//       debugPrint("💥 [ATTACHMENTS] حدث خطأ أثناء جلب المرفقات: $e");
//       return null;
//     }
//   }


//   // 11️⃣ 📎 دالة إضافة مرفقات جديدة لشكوى معينة (POST) مع التوكن
//   static Future<Map<String, dynamic>?> addAttachment({
//     required int complaintId,
//     required List<PlatformFile> files,
//   }) async {
//     final Uri url = Uri.parse("$baseUrl/addAttachment");

//     debugPrint("🚀 [ADD ATTACHMENT] جاري إرسال المرفقات إلى: $url");
//     debugPrint("🔑 [ADD ATTACHMENT] الـ Token المرفق: $_token");

//     try {
//       var request = http.MultipartRequest('POST', url);

//       // إضافة الـ Headers والتوكن الخاص بالمنظومة
//       request.headers.addAll({
//         'Accept': 'application/json',
//         if (_token != null) 'Authorization': 'Bearer $_token',
//       });

//       // إضافة الـ ID الخاص بالشكوى في الـ fields
//       request.fields['complaint_id'] = complaintId.toString();

//       // إضافة الملفات المحددة إلى المصفوفة المتوقعة بالسيرفر attachments[]
//       for (var file in files) {
//         if (file.bytes != null) {
//           request.files.add(http.MultipartFile.fromBytes(
//             'attachments[]',
//             file.bytes!,
//             filename: file.name,
//           ));
//         } else if (file.path != null) {
//           request.files.add(await http.MultipartFile.fromPath(
//             'attachments[]',
//             file.path!,
//             filename: file.name,
//           ));
//         }
//       }

//       // إرسال الطلب واستقبال الرد
//       var streamedResponse = await request.send();
//       var response = await http.Response.fromStream(streamedResponse);

//       debugPrint("⏱️ [ADD ATTACHMENT] كود الاستجابة: ${response.statusCode}");
//       debugPrint("📄 [ADD ATTACHMENT] محتوى الرد: ${response.body}");

//       final data = jsonDecode(response.body);

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         return data; // إرجاع الريسبونس الكامل (الذي يحتوي علىstatus و data والمرفقات الجديدة)
//       } else {
//         return {"status": false, "message": data['message'] ?? "فشل في رفع المرفقات"};
//       }
//     } catch (e) {
//       debugPrint("💥 [ADD ATTACHMENT] حدث خطأ أثناء عملية الرفع: $e");
//       return {"status": false, "message": "تعذر الاتصال بالسيرفر"};
//     }
//   }

//     // 🔟 📋 دالة جلب آخر 5 شكاوى مقدمة (GET)
//   static Future<List<dynamic>?> getLatest5Complaints() async {
//     final Uri url = Uri.parse("$baseUrl/Latest5Complains");

//     debugPrint("🚀 [LATEST COMPLAINTS] جاري جلب آخر الشكاوى من: $url");
    
//     try {
//       final response = await http.get(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           if (_token != null) 'Authorization': 'Bearer $_token',
//         },
//       );

//       debugPrint("⏱️ [LATEST COMPLAINTS] كود استجابة السيرفر: ${response.statusCode}");
//       debugPrint("📄 [LATEST COMPLAINTS] محتوى الرد: ${response.body}");

//       final data = jsonDecode(response.body);

//       // التحقق من نجاح الطلب ووجود بيانات
//       if (response.statusCode == 200 && data['status'] == true) {
//         return data['data']; // إرجاع قائمة الشكاوى مباشرة
//       } 
      
//       return []; // إرجاع قائمة فارغة في حال عدم وجود بيانات أو فشل الطلب
//     } catch (e) {
//       debugPrint("💥 [LATEST COMPLAINTS] حدث خطأ أثناء الاتصال: $e");
//       return null;
//     }
//   }




//   // 12️⃣ 📲 تحديث FCM Token
//   static Future<bool> updateFcmToken(String fcmToken) async {
//     final Uri url = Uri.parse("$baseUrl/update-fcm-token");
//     debugPrint("🚀 [FCM] جاري إرسال FCM Token إلى: $url");

//     try {
//       final response = await http.post(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           if (_token != null) 'Authorization': 'Bearer $_token',
//         },
//         body: jsonEncode({'fcm_token': fcmToken}),
//       );

//       debugPrint("⏱️ [FCM] كود الاستجابة: ${response.statusCode}");
//       debugPrint("📄 [FCM] محتوى الرد: ${response.body}");

//       return response.statusCode == 200 || response.statusCode == 201;
//     } catch (e) {
//       debugPrint("💥 [FCM] حدث خطأ أثناء إرسال FCM Token: $e");
//       return false;
//     }
//   }

//   // 13️⃣ 📩 جلب جميع الإشعارات
//   static Future<Map<String, dynamic>?> getAllNotifications() async {
//     final Uri url = Uri.parse("$baseUrl/all_Notification");
//     debugPrint("🚀 [NOTIFICATIONS] جاري جلب الإشعارات من: $url");

//     try {
//       final response = await http.get(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           if (_token != null) 'Authorization': 'Bearer $_token',
//         },
//       );

//       debugPrint("⏱️ [NOTIFICATIONS] كود الاستجابة: ${response.statusCode}");
//       debugPrint("📄 [NOTIFICATIONS] محتوى الرد: ${response.body}");

//       if (response.statusCode == 200) {
//         return jsonDecode(response.body);
//       }
//       return null;
//     } catch (e) {
//       debugPrint("💥 [NOTIFICATIONS] حدث خطأ: $e");
//       return null;
//     }
//   }

//   // 14️⃣ 👁️ تحديد إشعار معين كمقروء
//   // 14️⃣ 👁️ تحديد إشعار معين كمقروء
//   static Future<bool> markNotificationAsRead(String notificationId) async {
//     final Uri url = Uri.parse("$baseUrl/select_Notification/$notificationId");
//     debugPrint("🚀 [MARK READ] جاري تحديث الإشعار رقم: $notificationId");

//     try {
//       // جربي استخدام post إذا كان السيرفر يتطلب ذلك، أو ابقيه get حسب الـ Route باللارافيل
//       final response = await http.get(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           if (_token != null) 'Authorization': 'Bearer $_token',
//         },
//       );

//       debugPrint("⏱️ [MARK READ] كود الاستجابة: ${response.statusCode}");
//       debugPrint("📄 [MARK READ] محتوى الرد: ${response.body}"); // 👈 تمت إضافة طباعة الرد للتأكد
      
//       return response.statusCode == 200;
//     } catch (e) {
//       debugPrint("💥 [MARK READ] حدث خطأ: $e");
//       return false;
//     }
//   }

//   // 15️⃣ 🗑️ حذف إشعار محدد
//   static Future<bool> deleteNotification(String notificationId) async {
//     final Uri url = Uri.parse("$baseUrl/delete_notification/$notificationId");
//     debugPrint("🚀 [DELETE NOTIFICATION] جاري حذف الإشعار رقم: $notificationId");

//     try {
//       final response = await http.delete(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           if (_token != null) 'Authorization': 'Bearer $_token',
//         },
//       );

//       debugPrint("⏱️ [DELETE NOTIFICATION] كود الاستجابة: ${response.statusCode}");
//       return response.statusCode == 200;
//     } catch (e) {
//       debugPrint("💥 [DELETE NOTIFICATION] حدث خطأ: $e");
//       return false;
//     }
//   }

//   // 16️⃣ 🧹 حذف كافة الإشعارات
//   static Future<bool> deleteAllNotifications() async {
//     final Uri url = Uri.parse("$baseUrl/delete_all");
//     debugPrint("🚀 [DELETE ALL NOTIFICATIONS] جاري حذف جميع الإشعارات...");

//     try {
//       final response = await http.delete(
//         url,
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           if (_token != null) 'Authorization': 'Bearer $_token',
//         },
//       );

//       debugPrint("⏱️ [DELETE ALL NOTIFICATIONS] كود الاستجابة: ${response.statusCode}");
//       return response.statusCode == 200;
//     } catch (e) {
//       debugPrint("💥 [DELETE ALL NOTIFICATIONS] حدث خطأ: $e");
//       return false;
//     }
//   }
// }