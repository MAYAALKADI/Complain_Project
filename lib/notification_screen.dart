import 'package:complain_management/Complaint_Model.dart';
import 'package:complain_management/complaint_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:complain_management/services/api_service.dart';


class NotificationModel {
  final String id;
  final String complaintId;
  final String title;
  final String description;
  final String time;
  bool isUnread;

  NotificationModel({
    required this.id,
    required this.complaintId,
    required this.title,
    required this.description,
    required this.time,
    required this.isUnread,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    bool unreadStatus = true;

    if (json['read_at'] != null) {
      unreadStatus = false;
    } else if (json['is_read'] == true || json['is_read'] == 1 || json['is_read'] == "1") {
      unreadStatus = false;
    } else if (json['data']?['is_read'] == true || json['data']?['is_read'] == 1) {
      unreadStatus = false;
    }

    String rawTitle = json['title'] ?? json['data']?['title'] ?? '';
    String rawDesc = json['message'] ?? json['data']?['body'] ?? '';

    return NotificationModel(
      id: json['id']?.toString() ?? '0',
      complaintId:json['complaint_id']?.toString() ?? '0',
      // complaintId: json['data']?['reference_number']?.toString() ?? json['data']?['complaint_id']?.toString() ?? '0',
      title: rawTitle.isEmpty ? 'new_notification'.tr : rawTitle,
      description: rawDesc,
      time: json['created_at'] ?? '',
      isUnread: unreadStatus,
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationModel> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    setState(() => _isLoading = true);
    final response = await ApiService.getAllNotifications();

    if (response != null) {
      final List rawList = response['all_notification'] ?? response['data'] ?? [];
      setState(() {
        _notifications = rawList.map((e) => NotificationModel.fromJson(e)).toList();
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  // 💡 4️⃣ دالة الانتقال لشاشة التفاصيل وقراءة الإشعار
  Future<void> _handleNotificationTap(NotificationModel item) async {
    // أ: تحديث حالة الإشعار كـ "مقروء" فوراً في الواجهة والسيرفر
    if (item.isUnread) {
      setState(() => item.isUnread = false);
      ApiService.markNotificationAsRead(item.id);
    }

    // ب: إذا لم يوجد رقم شكوى مرتبط، نتوقف هنا
    if (item.complaintId == '0' || item.complaintId.isEmpty) return;

    // ج: إظهار مؤشر تحميل أثناء جلب الشكوى
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // جلب بيانات الشكوى التفصيلية من API
      final complaintData = await ApiService.getComplaintDetails(item.complaintId);
      
      if (!mounted) return;
      Navigator.pop(context); // إغلاق مؤشر التحميل

      if (complaintData != null) {
        // تحويل البيانات لكائن Complaint أو تمرير الـ Map مباشرة حسب الـ Constructor للـ Screen
        final complaintObj = Complaint.fromJson(complaintData);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ComplaintDetailsScreen(complaint: Complaint.fromJson(complaintData),),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('error_loading_details'.tr)),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      debugPrint("Error opening complaint details: $e");
    }
  }

  Future<void> _deleteSingleNotification(String id, int index) async {
    final removedItem = _notifications[index];
    setState(() {
      _notifications.removeAt(index);
    });

    final success = await ApiService.deleteNotification(id);
    if (!success && mounted) {
      setState(() {
        _notifications.insert(index, removedItem);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('delete_failed'.tr)),
      );
    }
  }

  Future<void> _deleteAllNotifications() async {
    final success = await ApiService.deleteAllNotifications();
    if (success) {
      setState(() {
        _notifications.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Get.locale?.languageCode == 'ar';

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            // Header
            ClipPath(
              clipper: NotificationsWaveClipper(),
              child: Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.23,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDarkMode
                        ? [const Color(0xFF1E3A8A), const Color(0xFF0F172A)]
                        : [const Color(0xFF1E40AF), const Color(0xFF0EA5E9)],
                  ),
                ),
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 15),
                          const Icon(Icons.notifications_active_outlined, size: 40, color: Colors.white),
                          const SizedBox(height: 8),
                          Text(
                            'notifications'.tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_notifications.isNotEmpty)
                      PositionedDirectional(
                        top: 45,
                        end: 20,
                        child: IconButton(
                          icon: const Icon(Icons.delete_sweep_rounded, color: Colors.white, size: 26),
                          tooltip: 'delete_all'.tr,
                          onPressed: _deleteAllNotifications,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Body
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      color: const Color(0xFF1E40AF),
                      onRefresh: _fetchNotifications,
                      child: _notifications.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              itemCount: _notifications.length,
                              itemBuilder: (context, index) {
                                final item = _notifications[index];
                                return Dismissible(
                                  key: Key(item.id),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    alignment: isRtl ? Alignment.centerRight : Alignment.centerLeft,
                                    padding: const EdgeInsets.symmetric(horizontal: 20),
                                    margin: const EdgeInsets.only(bottom: 15),
                                    decoration: BoxDecoration(
                                      color: Colors.redAccent,
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: const Icon(Icons.delete_forever, color: Colors.white, size: 28),
                                  ),
                                  onDismissed: (_) => _deleteSingleNotification(item.id, index),
                                  child: _buildNotificationCard(item, index, isDarkMode),
                                );
                              },
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel item, int index, bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          // 💡 تم التعديل هنا لربط الضغط بدالة فتح الشكوى
          onTap: () => _handleNotificationTap(item),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: item.isUnread
                        ? const Color(0xFF0EA5E9).withOpacity(0.12)
                        : Colors.grey.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    item.isUnread ? Icons.notifications_active : Icons.notifications_none_rounded,
                    color: item.isUnread ? const Color(0xFF1E40AF) : Colors.grey,
                    size: 22,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
                          fontSize: 15,
                          fontWeight: item.isUnread ? FontWeight.bold : FontWeight.w600,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.description,
                        style: TextStyle(
                          color: isDarkMode ? const Color(0xFF94A3B8) : Colors.black54,
                          fontSize: 13,
                          height: 1.4,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.time,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                if (item.isUnread)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEF4444),
                      shape: BoxShape.circle,
                    ),
                  ),

                const SizedBox(width: 4),

                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22),
                  tooltip: 'delete_all'.tr,
                  onPressed: () => _deleteSingleNotification(item.id, index),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.25),
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.notifications_off_outlined, size: 70, color: Colors.grey.withOpacity(0.5)),
              const SizedBox(height: 15),
              Text(
                'no_notifications'.tr,
                style: const TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class NotificationsWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 35);
    var controlPoint = Offset(size.width / 2, size.height + 10);
    var endPoint = Offset(size.width, size.height - 35);
    path.quadraticBezierTo(controlPoint.dx, controlPoint.dy, endPoint.dx, endPoint.dy);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}



// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:complain_management/services/api_service.dart';

// class NotificationModel {
//   final String id;
//   final String complaintId;
//   final String title;
//   final String description;
//   final String time;
//   bool isUnread;

//   NotificationModel({
//     required this.id,
//     required this.complaintId,
//     required this.title,
//     required this.description,
//     required this.time,
//     required this.isUnread,
//   });

//   factory NotificationModel.fromJson(Map<String, dynamic> json) {
//     bool unreadStatus = true;

//     if (json['read_at'] != null) {
//       unreadStatus = false;
//     } else if (json['is_read'] == true || json['is_read'] == 1 || json['is_read'] == "1") {
//       unreadStatus = false;
//     } else if (json['data']?['is_read'] == true || json['data']?['is_read'] == 1) {
//       unreadStatus = false;
//     }

//     // 💡 دعم قراءة العنوان والوصف بحسب لغة السيرفر أو استخدام المفتاح الافتراضي
//     String rawTitle = json['title'] ?? json['data']?['title'] ?? '';
//     String rawDesc = json['message'] ?? json['data']?['body'] ?? '';

//     return NotificationModel(
//       id: json['id']?.toString() ?? '0',
//       complaintId: json['data']?['reference_number']?.toString() ?? '0',
//       title: rawTitle.isEmpty ? 'new_notification'.tr : rawTitle,
//       description: rawDesc,
//       time: json['created_at'] ?? '',
//       isUnread: unreadStatus,
//     );
//   }
// }

// class NotificationsScreen extends StatefulWidget {
//   const NotificationsScreen({super.key});

//   @override
//   State<NotificationsScreen> createState() => _NotificationsScreenState();
// }

// class _NotificationsScreenState extends State<NotificationsScreen> {
//   List<NotificationModel> _notifications = [];
//   bool _isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _fetchNotifications();
//   }

//   // 1️⃣ جلب الإشعارات
//   Future<void> _fetchNotifications() async {
//     setState(() => _isLoading = true);
//     final response = await ApiService.getAllNotifications();

//     if (response != null) {
//       final List rawList = response['all_notification'] ?? response['data'] ?? [];
//       setState(() {
//         _notifications = rawList.map((e) => NotificationModel.fromJson(e)).toList();
//         _isLoading = false;
//       });
//     } else {
//       setState(() => _isLoading = false);
//     }
//   }

//   // 2️⃣ حذف إشعار واحد
//   Future<void> _deleteSingleNotification(String id, int index) async {
//     final removedItem = _notifications[index];
//     setState(() {
//       _notifications.removeAt(index);
//     });

//     final success = await ApiService.deleteNotification(id);
//     if (!success && mounted) {
//       setState(() {
//         _notifications.insert(index, removedItem);
//       });
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('delete_failed'.tr)),
//       );
//     }
//   }

//   // 3️⃣ حذف الكل
//   Future<void> _deleteAllNotifications() async {
//     final success = await ApiService.deleteAllNotifications();
//     if (success) {
//       setState(() {
//         _notifications.clear();
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//     final isRtl = Get.locale?.languageCode == 'ar';

//     return Directionality(
//       textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr, // 👈 إجبار الاتجاه بناءً على لغة GetX
//       child: Scaffold(
//         backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//         body: Column(
//           children: [
//             // Header
//             ClipPath(
//               clipper: NotificationsWaveClipper(),
//               child: Container(
//                 width: double.infinity,
//                 height: MediaQuery.of(context).size.height * 0.23,
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topCenter,
//                     end: Alignment.bottomCenter,
//                     colors: isDarkMode
//                         ? [const Color(0xFF1E3A8A), const Color(0xFF0F172A)]
//                         : [const Color(0xFF1E40AF), const Color(0xFF0EA5E9)],
//                   ),
//                 ),
//                 child: Stack(
//                   children: [
//                     Align(
//                       alignment: Alignment.center,
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           const SizedBox(height: 15),
//                           const Icon(Icons.notifications_active_outlined, size: 40, color: Colors.white),
//                           const SizedBox(height: 8),
//                           Text(
//                             'notifications'.tr,
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontSize: 20,
//                               fontWeight: FontWeight.bold,
//                               fontFamily: 'Cairo',
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     if (_notifications.isNotEmpty)
//                       PositionedDirectional(
//                         top: 45,
//                         end: 20,
//                         child: IconButton(
//                           icon: const Icon(Icons.delete_sweep_rounded, color: Colors.white, size: 26),
//                           tooltip: 'delete_all'.tr,
//                           onPressed: _deleteAllNotifications,
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//             ),

//             // Body
//             Expanded(
//               child: _isLoading
//                   ? const Center(child: CircularProgressIndicator())
//                   : RefreshIndicator(
//                       color: const Color(0xFF1E40AF),
//                       onRefresh: _fetchNotifications,
//                       child: _notifications.isEmpty
//                           ? _buildEmptyState()
//                           : ListView.builder(
//                               physics: const AlwaysScrollableScrollPhysics(),
//                               padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
//                               itemCount: _notifications.length,
//                               itemBuilder: (context, index) {
//                                 final item = _notifications[index];
//                                 return Dismissible(
//                                   key: Key(item.id),
//                                   direction: DismissDirection.endToStart,
//                                   background: Container(
//                                     alignment: isRtl ? Alignment.centerRight : Alignment.centerLeft,
//                                     padding: const EdgeInsets.symmetric(horizontal: 20),
//                                     margin: const EdgeInsets.only(bottom: 15),
//                                     decoration: BoxDecoration(
//                                       color: Colors.redAccent,
//                                       borderRadius: BorderRadius.circular(18),
//                                     ),
//                                     child: const Icon(Icons.delete_forever, color: Colors.white, size: 28),
//                                   ),
//                                   onDismissed: (_) => _deleteSingleNotification(item.id, index),
//                                   child: _buildNotificationCard(item, index, isDarkMode),
//                                 );
//                               },
//                             ),
//                     ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildNotificationCard(NotificationModel item, int index, bool isDarkMode) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 15),
//       decoration: BoxDecoration(
//         color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(18),
//           onTap: () async {
//             if (item.isUnread) {
//               setState(() => item.isUnread = false);
//               await ApiService.markNotificationAsRead(item.id);
//             }
//           },
//           child: Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // 1️⃣ أيقونة الإشعار (تكون في البداية حسب اتجاه اللغة: يمين بالعربي، يسار بالإنكليزي)
//                 Container(
//                   padding: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     color: item.isUnread
//                         ? const Color(0xFF0EA5E9).withOpacity(0.12)
//                         : Colors.grey.withOpacity(0.1),
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(
//                     item.isUnread ? Icons.notifications_active : Icons.notifications_none_rounded,
//                     color: item.isUnread ? const Color(0xFF1E40AF) : Colors.grey,
//                     size: 22,
//                   ),
//                 ),

//                 const SizedBox(width: 12),

//                 // 2️⃣ تفاصيل النص (العنوان، الوصف، الوقت)
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         item.title,
//                         style: TextStyle(
//                           color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
//                           fontSize: 15,
//                           fontWeight: item.isUnread ? FontWeight.bold : FontWeight.w600,
//                           fontFamily: 'Cairo',
//                         ),
//                       ),
//                       const SizedBox(height: 6),
//                       Text(
//                         item.description,
//                         style: TextStyle(
//                           color: isDarkMode ? const Color(0xFF94A3B8) : Colors.black54,
//                           fontSize: 13,
//                           height: 1.4,
//                           fontFamily: 'Cairo',
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         item.time,
//                         style: const TextStyle(
//                           color: Colors.grey,
//                           fontSize: 11,
//                           fontFamily: 'Cairo',
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 const SizedBox(width: 8),

//                 // 3️⃣ نقطة عدم القراءة (تأتي قبل زر الحذف)
//                 if (item.isUnread)
//                   Container(
//                     margin: const EdgeInsets.only(top: 8),
//                     width: 8,
//                     height: 8,
//                     decoration: const BoxDecoration(
//                       color: Color(0xFFEF4444),
//                       shape: BoxShape.circle,
//                     ),
//                   ),

//                 const SizedBox(width: 4),

//                 // 4️⃣ زر الحذف (يكون في النهاية حسب اتجاه اللغة: يسار بالعربي، يمين بالإنكليزي)
//                 IconButton(
//                   padding: EdgeInsets.zero,
//                   constraints: const BoxConstraints(),
//                   icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22),
//                   tooltip: 'delete_all'.tr,
//                   onPressed: () => _deleteSingleNotification(item.id, index),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildEmptyState() {
//     return ListView(
//       physics: const AlwaysScrollableScrollPhysics(),
//       children: [
//         SizedBox(height: MediaQuery.of(context).size.height * 0.25),
//         Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.notifications_off_outlined, size: 70, color: Colors.grey.withOpacity(0.5)),
//               const SizedBox(height: 15),
//               Text(
//                 'no_notifications'.tr,
//                 style: const TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

// class NotificationsWaveClipper extends CustomClipper<Path> {
//   @override
//   Path getClip(Size size) {
//     var path = Path();
//     path.lineTo(0, size.height - 35);
//     var controlPoint = Offset(size.width / 2, size.height + 10);
//     var endPoint = Offset(size.width, size.height - 35);
//     path.quadraticBezierTo(controlPoint.dx, controlPoint.dy, endPoint.dx, endPoint.dy);
//     path.lineTo(size.width, 0);
//     path.close();
//     return path;
//   }

//   @override
//   bool shouldReclip(CustomClipper<Path> oldClipper) => false;
// }




// import 'package:flutter/material.dart';
// import 'package:complain_management/services/api_service.dart';

// class NotificationModel {
//   final String id;
//   final String complaintId;
//   final String title;
//   final String description;
//   final String time;
//   bool isUnread;

//   NotificationModel({
//     required this.id,
//     required this.complaintId,
//     required this.title,
//     required this.description,
//     required this.time,
//     required this.isUnread,
//   });

//   factory NotificationModel.fromJson(Map<String, dynamic> json) {
//   // فحص حالة القراءة بجميع الأشكال الممكنة من السيرفر
//   bool unreadStatus = true;

//   if (json['read_at'] != null) {
//     unreadStatus = false; // إذا كان هناك تاريخ قراءة فهو مقروء
//   } else if (json['is_read'] == true || json['is_read'] == 1 || json['is_read'] == "1") {
//     unreadStatus = false; // إذا كان المتغير يعبر عن أنه مقروء
//   } else if (json['data']?['is_read'] == true || json['data']?['is_read'] == 1) {
//     unreadStatus = false;
//   }

//   return NotificationModel(
//     id: json['id']?.toString() ?? '0',
//     complaintId: json['data']?['reference_number']?.toString() ?? '0',
//     title: json['title'] ?? json['data']?['title'] ?? 'إشعار جديد',
//     description: json['message'] ?? json['data']?['body'] ?? '',
//     time: json['created_at'] ?? '',
//     isUnread: unreadStatus,
//   );
// }
// }

// class NotificationsScreen extends StatefulWidget {
//   const NotificationsScreen({super.key});

//   @override
//   State<NotificationsScreen> createState() => _NotificationsScreenState();
// }

// class _NotificationsScreenState extends State<NotificationsScreen> {
//   List<NotificationModel> _notifications = [];
//   bool _isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _fetchNotifications();
//   }

//   // 1️⃣ جلب الإشعارات
//   Future<void> _fetchNotifications() async {
//     setState(() => _isLoading = true);
//     final response = await ApiService.getAllNotifications();

//     if (response != null) {
//       final List rawList = response['all_notification'] ?? response['data'] ?? [];
//       setState(() {
//         _notifications = rawList.map((e) => NotificationModel.fromJson(e)).toList();
//         _isLoading = false;
//       });
//     } else {
//       setState(() => _isLoading = false);
//     }
//   }

//   // 2️⃣ حذف إشعار واحد
//   Future<void> _deleteSingleNotification(String id, int index) async {
//     final removedItem = _notifications[index];
//     setState(() {
//       _notifications.removeAt(index);
//     });

//     final success = await ApiService.deleteNotification(id);
//     if (!success && mounted) {
//       // إرجاع العنصر في حال فشل الحذف بالسيرفر
//       setState(() {
//         _notifications.insert(index, removedItem);
//       });
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("تعذر حذف الإشعار من السيرفر")),
//       );
//     }
//   }

//   // 3️⃣ حذف الكل
//   Future<void> _deleteAllNotifications() async {
//     final success = await ApiService.deleteAllNotifications();
//     if (success) {
//       setState(() {
//         _notifications.clear();
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;

//     return Scaffold(
//       backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//       body: Column(
//         children: [
//           // Header
//           ClipPath(
//             clipper: NotificationsWaveClipper(),
//             child: Container(
//               width: double.infinity,
//               height: MediaQuery.of(context).size.height * 0.23,
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: isDarkMode
//                       ? [const Color(0xFF1E3A8A), const Color(0xFF0F172A)]
//                       : [const Color(0xFF1E40AF), const Color(0xFF0EA5E9)],
//                 ),
//               ),
//               child: Stack(
//                 children: [
//                   const Align(
//                     alignment: Alignment.center,
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         SizedBox(height: 15),
//                         Icon(Icons.notifications_active_outlined, size: 40, color: Colors.white),
//                         SizedBox(height: 8),
//                         Text(
//                           'الإشعارات',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                             fontFamily: 'Cairo',
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   if (_notifications.isNotEmpty)
//                     Positioned(
//                       top: 45,
//                       left: 20,
//                       child: IconButton(
//                         icon: const Icon(Icons.delete_sweep_rounded, color: Colors.white, size: 26),
//                         tooltip: "حذف كل الإشعارات",
//                         onPressed: _deleteAllNotifications,
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           ),

//           // Body
//           Expanded(
//             child: _isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : RefreshIndicator(
//                     color: const Color(0xFF1E40AF),
//                     onRefresh: _fetchNotifications,
//                     child: _notifications.isEmpty
//                         ? _buildEmptyState()
//                         : ListView.builder(
//                             physics: const AlwaysScrollableScrollPhysics(),
//                             padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
//                             itemCount: _notifications.length,
//                             itemBuilder: (context, index) {
//                               final item = _notifications[index];
//                               return Dismissible(
//                                 key: Key(item.id),
//                                 direction: DismissDirection.endToStart,
//                                 background: Container(
//                                   alignment: Alignment.centerLeft,
//                                   padding: const EdgeInsets.only(left: 20),
//                                   margin: const EdgeInsets.only(bottom: 15),
//                                   decoration: BoxDecoration(
//                                     color: Colors.redAccent,
//                                     borderRadius: BorderRadius.circular(18),
//                                   ),
//                                   child: const Icon(Icons.delete_forever, color: Colors.white, size: 28),
//                                 ),
//                                 onDismissed: (_) => _deleteSingleNotification(item.id, index),
//                                 child: _buildNotificationCard(item, index, isDarkMode),
//                               );
//                             },
//                           ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildNotificationCard(NotificationModel item, int index, bool isDarkMode) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 15),
//       decoration: BoxDecoration(
//         color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(18),
//           onTap: () async {
//             if (item.isUnread) {
//               setState(() => item.isUnread = false);
//               await ApiService.markNotificationAsRead(item.id);
//             }
//           },
//           child: Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // 🗑️ أزرار اليسار: أيقونة حذف الإشعار المحدد
//                 IconButton(
//                   icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22),
//                   tooltip: "حذف الإشعار",
//                   onPressed: () => _deleteSingleNotification(item.id, index),
//                 ),

//                 const SizedBox(width: 4),

//                 // 🔴 نقطة الإشعار غير المقروء
//                 if (item.isUnread)
//                   Container(
//                     margin: const EdgeInsets.only(top: 12),
//                     width: 8,
//                     height: 8,
//                     decoration: const BoxDecoration(
//                       color: Color(0xFFEF4444),
//                       shape: BoxShape.circle,
//                     ),
//                   ),

//                 const SizedBox(width: 8),

//                 // 📄 تفاصيل الإشعار
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     children: [
//                       Text(
//                         item.title,
//                         textDirection: TextDirection.rtl,
//                         style: TextStyle(
//                           color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
//                           fontSize: 15,
//                           fontWeight: item.isUnread ? FontWeight.bold : FontWeight.w600,
//                           fontFamily: 'Cairo',
//                         ),
//                       ),
//                       const SizedBox(height: 6),
//                       Text(
//                         item.description,
//                         textDirection: TextDirection.rtl,
//                         style: TextStyle(
//                           color: isDarkMode ? const Color(0xFF94A3B8) : Colors.black54,
//                           fontSize: 13,
//                           height: 1.4,
//                           fontFamily: 'Cairo',
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         item.time,
//                         textDirection: TextDirection.rtl,
//                         style: const TextStyle(
//                           color: Colors.grey,
//                           fontSize: 11,
//                           fontFamily: 'Cairo',
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 const SizedBox(width: 12),

//                 // 🔔 أيقونة نوع الإشعار
//                 Container(
//                   padding: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     color: item.isUnread
//                         ? const Color(0xFF0EA5E9).withOpacity(0.12)
//                         : Colors.grey.withOpacity(0.1),
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(
//                     item.isUnread ? Icons.notifications_active : Icons.notifications_none_rounded,
//                     color: item.isUnread ? const Color(0xFF1E40AF) : Colors.grey,
//                     size: 22,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildEmptyState() {
//     return ListView(
//       physics: const AlwaysScrollableScrollPhysics(),
//       children: [
//         SizedBox(height: MediaQuery.of(context).size.height * 0.25),
//         Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.notifications_off_outlined, size: 70, color: Colors.grey.withOpacity(0.5)),
//               const SizedBox(height: 15),
//               const Text(
//                 "لا توجد إشعارات حالياً",
//                 style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

// class NotificationsWaveClipper extends CustomClipper<Path> {
//   @override
//   Path getClip(Size size) {
//     var path = Path();
//     path.lineTo(0, size.height - 35);
//     var controlPoint = Offset(size.width / 2, size.height + 10);
//     var endPoint = Offset(size.width, size.height - 35);
//     path.quadraticBezierTo(controlPoint.dx, controlPoint.dy, endPoint.dx, endPoint.dy);
//     path.lineTo(size.width, 0);
//     path.close();
//     return path;
//   }

//   @override
//   bool shouldReclip(CustomClipper<Path> oldClipper) => false;
// }




