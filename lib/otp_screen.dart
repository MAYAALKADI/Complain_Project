import 'dart:async';
import 'package:complain_management/NotificationPermissionScreen.dart';
import 'package:complain_management/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  int _secondsRemaining = 30;
  late Timer _timer;
  bool _canResend = false;
  bool _isLoading = false; 

  final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _secondsRemaining = 30;
    _canResend = false;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_secondsRemaining > 0) {
            _secondsRemaining--;
          } else {
            _canResend = true;
            _timer.cancel();
          }
        });
      }
    });
  }

  Future<void> _verifyCode() async {
    String otpCode = _controllers.map((controller) => controller.text).join();

    if (otpCode.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('الرجاء إدخال رمز التحقق كاملاً المكون من 4 أرقام'.tr)),
      );
      return;
    }

    setState(() => _isLoading = true);
    final response = await ApiService.verifyEmail(otpCode);
    setState(() => _isLoading = false);

    if (response != null && (response['status'] == 1 || response['status'] == true)) {
      
      // ✅ تثبيت حالة تسجيل الدخول محلياً
      await ApiService.setLoggedIn();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('تم التحقق بنجاح! أهلاً بك'.tr), backgroundColor: Colors.green),
        );
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const NotificationPermissionScreen()));
      }
    } else {
      String errorMsg = response?['message'] ?? "رمز التحقق غير صحيح، يرجى إعادة المحاولة".tr;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  Future<void> _handleResendCode() async {
    setState(() => _isLoading = true);

    final response = await ApiService.resendCode();

    setState(() => _isLoading = false);

    if (response != null && (response['status'] == true || response['status'] == 1)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('تم إعادة إرسال رمز التحقق بنجاح إلى بريدك'.tr), backgroundColor: Colors.green),
        );
        for (var controller in _controllers) {
          controller.clear();
        }
        _startTimer();
      }
    } else {
      String errorMsg = response?['message'] ?? "فشل إعادة إرسال الرمز، يرجى المحاولة لاحقاً".tr;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    ClipPath(
                      clipper: OtpWaveClipper(),
                      child: Container(
                        width: double.infinity,
                        height: MediaQuery.of(context).size.height * 0.70,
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
                            const SizedBox(height: 40),
                            const Icon(Icons.mark_email_read_outlined, size: 80, color: Colors.white),
                            const SizedBox(height: 20),
                             Text(
                              'Verification Code'.tr,
                              style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 10),
                             Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 40),
                              child: Text(
                                'Please enter the 4-digit code sent to your email address.'.tr,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70, fontSize: 14),
                              ),
                            ),
                            const SizedBox(height: 40),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 40),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  _buildOtpBox(index: 0, first: true, last: false, isDarkMode: isDarkMode),
                                  _buildOtpBox(index: 1, first: false, last: false, isDarkMode: isDarkMode),
                                  _buildOtpBox(index: 2, first: false, last: false, isDarkMode: isDarkMode),
                                  _buildOtpBox(index: 3, first: false, last: true, isDarkMode: isDarkMode),
                                ],
                              ),
                            ),
                            const SizedBox(height: 40),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 40),
                              child: _isLoading
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : ElevatedButton(
                                      onPressed: _verifyCode,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isDarkMode ? const Color(0xFF2563EB) : const Color(0xFF1E3A8A),
                                        foregroundColor: Colors.white,
                                        minimumSize: const Size(double.infinity, 55),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                        elevation: 5,
                                      ),
                                      child: Text('Confirm'.tr, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Expanded(child: SizedBox(height: 20)), 
                    Padding(
                      padding: const EdgeInsets.only(bottom: 40, top: 20),
                      child: Column(
                        children: [
                          if (!_canResend)
                            Text(
                              "${'Resend code in'.tr} $_secondsRemaining ${'s'.tr}", 
                              style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey, fontSize: 16),
                            )
                          else
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                 Text("Did not receive the code?".tr, style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey, fontSize: 16)),
                                 const SizedBox(width: 5),
                                 GestureDetector(
                                  onTap: _isLoading ? null : _handleResendCode, 
                                  child: Text(
                                    "Resend".tr,
                                    style: TextStyle(
                                      color: isDarkMode ? Colors.blue[300] : const Color(0xFF1E40AF), 
                                      fontWeight: FontWeight.bold, 
                                      fontSize: 16, 
                                      decoration: TextDecoration.underline
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOtpBox({required int index, required bool first, required bool last, required bool isDarkMode}) {
    return Container(
      height: 65,
      width: 60,
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF334155) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.1), 
            blurRadius: 10, 
            offset: const Offset(0, 5)
          )
        ],
      ),
      child: TextField(
        controller: _controllers[index],
        autofocus: first,
        onChanged: (value) {
          if (value.length == 1 && last == false) FocusScope.of(context).nextFocus();
          if (value.isEmpty && first == false) FocusScope.of(context).previousFocus();
        },
        showCursor: false,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 24, 
          fontWeight: FontWeight.bold, 
          color: isDarkMode ? Colors.white : const Color(0xFF1E40AF)
        ),
        keyboardType: TextInputType.number,
        inputFormatters: [LengthLimitingTextInputFormatter(1), FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(border: InputBorder.none),
      ),
    );
  }
}

class OtpWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 60);
    var controlPoint = Offset(size.width / 2, size.height + 20);
    var endPoint = Offset(size.width, size.height - 60);
    path.quadraticBezierTo(controlPoint.dx, controlPoint.dy, endPoint.dx, endPoint.dy);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }
  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}






// import 'dart:async';
// import 'package:complain_management/NotificationPermissionScreen.dart';
// import 'package:complain_management/services/api_service.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';

// class OtpScreen extends StatefulWidget {
//   const OtpScreen({super.key});

//   @override
//   State<OtpScreen> createState() => _OtpScreenState();
// }

// class _OtpScreenState extends State<OtpScreen> {
//   int _secondsRemaining = 30;
//   late Timer _timer;
//   bool _canResend = false;
//   bool _isLoading = false; 

//   final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());

//   @override
//   void initState() {
//     super.initState();
//     _startTimer();
//   }

//   void _startTimer() {
//     _secondsRemaining = 30;
//     _canResend = false;
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (mounted) {
//         setState(() {
//           if (_secondsRemaining > 0) {
//             _secondsRemaining--;
//           } else {
//             _canResend = true;
//             _timer.cancel();
//           }
//         });
//       }
//     });
//   }

//   Future<void> _verifyCode() async {
//     String otpCode = _controllers.map((controller) => controller.text).join();

//     if (otpCode.length < 4) {
//       ScaffoldMessenger.of(context).showSnackBar(
//          SnackBar(content: Text('الرجاء إدخال رمز التحقق كاملاً المكون من 4 أرقام'.tr)),
//       );
//       return;
//     }

//     setState(() => _isLoading = true);
//     final response = await ApiService.verifyEmail(otpCode);
//     setState(() => _isLoading = false);

//     if (response != null && (response['status'] == 1 || response['status'] == true)) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//            SnackBar(content: Text('تم التحقق بنجاح! أهلاً بك'.tr), backgroundColor: Colors.green),
//         );
//         Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const NotificationPermissionScreen()));
//       }
//     } else {
//       String errorMsg = response?['message'] ?? "رمز التحقق غير صحيح، يرجى إعادة المحاولة".tr;
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(errorMsg), backgroundColor: Colors.redAccent),
//         );
//       }
//     }
//   }

//   Future<void> _handleResendCode() async {
//     setState(() => _isLoading = true);

//     final response = await ApiService.resendCode();

//     setState(() => _isLoading = false);

//     if (response != null && (response['status'] == true || response['status'] == 1)) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//            SnackBar(content: Text('تم إعادة إرسال رمز التحقق بنجاح إلى بريدك'.tr), backgroundColor: Colors.green),
//         );
//         for (var controller in _controllers) {
//           controller.clear();
//         }
//         _startTimer();
//       }
//     } else {
//       String errorMsg = response?['message'] ?? "فشل إعادة إرسال الرمز، يرجى المحاولة لاحقاً".tr;
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(errorMsg), backgroundColor: Colors.redAccent),
//         );
//       }
//     }
//   }

//   @override
//   void dispose() {
//     _timer.cancel();
//     for (var controller in _controllers) {
//       controller.dispose();
//     }
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     // 🎭 كشف وضع الثيم الحالي (فاتح أو غامق)
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;

