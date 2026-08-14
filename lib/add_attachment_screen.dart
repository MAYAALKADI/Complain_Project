import 'package:complain_management/Complaint_Model.dart';
import 'package:complain_management/services/api_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddAttachmentScreen extends StatefulWidget {
  final Complaint complaint;

  const AddAttachmentScreen({super.key, required this.complaint});

  @override
  State<AddAttachmentScreen> createState() => _AddAttachmentScreenState();
}

class _AddAttachmentScreenState extends State<AddAttachmentScreen> {
  List<PlatformFile> _newFiles = [];
  final int _maxLimit = 5;
  bool _isLoading = false; 

  Future<void> _pickNewFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'],
      );

      if (result != null) {
        setState(() {
          _newFiles.addAll(result.files);
        });
      }
    } catch (e) {
      debugPrint("خطأ: $e");
    }
  }

  void _removeFile(int index) {
    setState(() {
      _newFiles.removeAt(index);
    });
  }

  Future<void> _saveAttachments() async {
    if (_newFiles.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    final response = await ApiService.addAttachment(
      complaintId: int.parse(widget.complaint.id),
      files: _newFiles,
    );

    setState(() {
      _isLoading = false;
    });

    if (response != null && response['status'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تم رفع المرفقات بنجاح'.tr,
            style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      
      Navigator.pop(context, true); 
    } else {
      String errorMsg = response?['message'] ?? 'عذراً، فشل رفع المرفقات. حاول مجدداً'.tr;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorMsg,
            style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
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
        
        // ⬅️ إصلاح سهم الرجوع ليدعم اللغتين بشكل متجاوب وسليم
        leading: IconButton(
          icon: Icon(
            isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded, 
            color: Colors.white, 
            size: 18
          ),
          onPressed: () => Navigator.pop(context),
        ),
        
        title: Text(
          'إضافة مرفقات'.tr,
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
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                InkWell(
                  onTap: _isLoading ? null : _pickNewFiles,
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    decoration: BoxDecoration(
                      color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFF0EA5E9), width: 1.5),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(isDarkMode ? 0.15 : 0.02), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: const Color(0xFF0EA5E9).withOpacity(0.12), shape: BoxShape.circle),
                          child: const Icon(Icons.cloud_upload_rounded, color: Color(0xFF0EA5E9), size: 36),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'اختر الملفات لرفعها للمنظومة'.tr, 
                          style: TextStyle(
                            fontSize: 15, 
                            fontWeight: FontWeight.bold, 
                            fontFamily: 'Cairo',
                            color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
                          )
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'PNG, JPG, PDF, DOCX', 
                          style: TextStyle(
                            fontSize: 11, 
                            color: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8), 
                            fontFamily: 'Cairo'
                          )
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                Expanded(
                  child: _newFiles.isEmpty
                      ? Center(child: Text('لم يتم اختيار ملفات جديدة بعد'.tr, style: TextStyle(fontFamily: 'Cairo', color: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8))))
                      : ListView.builder(
                          itemCount: _newFiles.length,
                          itemBuilder: (context, index) {
                            final file = _newFiles[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                              decoration: BoxDecoration(
                                color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 8, offset: const Offset(0, 2)),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: isDarkMode ? const Color(0xFF334155) : const Color(0xFF1E40AF).withOpacity(0.06),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.insert_drive_file_outlined, color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF), size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  
                                  Expanded(
                                    child: Column(
                                      // 🔄 تعديل المحاذاة الداخلية للنصوص لتتوافق مع اتجاه اللغات والـ Dark mode
                                      crossAxisAlignment: isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          width: double.infinity,
                                          child: Text(
                                            file.name, 
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: isRtl ? TextAlign.right : TextAlign.left,
                                            style: TextStyle(
                                              fontSize: 13, 
                                              fontWeight: FontWeight.bold, 
                                              fontFamily: 'Cairo',
                                              color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        SizedBox(
                                          width: double.infinity,
                                          child: Text(
                                            '${(file.size / 1024).toStringAsFixed(1)} KB', 
                                            textAlign: isRtl ? TextAlign.right : TextAlign.left,
                                            style: TextStyle(
                                              fontSize: 10, 
                                              color: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8)
                                            )
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  
                                  const SizedBox(width: 8),
                                  
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 16),
                                      const SizedBox(width: 4),
                                      Text('جاهز'.tr, style: const TextStyle(color: Color(0xFF10B981), fontSize: 11, fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                  
                                  const SizedBox(width: 12),
                                  
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 22),
                                    constraints: const BoxConstraints(),
                                    padding: EdgeInsets.zero,
                                    onPressed: _isLoading ? null : () => _removeFile(index),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                
                if (_newFiles.isNotEmpty)
                  _isLoading
                      ? Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: CircularProgressIndicator(color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1D4ED8)),
                        )
                      : Container(
                          width: double.infinity,
                          height: 56,
                          margin: const EdgeInsets.only(top: 16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isDarkMode 
                                  ? [const Color(0xFF2563EB), const Color(0xFF0284C7)]
                                  : [const Color(0xFF1D4ED8), const Color(0xFF0284C7)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(color: const Color(0xFF1E40AF).withOpacity(isDarkMode ? 0.1 : 0.2), blurRadius: 12, offset: const Offset(0, 6)),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: _saveAttachments,
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
                            child: Text('حفظ ورفع كافة المرفقات'.tr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
                          ),
                        ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}



// import 'package:complain_management/Complaint_Model.dart';
// import 'package:complain_management/services/api_service.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class AddAttachmentScreen extends StatefulWidget {
//   final Complaint complaint;

//   const AddAttachmentScreen({super.key, required this.complaint});

//   @override
//   State<AddAttachmentScreen> createState() => _AddAttachmentScreenState();
// }

// class _AddAttachmentScreenState extends State<AddAttachmentScreen> {
//   List<PlatformFile> _newFiles = [];
//   final int _maxLimit = 5;
//   bool _isLoading = false; // 🔄 لمتابعة حالة الرفع إلى السيرفر

//   Future<void> _pickNewFiles() async {
//     try {
//       FilePickerResult? result = await FilePicker.platform.pickFiles(
//         allowMultiple: true,
//         type: FileType.custom,
//         allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'],
//       );

//       if (result != null) {
//         setState(() {
//           _newFiles.addAll(result.files);
//         });
//       }
//     } catch (e) {
//       debugPrint("خطأ: $e");
//     }
//   }

//   // 🗑️ ميثود حذف ملف معين من القائمة قبل الحفظ النهائي
//   void _removeFile(int index) {
//     setState(() {
//       _newFiles.removeAt(index);
//     });
//   }

//   // 🌐 ميثود الرفع والربط بالسيرفر
//   Future<void> _saveAttachments() async {
//     if (_newFiles.isEmpty) return;

//     setState(() {
//       _isLoading = true;
//     });

//     final response = await ApiService.addAttachment(
//       complaintId: int.parse(widget.complaint.id),
//       files: _newFiles,
//     );

//     setState(() {
//       _isLoading = false;
//     });

//     if (response != null && response['status'] == true) {
//       // 🚀 تم الرفع بنجاح
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             'تم رفع المرفقات بنجاح'.tr,
//             style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold),
//           ),
//           backgroundColor: const Color(0xFF10B981),
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         ),
//       );
      
//       Navigator.pop(context, true); 
//     } else {
//       // ❌ حدث خطأ أثناء الرفع
//       String errorMsg = response?['message'] ?? 'عذراً، فشل رفع المرفقات. حاول مجدداً'.tr;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             errorMsg,
//             style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold),
//           ),
//           backgroundColor: const Color(0xFFEF4444),
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         ),
//       );
//     }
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
//         automaticallyImplyLeading: false,
        
//         // ⬅️ نقل زر الرجوع إلى الـ leading ليتحرك تلقائياً مع اللغة
//         leading: IconButton(
//           icon: Icon(
//             isRtl ? Icons.arrow_back_ios_new_rounded : Icons.arrow_back_ios_new_rounded, 
//             color: Colors.white, 
//             size: 18
//           ),
//           onPressed: () => Navigator.pop(context),
//         ),
        
//         title: Text(
//           'إضافة مرفقات'.tr,
//           style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Cairo'),
//         ),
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
//       body: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           children: [
//             InkWell(
//               onTap: _isLoading ? null : _pickNewFiles,
//               borderRadius: BorderRadius.circular(24),
//               child: Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.symmetric(vertical: 32),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(24),
//                   border: Border.all(color: const Color(0xFF0EA5E9), width: 1.5),
//                   boxShadow: [
//                     BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
//                   ],
//                 ),
//                 child: Column(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(14),
//                       decoration: BoxDecoration(color: const Color(0xFF0EA5E9).withOpacity(0.12), shape: BoxShape.circle),
//                       child: const Icon(Icons.cloud_upload_rounded, color: Color(0xFF0EA5E9), size: 36),
//                     ),
//                     const SizedBox(height: 12),
//                     Text('اختر الملفات لرفعها للمنظومة'.tr, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
//                     const SizedBox(height: 4),
//                     const Text('PNG, JPG, PDF, DOCX', style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontFamily: 'Cairo')),
//                   ],
//                 ),
//               ),
//             ),
            
//             const SizedBox(height: 24),
            
//             Expanded(
//               child: _newFiles.isEmpty
//                   ? Center(child: Text('لم يتم اختيار ملفات جديدة بعد'.tr, style: const TextStyle(fontFamily: 'Cairo', color: Color(0xFF94A3B8))))
//                   : ListView.builder(
//                       itemCount: _newFiles.length,
//                       itemBuilder: (context, index) {
//                         final file = _newFiles[index];
//                         return Container(
//                           margin: const EdgeInsets.only(bottom: 12),
//                           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(16),
//                             border: Border.all(color: const Color(0xFFE2E8F0)),
//                             boxShadow: [
//                               BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 8, offset: const Offset(0, 2)),
//                             ],
//                           ),
//                           // 🔀 إعادة ترتيب الـ Row ليدعم التغيير اللغوي التلقائي وعكس الاتجاهات بطريقة صحيحة
//                           child: Row(
//                             children: [
//                               // أيقونة نوع الملف الافتراضية في بداية السطر (يسار بالإنكليزي، يمين بالعربي)
//                               Container(
//                                 padding: const EdgeInsets.all(8),
//                                 decoration: BoxDecoration(
//                                   color: const Color(0xFF1E40AF).withOpacity(0.06),
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: const Icon(Icons.insert_drive_file_outlined, color: Color(0xFF1E40AF), size: 20),
//                               ),
//                               const SizedBox(width: 12),
                              
//                               // اسم المرفق وتفاصيله الممتدة
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start, // يبدأ مع بداية السطر المناسب للغة
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     Text(
//                                       file.name, 
//                                       maxLines: 1,
//                                       overflow: TextOverflow.ellipsis,
//                                       style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
//                                     ),
//                                     const SizedBox(height: 2),
//                                     Text('${(file.size / 1024).toStringAsFixed(1)} KB', style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
//                                   ],
//                                 ),
//                               ),
                              
//                               const SizedBox(width: 8),
                              
//                               // مؤشر جهوزية الملف
//                               Row(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 16),
//                                   const SizedBox(width: 4),
//                                   Text('جاهز'.tr, style: const TextStyle(color: Color(0xFF10B981), fontSize: 11, fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
//                                 ],
//                               ),
                              
//                               const SizedBox(width: 12),
                              
//                               // زر الحذف الفوري يظهر في نهاية السطر بشكل منسق مع اللغتين
//                               IconButton(
//                                 icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 22),
//                                 constraints: const BoxConstraints(),
//                                 padding: EdgeInsets.zero,
//                                 onPressed: _isLoading ? null : () => _removeFile(index),
//                               ),
//                             ],
//                           ),
//                         );
//                       },
//                     ),
//             ),
            
//             if (_newFiles.isNotEmpty)
//               _isLoading
//                   ? const Padding(
//                       padding: EdgeInsets.all(16.0),
//                       child: CircularProgressIndicator(color: Color(0xFF1D4ED8)),
//                     )
//                   : Container(
//                       width: double.infinity,
//                       height: 56,
//                       margin: const EdgeInsets.only(top: 16),
//                       decoration: BoxDecoration(
//                         gradient: const LinearGradient(colors: [Color(0xFF1D4ED8), Color(0xFF0284C7)]),
//                         borderRadius: BorderRadius.circular(16),
//                         boxShadow: [
//                           BoxShadow(color: const Color(0xFF1E40AF).withOpacity(0.2), blurRadius: 12, offset: const Offset(0, 6)),
//                         ],
//                       ),
//                       child: ElevatedButton(
//                         onPressed: _saveAttachments,
//                         style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
//                         child: Text('حفظ ورفع كافة المرفقات'.tr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
//                       ),
//                     ),
//           ],
//         ),
//       ),
//     );
//   }
// }