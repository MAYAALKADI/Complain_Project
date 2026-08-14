import 'package:complain_management/Complaint_Model.dart';
import 'package:complain_management/add_attachment_screen.dart';
import 'package:complain_management/services/api_service.dart'; 
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

class AttachmentsListScreen extends StatefulWidget {
  final Complaint complaint;

  const AttachmentsListScreen({super.key, required this.complaint});

  @override
  State<AttachmentsListScreen> createState() => _AttachmentsListScreenState();
}

class _AttachmentsListScreenState extends State<AttachmentsListScreen> {
  bool _isLoading = true;
  List<dynamic> _attachments = [];
  String _errorMessage = "";

  @override
  void initState() {
    super.initState();
    _loadAttachments();
  }

  Future<void> _loadAttachments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = "";
    });

    final results = await ApiService.getComplaintAttachments(int.parse(widget.complaint.id.toString()));

    if (results != null) {
      setState(() {
        _attachments = results;
        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = "فشل في تحميل المرفقات من السيرفر".tr;
        _isLoading = false;
      });
    }
  }

  bool _checkIsImage(String? url) {
    if (url == null) return false;
    final lowercaseUrl = url.toLowerCase();
    return lowercaseUrl.endsWith('.png') ||
        lowercaseUrl.endsWith('.jpg') ||
        lowercaseUrl.endsWith('.jpeg') ||
        lowercaseUrl.endsWith('.webp');
  }

  String _getFileName(String? path, int id) {
    if (path == null || !path.contains('/')) return "مرفق رقم #$id";
    return path.split('/').last; 
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 4,
        shadowColor: const Color(0xFF1E40AF).withOpacity(0.15),
        centerTitle: true,
        automaticallyImplyLeading: false, 
        
        // ⬅️ تم تعديل اتجاه السهم برمجياً ليدعم لغات التطبيق بشكل صحيح
        leading: IconButton(
          icon: Icon(
            isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded, 
            color: Colors.white, 
            size: 18
          ),
          onPressed: () => Navigator.pop(context),
        ),
        
        title: Text(
          'المرفقات المتاحة'.tr,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Cairo'),
        ),
        
        actions: const [
          SizedBox(width: 8),
        ],
        
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDarkMode 
                  ? [const Color(0xFF1E3A8A), const Color(0xFF0F172A)] 
                  : [const Color(0xFF1D4ED8), const Color(0xFF0284C7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDarkMode
                ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
                : [const Color(0xFFF8FAFC), const Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? Center(child: CircularProgressIndicator(color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF0EA5E9)))
              : _errorMessage.isNotEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_errorMessage, style: const TextStyle(color: Colors.red, fontSize: 15, fontFamily: 'Cairo')),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _loadAttachments,
                            child: Text("إعادة المحاولة".tr, style: const TextStyle(fontFamily: 'Cairo')),
                          )
                        ],
                      ),
                    )
                  : _attachments.isEmpty
                      ? Center(
                          child: Text(
                            'لا توجد مرفقات لهذه الشكوى حالياً'.tr,
                            style: TextStyle(fontFamily: 'Cairo', color: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8), fontSize: 15),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(24),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.82,
                          ),
                          itemCount: _attachments.length,
                          itemBuilder: (context, index) {
                            final item = _attachments[index];
                            final fileUrl = item['file_url'] as String?;
                            final filePath = item['file_path'] as String?;
                            final itemId = item['id'] ?? 0;
                            final isImage = _checkIsImage(fileUrl);

                            return Container(
                              decoration: BoxDecoration(
                                color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.02), blurRadius: 10, offset: const Offset(0, 4)),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                                      ),
                                      child: isImage && fileUrl != null
                                          ? ClipRRect(
                                              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                                              child: Image.network(
                                                fileUrl,
                                                fit: BoxFit.cover,
                                                loadingBuilder: (context, child, loadingProgress) {
                                                  if (loadingProgress == null) return child;
                                                  return Center(
                                                    child: CircularProgressIndicator(color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF0EA5E9), strokeWidth: 2),
                                                  );
                                                },
                                                errorBuilder: (_, __, ___) => Icon(
                                                  Icons.broken_image_rounded,
                                                  color: isDarkMode ? const Color(0xFF475569) : const Color(0xFF94A3B8),
                                                  size: 40,
                                                ),
                                              ),
                                            )
                                          : Icon(
                                              Icons.insert_drive_file_rounded,
                                              color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF),
                                              size: 44,
                                            ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      // 🔄 إصلاح اتجاه نصوص بطاقة المرفق لتدعم التبديل اللغوي بشكل ممتاز
                                      crossAxisAlignment: isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: double.infinity,
                                          child: Text(
                                            _getFileName(filePath, itemId),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: isRtl ? TextAlign.right : TextAlign.left,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Cairo',
                                              color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        SizedBox(
                                          width: double.infinity,
                                          child: Text(
                                            'مرفق مرفوع بالسيرفر'.tr,
                                            textAlign: isRtl ? TextAlign.right : TextAlign.left,
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontFamily: 'Cairo',
                                              color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF0EA5E9),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddAttachmentScreen(complaint: widget.complaint)),
          ).then((_) => _loadAttachments());
        },
        backgroundColor: isDarkMode ? const Color(0xFF2563EB) : const Color(0xFF1D4ED8),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('إضافة مرفق جديد'.tr, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }
}




