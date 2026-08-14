import 'package:complain_management/login_screen.dart'; 
import 'package:complain_management/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isPageLoading = true; 
  bool _isLogoutLoading = false; 
  
  String _name = "";
  String _email = "";
  String _universityId = ""; 
  String _errorMessage = "";

  @override
  void initState() {
    super.initState();
    _fetchProfileData(); 
  }

  Future<void> _fetchProfileData() async {
    final response = await ApiService.getProfile();

    if (response != null && response['status'] == true) {
      final userData = response['data'];
      setState(() {
        _name = userData['name'] ?? "لا يوجد اسم".tr;
        _email = userData['email'] ?? "لا يوجد بريد".tr;
        _universityId = userData['university_id']?.toString() ?? "غير متوفر".tr; 
        _isPageLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = response?['message'] ?? "فشل جلب بيانات الحساب".tr;
        _isPageLoading = false;
      });
    }
  }

  String _getInitials(String name) {
    if (name.isEmpty) return "U";
    List<String> nameParts = name.trim().split(RegExp(r'[\s_]+')); 
    if (nameParts.length >= 2) {
      return (nameParts[0][0] + nameParts[1][0]).toUpperCase(); 
    }
    return nameParts[0][0].toUpperCase(); 
  }

  Future<void> _handleLogout() async {
    setState(() => _isLogoutLoading = true);

    // ApiService.logout يقوم بتصفير الجلسة ومسح التوكن داخلياً
    await ApiService.logout();

    if (mounted) {
      setState(() => _isLogoutLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم تسجيل الخروج بنجاح'.tr), backgroundColor: Colors.green),
      );
      
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()), 
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      body: _isPageLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF0EA5E9)))
          : _errorMessage.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_errorMessage, style: const TextStyle(color: Colors.red, fontSize: 16)),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          setState(() => _isPageLoading = true);
                          _fetchProfileData();
                        },
                        child: Text("إعادة المحاولة".tr),
                      )
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          ClipPath(
                            clipper: ProfileWaveClipper(),
                            child: Container(
                              width: double.infinity,
                              height: MediaQuery.of(context).size.height * 0.45,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0xFF1E40AF), Color(0xFF0EA5E9)],
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 20),
                                  Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 4,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 15,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: CircleAvatar(
                                      radius: 55,
                                      backgroundColor: Colors.white24,
                                      child: Text(
                                        _getInitials(_name),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 36,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 15),
                                  Text(
                                    'الملف الشخصي للطالب'.tr,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          Positioned(
                            top: 0,
                            right: isRtl ? 15 : null,
                            left: isRtl ? null : 15,
                            child: SafeArea(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.translate_rounded,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                  onPressed: () async {
                                    final prefs = await SharedPreferences.getInstance();
                                    if (Get.locale?.languageCode == 'ar') {
                                      Get.updateLocale(const Locale('en'));
                                      await prefs.setString('language_code', 'en');
                                    } else {
                                      Get.updateLocale(const Locale('ar'));
                                      await prefs.setString('language_code', 'ar');
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),

                          Positioned(
                            top: 0,
                            right: isRtl ? null : 15, 
                            left: isRtl ? 15 : null, 
                            child: SafeArea(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: Icon(
                                    Get.isDarkMode
                                        ? Icons.dark_mode_rounded
                                        : Icons.light_mode_rounded,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                  onPressed: () async {
                                    final prefs = await SharedPreferences.getInstance();

                                    if (Get.isDarkMode) {
                                      Get.changeThemeMode(ThemeMode.light);
                                      await prefs.setBool('is_dark_mode', false);
                                    } else {
                                      Get.changeThemeMode(ThemeMode.dark);
                                      await prefs.setBool('is_dark_mode', true);
                                    }

                                    setState(() {});
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        child: Column(
                          children: [
                            _buildInfoCard(
                              icon: Icons.person_outline,
                              title: "الاسم الكامل".tr, 
                              value: _name, 
                            ),
                            const SizedBox(height: 15),
                            _buildInfoCard(
                              icon: Icons.email_outlined,
                              title: "عنوان البريد الإلكتروني".tr, 
                              value: _email, 
                            ),
                            const SizedBox(height: 15),
                            _buildInfoCard(
                              icon: Icons.school_outlined, 
                              title: "الرقم الجامعي".tr, 
                              value: _universityId, 
                            ),

                            const SizedBox(height: 45),

                            _isLogoutLoading
                                ? const CircularProgressIndicator(color: Color(0xFF0EA5E9))
                                : ElevatedButton(
                                    onPressed: _handleLogout, 
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF0EA5E9), 
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(double.infinity, 55),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                      elevation: 4,
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.logout_rounded, color: Colors.white),
                                        const SizedBox(width: 10),
                                        Text(
                                          'تسجيل الخروج'.tr, 
                                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildInfoCard({required IconData icon, required String title, required String value}) {
    final isDark = Get.isDarkMode;
    final cardColor = Theme.of(context).cardColor;
    final textColor = isDark ? Colors.white : const Color(0xFF1E293B);
    final subtitleColor = isDark ? Colors.grey[400] : Colors.grey;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20), 
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.3) : Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF0EA5E9).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF1E40AF), size: 24),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: subtitleColor, fontSize: 13, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 50);
    var controlPoint = Offset(size.width / 2, size.height + 15);
    var endPoint = Offset(size.width, size.height - 50);
    path.quadraticBezierTo(controlPoint.dx, controlPoint.dy, endPoint.dx, endPoint.dy);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }
  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}






// import 'package:complain_management/login_screen.dart'; 
// import 'package:complain_management/services/api_service.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});

//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }

// class _ProfileScreenState extends State<ProfileScreen> {
//   bool _isPageLoading = true; 
//   bool _isLogoutLoading = false; 
  
//   String _name = "";
//   String _email = "";
//   String _universityId = ""; 
//   String _errorMessage = "";

//   @override
//   void initState() {
//     super.initState();
//     _fetchProfileData(); 
//   }

//   Future<void> _fetchProfileData() async {
//     final response = await ApiService.getProfile();

//     if (response != null && response['status'] == true) {
//       final userData = response['data'];
//       setState(() {
//         _name = userData['name'] ?? "لا يوجد اسم".tr;
//         _email = userData['email'] ?? "لا يوجد بريد".tr;
//         _universityId = userData['university_id']?.toString() ?? "غير متوفر".tr; 
//         _isPageLoading = false;
//       });
//     } else {
//       setState(() {
//         _errorMessage = response?['message'] ?? "فشل جلب بيانات الحساب".tr;
//         _isPageLoading = false;
//       });
//     }
//   }

//   String _getInitials(String name) {
//     if (name.isEmpty) return "U";
//     List<String> nameParts = name.trim().split(RegExp(r'[\s_]+')); 
//     if (nameParts.length >= 2) {
//       return (nameParts[0][0] + nameParts[1][0]).toUpperCase(); 
//     }
//     return nameParts[0][0].toUpperCase(); 
//   }


//   Future<void> _handleLogout() async {
//     setState(() => _isLogoutLoading = true);

//     final response = await ApiService.logout();

//     setState(() => _isLogoutLoading = false);

//     if (response != null) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('تم تسجيل الخروج بنجاح'.tr), backgroundColor: Colors.green),
//         );
        
//         Navigator.of(context).pushAndRemoveUntil(
//           MaterialPageRoute(builder: (context) => const LoginScreen()), 
//           (route) => false,
//         );
//       }
//     } else {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('حدث خطأ ما أثناء تسجيل الخروج'.tr), backgroundColor: Colors.redAccent),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // 🌍 تحديد اتجاه اللغة الحالي للواجهة
//     final isRtl = Directionality.of(context) == TextDirection.rtl;

//     return Scaffold(
//       body: _isPageLoading
//           ? const Center(child: CircularProgressIndicator(color: Color(0xFF0EA5E9)))
//           : _errorMessage.isNotEmpty
//               ? Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(_errorMessage, style: const TextStyle(color: Colors.red, fontSize: 16)),
//                       const SizedBox(height: 10),
//                       ElevatedButton(
//                         onPressed: () {
//                           setState(() => _isPageLoading = true);
//                           _fetchProfileData();
//                         },
//                         child: Text("إعادة المحاولة".tr),
//                       )
//                     ],
//                   ),
//                 )
//               : SingleChildScrollView(
//                   child: Column(
//                     children: [
//                       Stack(
//                         children: [
//                           ClipPath(
//                             clipper: ProfileWaveClipper(),
//                             child: Container(
//                               width: double.infinity,
//                               height: MediaQuery.of(context).size.height * 0.45,
//                               decoration: const BoxDecoration(
//                                 gradient: LinearGradient(
//                                   begin: Alignment.topCenter,
//                                   end: Alignment.bottomCenter,
//                                   colors: [Color(0xFF1E40AF), Color(0xFF0EA5E9)],
//                                 ),
//                               ),
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   const SizedBox(height: 20),
//                                   Container(
//                                     decoration: BoxDecoration(
//                                       shape: BoxShape.circle,
//                                       border: Border.all(
//                                         color: Colors.white,
//                                         width: 4,
//                                       ),
//                                       boxShadow: [
//                                         BoxShadow(
//                                           color: Colors.black.withOpacity(0.2),
//                                           blurRadius: 15,
//                                           offset: const Offset(0, 8),
//                                         ),
//                                       ],
//                                     ),
//                                     child: CircleAvatar(
//                                       radius: 55,
//                                       backgroundColor: Colors.white24,
//                                       child: Text(
//                                         _getInitials(_name),
//                                         style: const TextStyle(
//                                           color: Colors.white,
//                                           fontSize: 36,
//                                           fontWeight: FontWeight.bold,
//                                           letterSpacing: 1,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                   const SizedBox(height: 15),
//                                   Text(
//                                     'الملف الشخصي للطالب'.tr,
//                                     style: const TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 24,
//                                       fontWeight: FontWeight.bold,
//                                       letterSpacing: 0.5,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),

//                           // 🔄 زر أيقونة تغيير اللغة
//                           Positioned(
//                             top: 0,
//                             right: isRtl ? 15 : null,
//                             left: isRtl ? null : 15,
//                             child: SafeArea(
//                               child: Container(
//                                 decoration: BoxDecoration(
//                                   color: Colors.white.withOpacity(0.15),
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: IconButton(
//                                   icon: const Icon(
//                                     Icons.translate_rounded,
//                                     color: Colors.white,
//                                     size: 24,
//                                   ),
//                                   onPressed: () async {
//                                     final prefs = await SharedPreferences.getInstance();
//                                     if (Get.locale?.languageCode == 'ar') {
//                                       Get.updateLocale(const Locale('en'));
//                                       await prefs.setString('language_code', 'en');
//                                     } else {
//                                       Get.updateLocale(const Locale('ar'));
//                                       await prefs.setString('language_code', 'ar');
//                                     }
//                                   },
//                                 ),
//                               ),
//                             ),
//                           ),

//                           // 🌙 زر أيقونة تغيير الثيم (مقابل لزر اللغة تماماً)
//                           Positioned(
//                             top: 0,
//                             right: isRtl ? null : 15, 
//                             left: isRtl ? 15 : null, 
//                             child: SafeArea(
//                               child: Container(
//                                 decoration: BoxDecoration(
//                                   color: Colors.white.withOpacity(0.15),
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: IconButton(
//                                   icon: Icon(
//                                     Get.isDarkMode
//                                         ? Icons.dark_mode_rounded
//                                         : Icons.light_mode_rounded,
//                                     color: Colors.white,
//                                     size: 24,
//                                   ),
//                                   onPressed: () async {
//                                     final prefs = await SharedPreferences.getInstance();

//                                     if (Get.isDarkMode) {
//                                       Get.changeThemeMode(ThemeMode.light);
//                                       await prefs.setBool('is_dark_mode', false);
//                                     } else {
//                                       Get.changeThemeMode(ThemeMode.dark);
//                                       await prefs.setBool('is_dark_mode', true);
//                                     }

//                                     setState(() {});
//                                   },
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),

//                       const SizedBox(height: 10),

//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 30),
//                         child: Column(
//                           children: [
//                             _buildInfoCard(
//                               icon: Icons.person_outline,
//                               title: "الاسم الكامل".tr, 
//                               value: _name, 
//                             ),
//                             const SizedBox(height: 15),
//                             _buildInfoCard(
//                               icon: Icons.email_outlined,
//                               title: "عنوان البريد الإلكتروني".tr, 
//                               value: _email, 
//                             ),
//                             const SizedBox(height: 15),
//                             _buildInfoCard(
//                               icon: Icons.school_outlined, 
//                               title: "الرقم الجامعي".tr, 
//                               value: _universityId, 
//                             ),

//                             const SizedBox(height: 45),

//                             // 🛑 زر تسجيل الخروج
//                             _isLogoutLoading
//                                 ? const CircularProgressIndicator(color: Color(0xFF0EA5E9))
//                                 : ElevatedButton(
//                                     onPressed: _handleLogout, 
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor: const Color(0xFF0EA5E9), 
//                                       foregroundColor: Colors.white,
//                                       minimumSize: const Size(double.infinity, 55),
//                                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
//                                       elevation: 4,
//                                     ),
//                                     child: Row(
//                                       mainAxisAlignment: MainAxisAlignment.center,
//                                       children: [
//                                         const Icon(Icons.logout_rounded, color: Colors.white),
//                                         const SizedBox(width: 10),
//                                         Text(
//                                           'تسجيل الخروج'.tr, 
//                                           style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                             const SizedBox(height: 30),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//     );
//   }

//   Widget _buildInfoCard({required IconData icon, required String title, required String value}) {
//     // 🎨 استدعاء الألوان الديناميكية من الثيم الحالي للتطبيق
//     final isDark = Get.isDarkMode;
//     final cardColor = Theme.of(context).cardColor;
//     final textColor = isDark ? Colors.white : const Color(0xFF1E293B);
//     final subtitleColor = isDark ? Colors.grey[400] : Colors.grey;

//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
//       decoration: BoxDecoration(
//         color: cardColor, // 🌟 يتغير تلقائياً حسب الثيم
//         borderRadius: BorderRadius.circular(20), 
//         boxShadow: [
//           BoxShadow(
//             color: isDark ? Colors.black.withOpacity(0.3) : Colors.black.withOpacity(0.04),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               color: const Color(0xFF0EA5E9).withOpacity(0.1),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(icon, color: const Color(0xFF1E40AF), size: 24),
//           ),
//           const SizedBox(width: 20),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: TextStyle(color: subtitleColor, fontSize: 13, fontWeight: FontWeight.w500),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   value,
//                   style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class ProfileWaveClipper extends CustomClipper<Path> {
//   @override
//   Path getClip(Size size) {
//     var path = Path();
//     path.lineTo(0, size.height - 50);
//     var controlPoint = Offset(size.width / 2, size.height + 15);
//     var endPoint = Offset(size.width, size.height - 50);
//     path.quadraticBezierTo(controlPoint.dx, controlPoint.dy, endPoint.dx, endPoint.dy);
//     path.lineTo(size.width, 0);
//     path.close();
//     return path;
//   }
//   @override
//   bool shouldReclip(CustomClipper<Path> oldClipper) => false;
// }




