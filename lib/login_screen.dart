import 'package:complain_management/otp_screen.dart';
import 'package:complain_management/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool isPasswordHidden = true;
  bool isLoading = false;

  Future<void> handleLogin() async {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('الرجاء إدخال البريد الإلكتروني وكلمة المرور'.tr)),
      );
      return;
    }

    setState(() => isLoading = true); 

    final response = await ApiService.login(email, password);

    setState(() => isLoading = false); 

    if (response != null && (response['status'] == 1 || response['status'] == true || response['token'] != null)) {
      
      // 1️⃣ إرسال كود الـ OTP فوراً بعد أخذ الـ Token
      await ApiService.resendCode();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('تم تسجيل الدخول، يرجى إدخال رمز التحقق المرسل بريدياً'.tr), backgroundColor: Colors.blue),
        );
        
        // 2️⃣ الانتقال لشاشة الـ OtpScreen مباشرة
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const OtpScreen()),
        );
      }
    } else {
      String errorMsg = response?['message'] ?? "فشل تسجيل الدخول، يرجى التحقق من البيانات".tr;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            ClipPath(
              clipper: WaveClipper(),
              child: Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.75,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDarkMode
                        ? [const Color(0xFF1E3A8A), const Color(0xFF0F172A)]
                        : [const Color(0xFF1E40AF), const Color(0xFF0EA5E9)],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                     Text(
                      'Login'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 40),

                    buildTextField(
                      Icons.email,
                      "Enter Your Email".tr,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      isDarkMode: isDarkMode,
                    ),

                    const SizedBox(height: 20),

                    buildTextField(
                      Icons.lock_outline,
                      "************",
                      controller: _passwordController,
                      isPassword: true,
                      isDarkMode: isDarkMode,
                    ),

                    const SizedBox(height: 30),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : ElevatedButton(
                              onPressed: handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isDarkMode ? const Color(0xFF2563EB) : const Color(0xFF0EA5E9),
                                minimumSize: const Size(double.infinity, 55),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                elevation: 5,
                              ),
                              child: Text(
                                'Login'.tr,
                                style: const TextStyle(color: Colors.white, fontSize: 20),
                              ),
                            ),
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () {},
                  child: Text(
                    'Forgot your password?'.tr,
                    style: TextStyle(color: isDarkMode ? Colors.blue[300] : const Color(0xFF0EA5E9)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTextField(
    IconData icon,
    String hint, {
    required TextEditingController controller,
    required bool isDarkMode,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? isPasswordHidden : false,
        keyboardType: keyboardType,
        style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87),
        decoration: InputDecoration(
          fillColor: isDarkMode ? Colors.grey[850] : Colors.white,
          filled: true,
          hintText: hint,
          hintStyle: TextStyle(color: isDarkMode ? Colors.white54 : Colors.grey),
          prefixIcon: Icon(icon, color: isDarkMode ? Colors.white70 : Colors.grey),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    isPasswordHidden ? Icons.visibility_off : Icons.visibility,
                    color: isDarkMode ? Colors.white70 : Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      isPasswordHidden = !isPasswordHidden;
                    });
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 80);

    var firstStart = Offset(size.width / 4, size.height);
    var firstEnd = Offset(size.width / 2.25, size.height - 50);
    path.quadraticBezierTo(firstStart.dx, firstStart.dy, firstEnd.dx, firstEnd.dy);

    var secondStart = Offset(size.width - (size.width / 3.24), size.height - 120);
    var secondEnd = Offset(size.width, size.height - 20);
    path.quadraticBezierTo(secondStart.dx, secondStart.dy, secondEnd.dx, secondEnd.dy);

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}



// import 'package:complain_management/NotificationPermissionScreen.dart';
// import 'package:complain_management/home_screen.dart';
// import 'package:complain_management/otp_screen.dart';
// import 'package:complain_management/services/api_service.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();

//   bool isPasswordHidden = true;
//   bool isLoading = false;

//   Future<void> handleLogin() async {
//     final String email = _emailController.text.trim();
//     final String password = _passwordController.text.trim();

//     if (email.isEmpty || password.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//          SnackBar(content: Text('الرجاء إدخال البريد الإلكتروني وكلمة المرور'.tr)),
//       );
//       return;
//     }

//     setState(() => isLoading = true); 

//     final response = await ApiService.login(email, password);

//     setState(() => isLoading = false); 

//     if (response != null && (response['status'] == 1 || response['status'] == true || response['token'] != null)) {
      
//       // 1️⃣ إرسال كود الـ OTP فوراً بعد أخذ الـ Token
//       await ApiService.resendCode();

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//            SnackBar(content: Text('تم تسجيل الدخول، يرجى إدخال رمز التحقق المرسل بريدياً'.tr), backgroundColor: Colors.blue),
//         );
        
//         // 2️⃣ الانتقال لشاشة الـ OtpScreen مباشرة
//         Navigator.of(context).push(
//           MaterialPageRoute(builder: (context) => const OtpScreen()),
//         );
//       }
//     } else {
//       String errorMsg = response?['message'] ?? "فشل تسجيل الدخول، يرجى التحقق من البيانات".tr;
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(errorMsg), backgroundColor: Colors.redAccent),
//         );
//       }
//     }
//   }