// import 'package:complain_management/Complaint_Model.dart';
// import 'package:complain_management/add_attachment_screen.dart';
// import 'package:complain_management/services/api_service.dart'; // تأكدي من المسار الصحيح للخدمة
// import 'package:flutter/material.dart';
// import 'package:get/get_utils/src/extensions/internacionalization.dart';

// class AttachmentsListScreen extends StatefulWidget {
//   final Complaint complaint;

//   const AttachmentsListScreen({super.key, required this.complaint});

//   @override
//   State<AttachmentsListScreen> createState() => _AttachmentsListScreenState();
// }

// class _AttachmentsListScreenState extends State<AttachmentsListScreen> {
//   bool _isLoading = true;
//   List<dynamic> _attachments = [];
//   String _errorMessage = "";

//   @override
//   void initState() {
//     super.initState();
//     _loadAttachments();
//   }

//   // 🔄 دالة استدعاء المرفقات من السيرفر وتخزينها
//   Future<void> _loadAttachments() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = "";
//     });

//     final results = await ApiService.getComplaintAttachments(int.parse(widget.complaint.id.toString()));

//     if (results != null) {
//       setState(() {
//         _attachments = results;
//         _isLoading = false;
//       });
//     } else {
//       setState(() {
//         _errorMessage = "فشل في تحميل المرفقات من السيرفر".tr;
//         _isLoading = false;
//       });
//     }
//   }

//   // 🧼 دالة مساعدة لتحديد ما إذا كان الملف عبارة عن صورة بالاعتماد على الاسم والمسار
//   bool _checkIsImage(String? url) {
//     if (url == null) return false;
//     final lowercaseUrl = url.toLowerCase();
//     return lowercaseUrl.endsWith('.png') ||
//         lowercaseUrl.endsWith('.jpg') ||
//         lowercaseUrl.endsWith('.jpeg') ||
//         lowercaseUrl.endsWith('.webp');
//   }

//   // 📝 دالة لاستخراج اسم الملف النظيف من الرابط الطويل لعرضه للمستخدم
//   String _getFileName(String? path, int id) {
//     if (path == null || !path.contains('/')) return "مرفق رقم #$id";
//     return path.split('/').last; // جلب الجزء الأخير بعد السلاش
//   }

//   @override
//   Widget build(BuildContext context) {
//     // فحص اتجاه اللغة الحالية لمعرفة إن كانت راست إلى يسار (عربي)
//     final isRtl = Directionality.of(context) == TextDirection.rtl;

//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       appBar: AppBar(
//         elevation: 4,
//         centerTitle: true,
//         automaticallyImplyLeading: false, // نلغي التوليد التلقائي لأننا سنبني Leading مخصص ومتجاوب
        
//         // ⬅️ نقل زر الرجوع إلى الـ leading ليتحرك تلقائياً مع اللغة
//         leading: IconButton(
//           // يعرض السهم لليمين في العربي، ولليسار في الإنكليزي
//           icon: Icon(
//             isRtl ? Icons.arrow_back_ios_new_rounded : Icons.arrow_back_ios_new_rounded, 
//             color: Colors.white, 
//             size: 18
//           ),
//           onPressed: () => Navigator.pop(context),
//         ),
        
//         title: Text(
//           'المرفقات المتاحة'.tr,
//           style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Cairo'),
//         ),
        
