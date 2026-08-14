import 'package:complain_management/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 🎭 التحقق مما إذا كان التطبيق في الوضع الغامق حالياً
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          // 🌊 تغيير التدرج اللوني للخلفية ديناميكياً بناءً على الثيم
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDarkMode
                ? [
                    const Color(0xFF0F172A), // رمادي داكن جداً (Slate 900)
                    const Color(0xFF1E293B), // رمادي داكن (Slate 800)
                  ]
                : [
                    const Color(0xFF1E40AF), // الأزرق الملكي الأصلي
                    const Color(0xFF0369A1), // الأزرق الفاتح الأصلي
                  ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween, 
            children: [
              const SizedBox(height: 20), 

              // 🏛️ القسم العلوي: الشعار الرسمي وعنوان الكلية
              Column(
                children: [
                  // 🎯 الشعار الرسمي مع تأثير دائري متجاوب مع الثيم
                  Container(
                    width: 140,
                    height: 140,
                    padding: const EdgeInsets.all(8), 
                    decoration: BoxDecoration(
                      // تغيير خلفية إطار الشعار ليتناسب مع الوضع الغامق والفاتح
                      color: isDarkMode ? const Color(0xFF334155) : Colors.white, 
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDarkMode ? 0.4 : 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/college_logo.png',
                        fit: BoxFit.contain, 
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  
                  Text(
                    'كلية الهندسة المعلوماتية'.tr,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white, // يبقى أبيض ليتناسق مع كِلا التدرجين الداكن والفاتح
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  
                  Text(
                    'نظام إدارة ومتابعة الشكاوي الإلكتروني'.tr,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.85),
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),

              // 🎯 القسم الأوسط: زر الدخول المتجاوب
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 35),
                child: Column(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        // 🌟 في الوضع الفاتح: زر أبيض بنص أزرق | في الوضع الغامق: زر أزرق بنص أبيض
                        backgroundColor: isDarkMode ? const Color(0xFF2563EB) : Colors.white, 
                        foregroundColor: isDarkMode ? Colors.white : const Color(0xFF1E40AF), 
                        minimumSize: const Size(double.infinity, 55), 
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15), 
                        ),
                        elevation: isDarkMode ? 2 : 4,
                      ),
                      child: Text(
                        'أهلاً و سهلاً بكم'.tr,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 180),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// import 'package:complain_management/login_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class WelcomeScreen extends StatelessWidget {
//   const WelcomeScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [
//               Color(0xFF1E40AF), 
//               Color(0xFF0369A1), 
//             ],
//           ),
//         ),
//         child: SafeArea(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween, 
//             children: [
//               const SizedBox(height: 20), 

//               // 🏛️ القسم العلوي: الشعار الرسمي وعنوان الكلية
//               Column(
//                 children: [
//                   // 🎯 هنا تم استبدال الأيقونة بشعار الكلية الرسمي مع تأثير دائري احترافي
//                   Container(
//                     width: 140,
//                     height: 140,
//                     padding: const EdgeInsets.all(8), // إطار خفيف حول الشعار
//                     decoration: BoxDecoration(
//                       color: Colors.white, // خلفية بيضاء لتبرز تفاصيل الشعار الدائري الأسود
//                       shape: BoxShape.circle,
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.2),
//                           blurRadius: 10,
//                           offset: const Offset(0, 4),
//                         ),
//                       ],
//                     ),
//                     child: ClipOval(
//                       child: Image.asset(
//                         'assets/college_logo.png',
//                         fit: Alignment.center == null ? BoxFit.cover : BoxFit.contain, // لضمان ظهور الشعار كاملاً ومطابقاً لأبعاد الدائرة
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 25),
                  
//                    Text(
//                     'كلية الهندسة المعلوماتية'.tr,
//                     style: TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 10),
                  
//                   Text(
//                     'نظام إدارة ومتابعة الشكاوي الإلكتروني'.tr,
//                     style: TextStyle(
//                       fontSize: 16,
//                       color: Colors.white.withOpacity(0.85),
//                       fontWeight: FontWeight.w500,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ],
//               ),

//               // 🎯 القسم الأوسط: زر الدخول
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 35),
//                 child: Column(
//                   children: [
//                     ElevatedButton(
//                       onPressed: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(builder: (context) => LoginScreen()),
//                         );
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.white, 
//                         foregroundColor: const Color(0xFF1E40AF), 
//                         minimumSize: const Size(double.infinity, 55), 
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(15), 
//                         ),
//                         elevation: 4,
//                       ),
//                       child:  Text(
//                         'أهلاً و سهلاً بكم'.tr,
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 180),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