//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     // 🎭 كشف وضع الثيم الحالي
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;

//     return Scaffold(
//       // خلفية متجاوبة
//       backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             ClipPath(
//               clipper: WaveClipper(),
//               child: Container(
//                 width: double.infinity,
//                 height: MediaQuery.of(context).size.height * 0.75,
//                 decoration: BoxDecoration(
//                   // 🌊 تدرج لوني ديناميكي للوضع الغامق والفاتح
//                   gradient: LinearGradient(
//                     begin: Alignment.topCenter,
//                     end: Alignment.bottomCenter,
//                     colors: isDarkMode
//                         ? [const Color(0xFF1E3A8A), const Color(0xFF0F172A)] // ألوان غامقة
//                         : [const Color(0xFF1E40AF), const Color(0xFF0EA5E9)], // ألوان الأصلية
//                   ),
//                 ),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                      Text(
//                       'Login'.tr,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 32,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 40),

//                     buildTextField(
//                       Icons.email,
//                       "Enter Your Email".tr,
//                       controller: _emailController,
//                       keyboardType: TextInputType.emailAddress,
//                       isDarkMode: isDarkMode, // تمرير حالة الثيم
//                     ),

//                     const SizedBox(height: 20),

//                     buildTextField(
//                       Icons.lock_outline,
//                       "************",
//                       controller: _passwordController,
//                       isPassword: true,
//                       isDarkMode: isDarkMode, // تمرير حالة الثيم
//                     ),

//                     const SizedBox(height: 30),

//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 40),
//                       child: isLoading
//                           ? const CircularProgressIndicator(color: Colors.white)
//                           : ElevatedButton(
//                               onPressed: handleLogin,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: isDarkMode ? const Color(0xFF2563EB) : const Color(0xFF0EA5E9),
//                                 minimumSize: const Size(double.infinity, 55),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(30),
//                                 ),
//                                 elevation: 5,
//                               ),
//                               child: Text(
//                                 'Login'.tr,
//                                 style: const TextStyle(color: Colors.white, fontSize: 20),
//                               ),
//                             ),
//                     ),
//                     const SizedBox(height: 15),
//                   ],
//                 ),
//               ),
//             ),

//             const SizedBox(height: 40),

//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 TextButton(
//                   onPressed: () {},
//                   child: Text(
//                     'Forgot your password?'.tr,
//                     style: TextStyle(color: isDarkMode ? Colors.blue[300] : const Color(0xFF0EA5E9)),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget buildTextField(
//     IconData icon,
//     String hint, {
//     required TextEditingController controller,
//     required bool isDarkMode, // 👈 استقبال حالة الثيم
//     bool isPassword = false,
//     TextInputType keyboardType = TextInputType.text,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 40),
//       child: TextField(
//         controller: controller,
//         obscureText: isPassword ? isPasswordHidden : false,
//         keyboardType: keyboardType,
//         style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87), // لون النص المدخل
//         decoration: InputDecoration(
//           // 🎨 ألوان الحقول المتجاوبة
//           fillColor: isDarkMode ? Colors.grey[850] : Colors.white,
//           filled: true,
//           hintText: hint,
//           hintStyle: TextStyle(color: isDarkMode ? Colors.white54 : Colors.grey),
//           prefixIcon: Icon(icon, color: isDarkMode ? Colors.white70 : Colors.grey),
//           suffixIcon: isPassword
//               ? IconButton(
//                   icon: Icon(
//                     isPasswordHidden ? Icons.visibility_off : Icons.visibility,
//                     color: isDarkMode ? Colors.white70 : Colors.grey,
//                   ),
//                   onPressed: () {
//                     setState(() {
//                       isPasswordHidden = !isPasswordHidden;
//                     });
//                   },
//                 )
//               : null,
//           contentPadding: const EdgeInsets.symmetric(vertical: 15),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(30),
//             borderSide: BorderSide.none,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class WaveClipper extends CustomClipper<Path> {
//   @override
//   Path getClip(Size size) {
//     var path = Path();
//     path.lineTo(0, size.height - 80);

//     var firstStart = Offset(size.width / 4, size.height);
//     var firstEnd = Offset(size.width / 2.25, size.height - 50);
//     path.quadraticBezierTo(firstStart.dx, firstStart.dy, firstEnd.dx, firstEnd.dy);

//     var secondStart = Offset(size.width - (size.width / 3.24), size.height - 120);
//     var secondEnd = Offset(size.width, size.height - 20);
//     path.quadraticBezierTo(secondStart.dx, secondStart.dy, secondEnd.dx, secondEnd.dy);

//     path.lineTo(size.width, 0);
//     path.close();
//     return path;
//   }

//   @override
//   bool shouldReclip(CustomClipper<Path> oldClipper) => false;
// }