//         // الـ actions فارغة الآن لكي لا تظهر أزرار إضافية في الجهة الأخرى
//         actions: const [
//           SizedBox(width: 8),
//         ],
        
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFF1D4ED8), Color(0xFF0284C7)],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: Color(0xFF0EA5E9)))
//           : _errorMessage.isNotEmpty
//               ? Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(_errorMessage, style: const TextStyle(color: Colors.red, fontSize: 15, fontFamily: 'Cairo')),
//                       const SizedBox(height: 12),
//                       ElevatedButton(
//                         onPressed: _loadAttachments,
//                         child: Text("إعادة المحاولة".tr, style: const TextStyle(fontFamily: 'Cairo')),
//                       )
//                     ],
//                   ),
//                 )
//               : _attachments.isEmpty
//                   ? Center(
//                       child: Text(
//                         'لا توجد مرفقات لهذه الشكوى حالياً'.tr,
//                         style: const TextStyle(fontFamily: 'Cairo', color: Color(0xFF94A3B8), fontSize: 15),
//                       ),
//                     )
//                   : GridView.builder(
//                       padding: const EdgeInsets.all(24),
//                       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                         crossAxisCount: 2,
//                         crossAxisSpacing: 16,
//                         mainAxisSpacing: 16,
//                         childAspectRatio: 0.82,
//                       ),
//                       itemCount: _attachments.length,
//                       itemBuilder: (context, index) {
//                         final item = _attachments[index];
//                         final fileUrl = item['file_url'] as String?;
//                         final filePath = item['file_path'] as String?;
//                         final itemId = item['id'] ?? 0;
//                         final isImage = _checkIsImage(fileUrl);

//                         return Container(
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(20),
//                             border: Border.all(color: const Color(0xFFE2E8F0)),
//                             boxShadow: [
//                               BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
//                             ],
//                           ),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.stretch,
//                             children: [
//                               Expanded(
//                                 child: Container(
//                                   decoration: const BoxDecoration(
//                                     color: Color(0xFFF8FAFC),
//                                     borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//                                   ),
//                                   child: isImage && fileUrl != null
//                                       ? ClipRRect(
//                                           borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
//                                           child: Image.network(
//                                             fileUrl,
//                                             fit: BoxFit.cover,
//                                             loadingBuilder: (context, child, loadingProgress) {
//                                               if (loadingProgress == null) return child;
//                                               return const Center(
//                                                 child: CircularProgressIndicator(color: Color(0xFF0EA5E9), strokeWidth: 2),
//                                               );
//                                             },
//                                             errorBuilder: (_, __, ___) => const Icon(
//                                               Icons.broken_image_rounded,
//                                               color: Color(0xFF94A3B8),
//                                               size: 40,
//                                             ),
//                                           ),
//                                         )
//                                       : const Icon(
//                                           Icons.insert_drive_file_rounded,
//                                           color: Color(0xFF1E40AF),
//                                           size: 44,
//                                         ),
//                                 ),
//                               ),
//                               Padding(
//                                 padding: const EdgeInsets.all(12.0),
//                                 child: Column(
//                                   // لجعل النصوص تتناسق مع اتجاه اللغة الحالية
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       _getFileName(filePath, itemId),
//                                       maxLines: 1,
//                                       overflow: TextOverflow.ellipsis,
//                                       style: const TextStyle(
//                                         fontSize: 12,
//                                         fontWeight: FontWeight.bold,
//                                         fontFamily: 'Cairo',
//                                         color: Color(0xFF1E293B),
//                                       ),
//                                     ),
//                                     const SizedBox(height: 4),
//                                     Text(
//                                       'مرفق مرفوع بالسيرفر'.tr,
//                                       style: const TextStyle(
//                                         fontSize: 10,
//                                         fontFamily: 'Cairo',
//                                         color: Color(0xFF0EA5E9),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         );
//                       },
//                     ),
//       floatingActionButton: FloatingActionButton.extended(
//         onPressed: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (context) => AddAttachmentScreen(complaint: widget.complaint)),
//           ).then((_) => _loadAttachments());
//         },
//         backgroundColor: const Color(0xFF1D4ED8),
//         icon: const Icon(Icons.add_rounded, color: Colors.white),
//         label: Text('إضافة مرفق جديد'.tr, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, color: Colors.white)),
//       ),
//     );
//   }
// }