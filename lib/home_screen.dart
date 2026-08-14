import 'package:complain_management/Complaint_Model.dart';
import 'package:complain_management/add_complaint_screen.dart';
import 'package:complain_management/notification_screen.dart';
import 'package:complain_management/profile_screen.dart';
import 'package:complain_management/my_complaints_screen.dart'; 
import 'package:complain_management/complaint_details_screen.dart'; 
import 'package:complain_management/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:get/get.dart'; // تأكدي من استيراد Get بالكامل للاستفادة من الميزات الديناميكية

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _isLoading = true;

  int _openedCount = 0;
  int _inProgressCount = 0;
  int _resolvedCount = 0;
  int _forwardedCount = 0;
  int _rejectedCount = 0;

  List<dynamic> _recentComplaints = []; 

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final statsResponse = await ApiService.getDashboardStats();
      
      if (statsResponse != null && statsResponse['status'] == true) {
        int opened = 0;
        int inProgress = 0;
        int resolved = 0;
        int forwarded = 0;
        int rejected = 0; 
    
        final List<dynamic> statsList = statsResponse['data'] ?? [];

        for (var item in statsList) {
  String status = item['status'] ?? '';
  int total = item['total'] ?? 0;

  if (status == 'new' || status == 'opened') {
    opened = total;
  } else if (status == 'in_progress' || status == 'under_review' || status == 'processing') { 
    // 👈 تم إضافة processing هنا لتصبح ضمن جاري العمل
    inProgress = total;
  } else if (status == 'completed' || status == 'resolved') {
    resolved = total;
  } else if (status == 'forwarded') {
    forwarded = total;
  } else if (status == 'rejected') {
    rejected = total;
  }
}

        _openedCount = opened;
        _inProgressCount = inProgress;
        _resolvedCount = resolved;
        _forwardedCount = forwarded;
        _rejectedCount = rejected;
      }

      final complaintsResponse = await ApiService.getLatest5Complaints();
      
      if (complaintsResponse != null) {
        _recentComplaints = complaintsResponse;
      } else {
        _recentComplaints = [];
      }

      setState(() {
        _isLoading = false;
      });

    } catch (e) {
      debugPrint(" خطأ عام أثناء تحديث بيانات الواجهة: $e");
      setState(() {
        _isLoading = false;
        _recentComplaints = []; 
      });
    }
  }

  Map<String, dynamic> _getStatusDetails(String status) {
  switch (status) {
    case 'new':
    case 'opened':
      return {'text': 'جديدة'.tr, 'color': const Color(0xFF0EA5E9)};
      
    case 'in_progress':
    case 'under_review':
    case 'processing': // 👈 إضافة processing هنا لتعرض نص "جاري العمل" ولون برتقالي
      return {'text': 'جاري العمل'.tr, 'color': const Color(0xFFF59E0B)};
      
    case 'completed':
    case 'resolved':
      return {'text': 'منجزة'.tr, 'color': const Color(0xFF10B981)};
    case 'forwarded':
      return {'text': 'محولة'.tr, 'color': const Color(0xFF6366F1)};
    case 'rejected':
      return {'text': 'مرفوضة'.tr, 'color': const Color(0xFFDC2626)};
    default:
      return {'text': 'عامة'.tr, 'color': const Color(0xFF94A3B8)};
  }
}

  @override
  Widget build(BuildContext context) {
    bool isArabic = Localizations.localeOf(context).languageCode == 'ar';
    // 🎭 كشف وضع الثيم الحالي (فاتح أو غامق)
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr, 
      child: Scaffold(
        // الخلفية العامة للشاشة تتغير تلقائياً حسب الثيم
        backgroundColor: Theme.of(context).scaffoldBackgroundColor, 
        
        bottomNavigationBar: Container(
          margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
          decoration: BoxDecoration(
            // شريط التنقل يصبح داكناً في الوضع الغامق
            color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(30), 
            boxShadow: [
              BoxShadow(
                color: isDarkMode ? Colors.black.withOpacity(0.3) : const Color(0xFF1E40AF).withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index; 
                });
              },
              type: BottomNavigationBarType.fixed,
              backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
              selectedItemColor: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF), 
              unselectedItemColor: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8), 
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, fontFamily: 'Cairo'),
              unselectedLabelStyle: const TextStyle(fontSize: 11, fontFamily: 'Cairo'),
              elevation: 0, 
              items: [
                BottomNavigationBarItem(
                  icon: _buildNavIcon(Icons.home_rounded, 0, isDarkMode),
                  label: 'الرئيسية'.tr,
                ),
                BottomNavigationBarItem(
                  icon: _buildNavIcon(Icons.assignment_rounded, 1, isDarkMode),
                  label: 'شكاويّ'.tr,
                ),
                BottomNavigationBarItem(
                  icon: _buildNavIcon(Icons.notifications_rounded, 2, isDarkMode),
                  label: 'الإشعارات'.tr,
                ),
                BottomNavigationBarItem(
                  icon: _buildNavIcon(Icons.person_rounded, 3, isDarkMode),
                  label: 'البروفايل'.tr,
                ),
              ],
            ),
          ),
        ),

        body: IndexedStack(
          index: _currentIndex,
          children: [
            // [Index 0] الشاشة الرئيسية
            _isLoading 
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF0EA5E9)))
            : RefreshIndicator(
                onRefresh: _loadDashboardData, 
                color: const Color(0xFF0EA5E9),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      ClipPath(
                        clipper: HomeWaveClipper(),
                        child: Container(
                          width: double.infinity,
                          height: MediaQuery.of(context).size.height * 0.28,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: isDarkMode
                                  ? [const Color(0xFF1E3A8A), const Color(0xFF0F172A)] // تدرج ليلي غامق
                                  : [const Color(0xFF1E40AF), const Color(0xFF0EA5E9)], // التدرج الأصلي الفاتح
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start, 
                              children: [
                                const SizedBox(height: 20),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.notifications_active, color: Colors.white, size: 28),
                                      onPressed: () {
                                        setState(() {
                                          _currentIndex = 2;
                                        });
                                      },
                                    ),
                                    Expanded( 
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end, 
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Expanded( 
                                            child: Text(
                                              'نظام شكاوى الكلية'.tr,
                                              textAlign: TextAlign.end, 
                                              style: const TextStyle(
                                                color: Colors.white, 
                                                fontSize: 18, 
                                                fontWeight: FontWeight.bold, 
                                                fontFamily: 'Cairo',
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.15),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.account_balance_rounded,
                                              color: Colors.white,
                                              size: 24,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // 📊 قسم الكروت الإحصائية المربوطة بالـ API
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: !isArabic, 
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start, 
                          children: [
                            _buildStatCard(title: "مرفوضة".tr, count: _rejectedCount.toString(), color: const Color(0xFFDC2626), isDarkMode: isDarkMode),
                            const SizedBox(width: 10),
                            _buildStatCard(title: "محولة للنائب الاداري".tr, count: _forwardedCount.toString(), color: const Color(0xFF6366F1), isDarkMode: isDarkMode),
                            const SizedBox(width: 10),
                            _buildStatCard(title: "المنجزة".tr, count: _resolvedCount.toString(), color: const Color(0xFF10B981), isDarkMode: isDarkMode),
                            const SizedBox(width: 10),
                            _buildStatCard(title: "جاري العمل".tr, count: _inProgressCount.toString(), color: const Color(0xFFF59E0B), isDarkMode: isDarkMode),
                            const SizedBox(width: 10),
                            _buildStatCard(title: "المفتوحة".tr, count: _openedCount.toString(), color: const Color(0xFF0EA5E9), isDarkMode: isDarkMode),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Wrap(
                          children: [
                            Text(
                              'تقديم شكوى جديدة حسب الفئة'.tr,
                              style: TextStyle(
                                color: isDarkMode ? Colors.white : const Color(0xFF1E293B), // تكييف لون النص الرئيسي
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          children: [
                            _buildCategoryCard(
                              title: "شكاوى لوجيستية".tr,
                              icon: Icons.maps_home_work_rounded,
                              gradientColors: isDarkMode 
                                  ? [const Color(0xFF1E3A8A), const Color(0xFF1D4ED8)]
                                  : [const Color(0xFF3B82F6), const Color(0xFF1D4ED8)],
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AddComplaintScreen(initialCategory: "شكاوى لوجيستية"),
                                ),
                              ),
                            ),
                            _buildCategoryCard(
                              title: "شكاوى تعليمية".tr,
                              icon: Icons.menu_book_rounded,
                              gradientColors: isDarkMode 
                                  ? [const Color(0xFF0369A1), const Color(0xFF0284C7)]
                                  : [const Color(0xFF0EA5E9), const Color(0xFF0369A1)],
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AddComplaintScreen(initialCategory: "شكاوى تعليمية"),
                                ),
                              ),
                            ),
                            _buildCategoryCard(
                              title: "شكاوى إدارية".tr,
                              icon: Icons.gavel_rounded,
                              gradientColors: isDarkMode 
                                  ? [const Color(0xFF0F766E), const Color(0xFF115E59)]
                                  : [const Color(0xFF14B8A6), const Color(0xFF0F766E)],
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AddComplaintScreen(initialCategory: "شكاوى إدارية"),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Align(
                          alignment: Get.locale?.languageCode == 'ar'
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Text(
                            'آخر الشكاوى المقدمة'.tr,
                            style: TextStyle(
                              color: isDarkMode ? Colors.white : const Color(0xFF1E293B), // تكييف لون النص الرئيسي الثاني
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _recentComplaints.isEmpty
                            ? Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Column(
                                  children: [
                                    const Icon(Icons.assignment_late_outlined, color: Colors.grey, size: 40),
                                    const SizedBox(height: 8),
                                    Text(
                                      "لم تقم بتقديم أي شكوى بعد".tr,
                                      style: const TextStyle(fontFamily: 'Cairo', color: Colors.grey, fontSize: 14),
                                    ),
                                  ],
                                ),
                              )
                            : Column(
                                children: _recentComplaints.map((item) {
                                  String typeEn = item['complaint_type'] ?? "";
                                  String typeAr = "عامة".tr;
                                  if (typeEn == "Logistics") typeAr = "لوجستية".tr;
                                  else if (typeEn == "Educational") typeAr = "تعليمية".tr;
                                  else if (typeEn == "Administrative") typeAr = "إدارية".tr;

                                  final statusDetails = _getStatusDetails(item['status'] ?? '');

                                  return _buildRecentComplaintCard(
                                    title: item['title'] ?? "بدون عنوان",
                                    category: typeAr,
                                    status: statusDetails['text'], 
                                    statusColor: statusDetails['color'],
                                    icon: Icons.assignment_rounded,
                                    isDarkMode: isDarkMode, // تمرير الثيم لكرت الشكاوى الأخيرة
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ComplaintDetailsScreen(
                                            complaint: Complaint.fromJson(item),
                                          ),
                                        ),
                                      );
                                    }
                                  );
                                }).toList(),
                              ),
                      ),
                      
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            
            const MyComplaintsScreen(), 
            NotificationsScreen(), 
            const ProfileScreen(), 
          ],
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData iconData, int index, bool isDarkMode) {
    bool isSelected = _currentIndex == index;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isSelected 
            ? (isDarkMode ? const Color(0xFF38BDF8).withOpacity(0.15) : const Color(0xFF1E40AF).withOpacity(0.1)) 
            : Colors.transparent,
        shape: BoxShape.circle,
      ),
      child: Icon(iconData, size: isSelected ? 26 : 24),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String count,
    required Color color,
    required bool isDarkMode,
  }) {
    return Container(
      width: 95, 
      height: 90,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        // لون الكروت الإحصائية في الوضع الغامق
        color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDarkMode ? const Color(0xFF334155) : const Color(0xFFF1F5F9), 
          width: 1.5
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(isDarkMode ? 0.15 : 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center, 
        children: [
          Text(
            count,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
              height: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B), 
              fontSize: 10, 
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard({
    required String title, 
    required IconData icon, 
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: gradientColors[1].withOpacity(0.25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap, 
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 30),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentComplaintCard({
    required String title,
    required String category,
    required String status,
    required Color statusColor,
    required IconData icon,
    required VoidCallback onTap,
    required bool isDarkMode,
  }) {
    final bool isArabic = Get.locale?.languageCode == 'ar';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        // كرت الشكوى يتغير لونه حسب وضع التطبيق
        color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap, 
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Directionality(
              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDarkMode ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF475569), size: 20),
                  ),
                  
                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, 
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDarkMode ? Colors.white : const Color(0xFF1E293B), 
                            fontSize: 13, 
                            fontWeight: FontWeight.bold, 
                            fontFamily: 'Cairo',
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          category,
                          style: const TextStyle(
                            color: Colors.grey, 
                            fontSize: 11, 
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: statusColor, 
                        fontSize: 11, 
                        fontWeight: FontWeight.bold, 
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 40);
    var controlPoint = Offset(size.width / 2, size.height + 15);
    var endPoint = Offset(size.width, size.height - 40);
    path.quadraticBezierTo(controlPoint.dx, controlPoint.dy, endPoint.dx, endPoint.dy);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}



// import 'package:complain_management/Complaint_Model.dart';
// import 'package:complain_management/add_complaint_screen.dart';
// import 'package:complain_management/notification_screen.dart';
// import 'package:complain_management/profile_screen.dart';
// import 'package:complain_management/my_complaints_screen.dart'; 
// import 'package:complain_management/complaint_details_screen.dart'; 
// import 'package:complain_management/services/api_service.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get_core/src/get_main.dart';
// import 'package:get/get_utils/src/extensions/internacionalization.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   int _currentIndex = 0;
//   bool _isLoading = true;

//   // متغيرات تخزين العدادات
//   int _openedCount = 0;
//   int _inProgressCount = 0;
//   int _resolvedCount = 0;
//   int _forwardedCount = 0;
//   int _rejectedCount = 0;

//   List<dynamic> _recentComplaints = []; // قائمة الشكاوى الأخيرة القادمة من السيرفر

//   @override
//   void initState() {
//     super.initState();
//     _loadDashboardData();
//   }

//   // 📊 دالة جلب الإحصائيات وآخر الشكاوى وتحديث الواجهة الرئيسية
//   Future<void> _loadDashboardData() async {
//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       // 1️⃣ جلب الإحصائيات (العدادات)
//       final statsResponse = await ApiService.getDashboardStats();
      
//       if (statsResponse != null && statsResponse['status'] == true) {
//         int opened = 0;
//         int inProgress = 0;
//         int resolved = 0;
//         int forwarded = 0;
//         int rejected = 0; 
    
//         final List<dynamic> statsList = statsResponse['data'] ?? [];

//         for (var item in statsList) {
//           String status = item['status'] ?? '';
//           int total = item['total'] ?? 0;

//           if (status == 'new') {
//             opened = total;
//           } else if (status == 'in_progress' || status == 'under_review') {
//             inProgress = total;
//           } else if (status == 'completed' || status == 'resolved') {
//             resolved = total;
//           } else if (status == 'forwarded') {
//             forwarded = total;
//           } else if (status == 'rejected') {
//             rejected = total;
//           }
//         }

//         _openedCount = opened;
//         _inProgressCount = inProgress;
//         _resolvedCount = resolved;
//         _forwardedCount = forwarded;
//         _rejectedCount = rejected;
//       }

//       // 2️⃣ جلب آخر 5 شكاوى (القائمة الجديدة)
//       final complaintsResponse = await ApiService.getLatest5Complaints();
      
//       if (complaintsResponse != null) {
//         _recentComplaints = complaintsResponse;
//       } else {
//         _recentComplaints = [];
//       }

//       setState(() {
//         _isLoading = false;
//       });

//     } catch (e) {
//       debugPrint(" خطأ عام أثناء تحديث بيانات الواجهة: $e");
//       setState(() {
//         _isLoading = false;
//         _recentComplaints = []; 
//       });
//     }
//   }

//   Map<String, dynamic> _getStatusDetails(String status) {
//     switch (status) {
//       case 'new':
//         return {'text': 'جديدة'.tr, 'color': const Color(0xFF0EA5E9)};
//       case 'in_progress':
//       case 'under_review':
//         return {'text': 'جاري العمل'.tr, 'color': const Color(0xFFF59E0B)};
//       case 'completed':
//       case 'resolved':
//         return {'text': 'منجزة'.tr, 'color': const Color(0xFF10B981)};
//       case 'forwarded':
//         return {'text': 'محولة'.tr, 'color': const Color(0xFF6366F1)};
//       case 'rejected':
//         return {'text': 'مرفوضة'.tr, 'color': const Color(0xFFDC2626)};
//       default:
//         return {'text': 'عامة'.tr, 'color': const Color(0xFF94A3B8)};
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // 🌟 خطوة أساسية: التحقق مما إذا كانت اللغة الحالية هي العربية لتطبيق الاتجاه الصحيح تلقائياً
//     // (يمكن استبدال الحظر التالي بـ Get.locale?.languageCode == 'ar' إذا كنت تستخدمين حزمة GetX)
//     bool isArabic = Localizations.localeOf(context).languageCode == 'ar';

//     return Directionality(
//       textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr, // 🛠️ فرض الاتجاه العام بناءً على اللغة
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF8FAFC), 
        
//         bottomNavigationBar: Container(
//           margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(30), 
//             boxShadow: [
//               BoxShadow(
//                 color: const Color(0xFF1E40AF).withOpacity(0.08),
//                 blurRadius: 20,
//                 offset: const Offset(0, 10),
//               ),
//             ],
//           ),
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(30),
//             child: BottomNavigationBar(
//               currentIndex: _currentIndex,
//               onTap: (index) {
//                 setState(() {
//                   _currentIndex = index; 
//                 });
//               },
//               type: BottomNavigationBarType.fixed,
//               backgroundColor: Colors.white,
//               selectedItemColor: const Color(0xFF1E40AF), 
//               unselectedItemColor: const Color(0xFF94A3B8), 
//               selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, fontFamily: 'Cairo'),
//               unselectedLabelStyle: const TextStyle(fontSize: 11, fontFamily: 'Cairo'),
//               elevation: 0, 
//               items: [
//                 BottomNavigationBarItem(
//                   icon: _buildNavIcon(Icons.home_rounded, 0),
//                   label: 'الرئيسية'.tr,
//                 ),
//                 BottomNavigationBarItem(
//                   icon: _buildNavIcon(Icons.assignment_rounded, 1),
//                   label: 'شكاويّ'.tr,
//                 ),
//                 BottomNavigationBarItem(
//                   icon: _buildNavIcon(Icons.notifications_rounded, 2),
//                   label: 'الإشعارات'.tr,
//                 ),
//                 BottomNavigationBarItem(
//                   icon: _buildNavIcon(Icons.person_rounded, 3),
//                   label: 'البروفايل'.tr,
//                 ),
//               ],
//             ),
//           ),
//         ),

//         body: IndexedStack(
//           index: _currentIndex,
//           children: [
//             // [Index 0] الشاشة الرئيسية
//             _isLoading 
//             ? const Center(child: CircularProgressIndicator(color: Color(0xFF0EA5E9)))
//             : RefreshIndicator(
//                 onRefresh: _loadDashboardData, 
//                 color: const Color(0xFF0EA5E9),
//                 child: SingleChildScrollView(
//                   physics: const AlwaysScrollableScrollPhysics(),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     children: [
//                       ClipPath(
//   clipper: HomeWaveClipper(),
//   child: Container(
//     width: double.infinity,
//     height: MediaQuery.of(context).size.height * 0.28,
//     decoration: const BoxDecoration(
//       gradient: LinearGradient(
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//         colors: [Color(0xFF1E40AF), Color(0xFF0EA5E9)],
//       ),
//     ),
//     child: Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 24),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.start, 
//         children: [
//           const SizedBox(height: 20),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               IconButton(
//                 icon: const Icon(Icons.notifications_active, color: Colors.white, size: 28),
//                 onPressed: () {
//                   setState(() {
//                     _currentIndex = 2;
//                   });
//                 },
//               ),
//               // الـ Row المسؤول عن العنوان والأيقونة التوضيحية
//               Expanded( // 🛠️ تم تغليف هذا الـ Row بـ Expanded لحماية العناصر من الـ Overflow في الشاشات الصغيرة
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.end, // للمحافظة على التموضع في نهاية السطر المقابل للإشعارات
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Expanded( // 🛠️ تم تغليف النص بـ Expanded ليأخذ المساحة المتاحة للترجمة الإنجليزية الطويلة وينزل سطر تلقائياً إذا لزم الأمر
//                       child: Text(
//                         'نظام شكاوى الكلية'.tr,
//                         textAlign: TextAlign.end, // لضمان محاذاة النص دائماً باتجاه الأيقونة التابعة له
//                         style: const TextStyle(
//                           color: Colors.white, 
//                           fontSize: 18, // تصغير بسيط جداً (من 20 إلى 18) ليعطي مرونة أكبر للترجمات
//                           fontWeight: FontWeight.bold, 
//                           fontFamily: 'Cairo',
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Container(
//                       padding: const EdgeInsets.all(8),
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.15),
//                         shape: BoxShape.circle,
//                       ),
//                       child: const Icon(
//                         Icons.account_balance_rounded,
//                         color: Colors.white,
//                         size: 24,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     ),
//   ),
// ),

//                       // 📊 قسم الكروت الإحصائية المربوطة بالـ API
//                       SingleChildScrollView(
//                         scrollDirection: Axis.horizontal,
//                         reverse: isArabic ? false : true, // 🛠️ جعل الـ reverse مرن بحسب اتجاه اللغة لمنع انقلاب ترتيب الكروت
//                         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.start, // 🛠️ مرن مع الـ Directionality الداخلي
//                           children: [
//                             _buildStatCard(title: "مرفوضة".tr, count: _rejectedCount.toString(), color: const Color(0xFFDC2626)),
//                             const SizedBox(width: 10),
//                             _buildStatCard(title: "محولة للنائب الاداري".tr, count: _forwardedCount.toString(), color: const Color(0xFF6366F1)),
//                             const SizedBox(width: 10),
//                             _buildStatCard(title: "المنجزة".tr, count: _resolvedCount.toString(), color: const Color(0xFF10B981)),
//                             const SizedBox(width: 10),
//                             _buildStatCard(title: "جاري العمل".tr, count: _inProgressCount.toString(), color: const Color(0xFFF59E0B)),
//                             const SizedBox(width: 10),
//                             _buildStatCard(title: "المفتوحة".tr, count: _openedCount.toString(), color: const Color(0xFF0EA5E9)),
//                           ],
//                         ),
//                       ),

//                       const SizedBox(height: 30),
//                            Padding(
//                             padding: EdgeInsets.symmetric(horizontal: 24),
//                             child: Wrap(
//                               // 🛠️ الـ Wrap يقوم بصف العناصر في البداية تلقائياً بحسب اتجاه اللغة (RTL/LTR)
//                               children: [
//                                 Text(
//                                   'تقديم شكوى جديدة حسب الفئة'.tr,
//                                   style: TextStyle(
//                                     color: Color(0xFF1E293B),
//                                     fontSize: 17,
//                                     fontWeight: FontWeight.bold,
//                                     fontFamily: 'Cairo',
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),

//                       const SizedBox(height: 12),

//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 20),
//                         child: GridView.count(
//                           shrinkWrap: true,
//                           physics: const NeverScrollableScrollPhysics(),
//                           crossAxisCount: 3,
//                           crossAxisSpacing: 12,
//                           mainAxisSpacing: 12,
//                           children: [
//                             _buildCategoryCard(
//                               title:  "شكاوى لوجيستية".tr,
//                               icon: Icons.maps_home_work_rounded,
//                               gradientColors: [const Color(0xFF3B82F6), const Color(0xFF1D4ED8)],
//                               onTap: () => Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) => const AddComplaintScreen(initialCategory: "شكاوى لوجيستية"),
//                                 ),
//                               ),
//                             ),
//                             _buildCategoryCard(
//                               title: "شكاوى تعليمية".tr,
//                               icon: Icons.menu_book_rounded,
//                               gradientColors: [const Color(0xFF0EA5E9), const Color(0xFF0369A1)],
//                               onTap: () => Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) => const AddComplaintScreen(initialCategory: "شكاوى تعليمية"),
//                                 ),
//                               ),
//                             ),
//                             _buildCategoryCard(
//                               title: "شكاوى إدارية".tr,
//                               icon: Icons.gavel_rounded,
//                               gradientColors: [const Color(0xFF14B8A6), const Color(0xFF0F766E)],
//                               onTap: () => Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) => const AddComplaintScreen(initialCategory: "شكاوى إدارية"),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),

//                       const SizedBox(height: 30),

//                        Padding(
//                             padding: const EdgeInsets.symmetric(horizontal: 24),
//                             child: Align(
//                               // 🛠️ تحديد التموضع بشكل صارم: يمين في العربي، ويسار في الإنجليزي
//                               alignment: Get.locale?.languageCode == 'ar'
//                                   ? Alignment.centerRight
//                                   : Alignment.centerLeft,
//                               child: Text(
//                                 'آخر الشكاوى المقدمة'.tr,
//                                 style: const TextStyle(
//                                   color: Color(0xFF1E293B),
//                                   fontSize: 17,
//                                   fontWeight: FontWeight.bold,
//                                   fontFamily: 'Cairo',
//                                 ),
//                               ),
//                             ),
//                           ),

//                       const SizedBox(height: 10),

//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 20),
//                         child: _recentComplaints.isEmpty
//                             ? Container(
//                                 width: double.infinity,
//                                 padding: const EdgeInsets.all(20),
//                                 decoration: BoxDecoration(
//                                   color: Colors.white,
//                                   borderRadius: BorderRadius.circular(18),
//                                 ),
//                                 child:  Column(
//                                   children: [
//                                     Icon(Icons.assignment_late_outlined, color: Colors.grey, size: 40),
//                                     SizedBox(height: 8),
//                                     Text(
//                                       "لم تقم بتقديم أي شكوى بعد".tr,
//                                       style: TextStyle(fontFamily: 'Cairo', color: Colors.grey, fontSize: 14),
//                                     ),
//                                   ],
//                                 ),
//                               )
//                             : Column(
//                                 children: _recentComplaints.map((item) {
//                                   String typeEn = item['complaint_type'] ?? "";
//                                   String typeAr = "عامة".tr;
//                                   if (typeEn == "Logistics") typeAr = "لوجستية".tr;
//                                   else if (typeEn == "Educational") typeAr = "تعليمية".tr;
//                                   else if (typeEn == "Administrative") typeAr = "إدارية".tr;

//                                   final statusDetails = _getStatusDetails(item['status'] ?? '');

//                                   return _buildRecentComplaintCard(
//                                     title: item['title'] ?? "بدون عنوان",
//                                     category: typeAr,
//                                     status: statusDetails['text'], 
//                                     statusColor: statusDetails['color'],
//                                     icon: Icons.assignment_rounded,
                                    
//                                     onTap: () {
//                                             Navigator.push(
//                                              context,
//                                              MaterialPageRoute(
//                                                builder: (context) =>
//                                                    ComplaintDetailsScreen(
//                                                      complaint: Complaint.fromJson(
//                                                        item,
//                                                      ),
//                                                    ),
//                                              ),
//                                            );
//                                         }
//                                   );
//                                 }).toList(),
//                               ),
//                       ),
                      
//                       const SizedBox(height: 40),
//                     ],
//                   ),
//                 ),
//               ),
            
//             const MyComplaintsScreen(), 
//             NotificationsScreen(), 
//             const ProfileScreen(), 
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildNavIcon(IconData iconData, int index) {
//     bool isSelected = _currentIndex == index;
//     return Container(
//       padding: const EdgeInsets.all(6),
//       decoration: BoxDecoration(
//         color: isSelected ? const Color(0xFF1E40AF).withOpacity(0.1) : Colors.transparent,
//         shape: BoxShape.circle,
//       ),
//       child: Icon(iconData, size: isSelected ? 26 : 24),
//     );
//   }

//   Widget _buildStatCard({
//     required String title,
//     required String count,
//     required Color color,
//   }) {
//     return Container(
//       width: 95, 
//       height: 90,
//       padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
//         boxShadow: [
//           BoxShadow(
//             color: color.withOpacity(0.06),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.center, 
//         children: [
//           Text(
//             count,
//             style: TextStyle(
//               color: color,
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               fontFamily: 'Cairo',
//               height: 1.2,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             title,
//             textAlign: TextAlign.center,
//             maxLines: 2,
//             overflow: TextOverflow.ellipsis,
//             style: const TextStyle(
//               color: Color(0xFF64748B), 
//               fontSize: 10, 
//               fontWeight: FontWeight.bold,
//               fontFamily: 'Cairo',
//               height: 1.2,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCategoryCard({
//     required String title, 
//     required IconData icon, 
//     required List<Color> gradientColors,
//     required VoidCallback onTap,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: gradientColors,
//         ),
//         borderRadius: BorderRadius.circular(22),
//         boxShadow: [
//           BoxShadow(
//             color: gradientColors[1].withOpacity(0.25),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(22),
//           onTap: onTap, 
//           child: Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(icon, color: Colors.white, size: 30),
//                 const SizedBox(height: 8),
//                 Text(
//                   title,
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 12,
//                     fontWeight: FontWeight.bold,
//                     fontFamily: 'Cairo',
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildRecentComplaintCard({
//     required String title,
//     required String category,
//     required String status,
//     required Color statusColor,
//     required IconData icon,
//     required VoidCallback onTap,
//   }) {
//     // 🛠️ فحص لغة التطبيق الحالية لمعرفة هل هي عربية أم لا
//     final bool isArabic = Get.locale?.languageCode == 'ar';

//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.02),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(18),
//           onTap: onTap, 
//           child: Padding(
//             padding: const EdgeInsets.all(14.0),
//             // 🛠️ استخدام Directionality لإجبار الكرت على احترام اتجاه اللغة الحالي
//             child: Directionality(
//               textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
//               child: Row(
//                 children: [
//                   // 1. الأيقونة (ستكون يميناً في العربي، ويساراً في الإنجليزي)
//                   Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: const BoxDecoration(
//                       color: Color(0xFFF1F5F9),
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(icon, color: const Color(0xFF475569), size: 20),
//                   ),
                  
//                   const SizedBox(width: 12),

//                   // 2. النصوص: العنوان والنوع (تلتصق بالأيقونة دائماً وتتحاذى حسب الاتجاه)
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start, 
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text(
//                           title,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           style: const TextStyle(
//                             color: Color(0xFF1E293B), 
//                             fontSize: 13, 
//                             fontWeight: FontWeight.bold, 
//                             fontFamily: 'Cairo',
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           category,
//                           style: const TextStyle(
//                             color: Colors.grey, 
//                             fontSize: 11, 
//                             fontFamily: 'Cairo',
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),

//                   const SizedBox(width: 12),

//                   // 3. حالة الشكوى "جديدة" (ستكون يساراً في العربي، ويميناً في الإنجليزي)
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                     decoration: BoxDecoration(
//                       color: statusColor.withOpacity(0.12),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Text(
//                       status,
//                       style: TextStyle(
//                         color: statusColor, 
//                         fontSize: 11, 
//                         fontWeight: FontWeight.bold, 
//                         fontFamily: 'Cairo',
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class HomeWaveClipper extends CustomClipper<Path> {
//   @override
//   Path getClip(Size size) {
//     var path = Path();
//     path.lineTo(0, size.height - 40);
//     var controlPoint = Offset(size.width / 2, size.height + 15);
//     var endPoint = Offset(size.width, size.height - 40);
//     path.quadraticBezierTo(controlPoint.dx, controlPoint.dy, endPoint.dx, endPoint.dy);
//     path.lineTo(size.width, 0);
//     path.close();
//     return path;
//   }

//   @override
//   bool shouldReclip(CustomClipper<Path> oldClipper) => false;
// }