//     return Scaffold(
//       // جعل خلفية الشاشة متجاوبة مع الـ Dark Mode والـ Light Mode
//       backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//       body: LayoutBuilder(
//         builder: (context, constraints) {
//           return SingleChildScrollView(
//             child: ConstrainedBox(
//               constraints: BoxConstraints(minHeight: constraints.maxHeight),
//               child: IntrinsicHeight(
//                 child: Column(
//                   children: [
//                     ClipPath(
//                       clipper: OtpWaveClipper(),
//                       child: Container(
//                         width: double.infinity,
//                         height: MediaQuery.of(context).size.height * 0.70,
//                         decoration: BoxDecoration(
//                           // 🌊 تدرج لوني ديناميكي يعتمد على حالة الثيم الحالي
//                           gradient: LinearGradient(
//                             begin: Alignment.topCenter,
//                             end: Alignment.bottomCenter,
//                             colors: isDarkMode
//                                 ? [const Color(0xFF1E3A8A), const Color(0xFF0F172A)] // ألوان غامقة
//                                 : [const Color(0xFF1E40AF), const Color(0xFF0EA5E9)], // الألوان الأصلية الفاتحة
//                           ),
//                         ),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             const SizedBox(height: 40),
//                             const Icon(Icons.mark_email_read_outlined, size: 80, color: Colors.white),
//                             const SizedBox(height: 20),
//                              Text(
//                               'Verification Code'.tr,
//                               style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
//                             ),
//                             const SizedBox(height: 10),
//                              Padding(
//                               padding: const EdgeInsets.symmetric(horizontal: 40),
//                               child: Text(
//                                 'Please enter the 4-digit code sent to your email address.'.tr,
//                                 textAlign: TextAlign.center,
//                                 style: const TextStyle(color: Colors.white70, fontSize: 14),
//                               ),
//                             ),
//                             const SizedBox(height: 40),
//                             Padding(
//                               padding: const EdgeInsets.symmetric(horizontal: 40),
//                               child: Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                                 children: [
//                                   _buildOtpBox(index: 0, first: true, last: false, isDarkMode: isDarkMode),
//                                   _buildOtpBox(index: 1, first: false, last: false, isDarkMode: isDarkMode),
//                                   _buildOtpBox(index: 2, first: false, last: false, isDarkMode: isDarkMode),
//                                   _buildOtpBox(index: 3, first: false, last: true, isDarkMode: isDarkMode),
//                                 ],
//                               ),
//                             ),
//                             const SizedBox(height: 40),
//                             Padding(
//                               padding: const EdgeInsets.symmetric(horizontal: 40),
//                               child: _isLoading
//                                   ? const CircularProgressIndicator(color: Colors.white)
//                                   : ElevatedButton(
//                                       onPressed: _verifyCode,
//                                       style: ElevatedButton.styleFrom(
//                                         // لون الزر يتغير تلقائياً في الثيمين ليحافظ على نسبة التباين والجمالية
//                                         backgroundColor: isDarkMode ? const Color(0xFF2563EB) : const Color(0xFF1E3A8A),
//                                         foregroundColor: Colors.white,
//                                         minimumSize: const Size(double.infinity, 55),
//                                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
//                                         elevation: 5,
//                                       ),
//                                       child: Text('Confirm'.tr, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                                     ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     const Expanded(child: SizedBox(height: 20)), 
//                     Padding(
//                       padding: const EdgeInsets.only(bottom: 40, top: 20),
//                       child: Column(
//                         children: [
//                           if (!_canResend)
//                             Text(
//                               "${'Resend code in'.tr} $_secondsRemaining ${'s'.tr}", 
//                               style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey, fontSize: 16),
//                             )
//                           else
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                  Text("Did not receive the code?".tr, style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey, fontSize: 16)),
//                                  const SizedBox(width: 5),
//                                  GestureDetector(
//                                   onTap: _isLoading ? null : _handleResendCode, 
//                                   child: Text(
//                                     "Resend".tr,
//                                     style: TextStyle(
//                                       color: isDarkMode ? Colors.blue[300] : const Color(0xFF1E40AF), 
//                                       fontWeight: FontWeight.bold, 
//                                       fontSize: 16, 
//                                       decoration: TextDecoration.underline
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   // 🔧 تعديل دالة بناء مربعات الـ OTP لتدعم الألوان المتجاوبة
//   Widget _buildOtpBox({required int index, required bool first, required bool last, required bool isDarkMode}) {
//     return Container(
//       height: 65,
//       width: 60,
//       decoration: BoxDecoration(
//         // في الـ Dark mode تكون الخلفية رمادية داكنة بدلاً من الأبيض الناصع لتريح العين
//         color: isDarkMode ? const Color(0xFF334155) : Colors.white,
//         borderRadius: BorderRadius.circular(15),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.1), 
//             blurRadius: 10, 
//             offset: const Offset(0, 5)
//           )
//         ],
//       ),
//       child: TextField(
//         controller: _controllers[index],
//         autofocus: first,
//         onChanged: (value) {
//           if (value.length == 1 && last == false) FocusScope.of(context).nextFocus();
//           if (value.isEmpty && first == false) FocusScope.of(context).previousFocus();
//         },
//         showCursor: false,
//         textAlign: TextAlign.center,
//         // لون أرقام الـ OTP المدخلة داخل المربعات يتغير حسب الثيم
//         style: TextStyle(
//           fontSize: 24, 
//           fontWeight: FontWeight.bold, 
//           color: isDarkMode ? Colors.white : const Color(0xFF1E40AF)
//         ),
//         keyboardType: TextInputType.number,
//         inputFormatters: [LengthLimitingTextInputFormatter(1), FilteringTextInputFormatter.digitsOnly],
//         decoration: const InputDecoration(border: InputBorder.none),
//       ),
//     );
//   }
// }

// class OtpWaveClipper extends CustomClipper<Path> {
//   @override
//   Path getClip(Size size) {
//     var path = Path();
//     path.lineTo(0, size.height - 60);
//     var controlPoint = Offset(size.width / 2, size.height + 20);
//     var endPoint = Offset(size.width, size.height - 60);
//     path.quadraticBezierTo(controlPoint.dx, controlPoint.dy, endPoint.dx, endPoint.dy);
//     path.lineTo(size.width, 0);
//     path.close();
//     return path;
//   }
//   @override
//   bool shouldReclip(CustomClipper<Path> oldClipper) => false;
// }






