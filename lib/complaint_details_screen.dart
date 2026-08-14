import 'package:complain_management/Complaint_Model.dart';
import 'package:complain_management/attachments_list_screen.dart';
import 'package:complain_management/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

class ComplaintDetailsScreen extends StatefulWidget {
  final Complaint complaint;

  const ComplaintDetailsScreen({super.key, required this.complaint});

  @override
  State<ComplaintDetailsScreen> createState() => _ComplaintDetailsScreenState();
}

class _ComplaintDetailsScreenState extends State<ComplaintDetailsScreen> {
  bool _isLoading = true;
  String? _errorMessage;

  String? _referenceNumber;
  String? _title;
  String? _complaintType;
  String? _description;
  String? _status;
  List<ComplaintHistory> _apiHistory = [];

  int _attachmentsCount = 0;
  bool _isLoadingCount = true;

  @override
  void initState() {
    super.initState();
    _fetchComplaintDetails();
  }

  Future<void> _fetchComplaintDetails() async {
    try {
      _fetchAttachmentsCount();

      final data = await ApiService.getComplaintDetails(widget.complaint.id);

      if (data != null) {
        if (!mounted) return;
        setState(() {
          _referenceNumber = data['reference_number'];
          _title = data['title'];
          _complaintType = data['complaint_type'];
          _description = data['description'];
          _status = data['status'];

          if (data['histories'] != null) {
            _apiHistory = (data['histories'] as List)
                .map((h) => ComplaintHistory.fromJson(h))
                .toList();
          }
          _isLoading = false;
        });
      } else {
        if (!mounted) return;
        setState(() {
          _errorMessage = 'فشل في تحميل تفاصيل الشكوى من السيرفر';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'حدث خطأ أثناء الاتصال: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchAttachmentsCount() async {
    try {
      final results = await ApiService.getComplaintAttachments(
        int.parse(widget.complaint.id.toString()),
      );

      if (!mounted) return;

      if (results != null) {
        setState(() {
          _attachmentsCount = results.length;
        });
      }
    } catch (e) {
      debugPrint("خطأ في جلب عدد المرفقات: $e");
    } finally {
      if (!mounted) return;

      setState(() {
        _isLoadingCount = false;
      });
    }
  }

  Map<String, dynamic> _getStatusDetails(String status) {
  switch (status.trim().toLowerCase()) {
    case 'new':
    case 'opened':
      return {
        'text': 'جديدة'.tr, 
        'color': const Color(0xFF0EA5E9), 
        'icon': Icons.fiber_new_rounded
      };
      
    case 'in_progress':
    case 'processing':
    case 'under_review':
      return {
        'text': 'جاري العمل عليها'.tr, 
        'color': const Color(0xFFF59E0B), 
        'icon': Icons.hourglass_top_rounded
      };
      
    case 'forwarded':
    case 'forwarded_to_vp':
      return {
        'text': 'محولة للنائب الإداري'.tr, 
        'color': const Color(0xFF6366F1), 
        'icon': Icons.alt_route_rounded
      };
      
    case 'completed':
    case 'resolved':
      return {
        'text': 'منجزة'.tr, 
        'color': const Color(0xFF10B981), 
        'icon': Icons.check_circle_rounded
      };

    case 'rejected':
      return {
        'text': 'مرفوضة'.tr, 
        'color': const Color(0xFFDC2626), 
        'icon': Icons.cancel_rounded
      };
      
    default:
      // 💡 إذا كانت الحالة غير معروفة، نعرض النص كما هو ونقوم بترجمته بدلاً من كلمة "محدث"
      return {
        'text': status.tr, 
        'color': const Color(0xFF64748B), 
        'icon': Icons.info_outline
      };
  }
}

  String _getArabicCategory(String? category) {
    if (category == 'Administrative' || category == 'إدارية'.tr) return 'شكاوى إدارية'.tr;
    if (category == 'Educational' || category == 'تعليمية'.tr) return 'شكاوى تعليمية'.tr;
    if (category == 'Logistics' || category == 'لوجيستية'.tr) return 'شكاوى لوجيستية'.tr;
    return category ?? 'غير محدد'.tr;
  }

  @override
  Widget build(BuildContext context) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final displayStatus = _status ?? widget.complaint.status;
    final displayTitle = _title ?? widget.complaint.title;
    final displayCategory = _getArabicCategory(_complaintType ?? widget.complaint.category);
    final displayDescription = _description ?? widget.complaint.description;
    final displayReference = _referenceNumber ?? widget.complaint.id;
    final displayHistory = _apiHistory.isNotEmpty ? _apiHistory : widget.complaint.history;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 4,
        shadowColor: const Color(0xFF1E40AF).withOpacity(0.15),
        centerTitle: true,
        automaticallyImplyLeading: true,
        leading: IconButton(
          icon: Icon(
            isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded, 
            color: Colors.white, 
            size: 18
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'تفاصيل الشكوى'.tr,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Cairo'),
        ),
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
              ? Center(child: CircularProgressIndicator(color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1D4ED8)))
              : _errorMessage != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_errorMessage!, style: const TextStyle(fontFamily: 'Cairo', color: Colors.red)),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _isLoading = true;
                                _errorMessage = null;
                                _isLoadingCount = true;
                              });
                              _fetchComplaintDetails();
                            },
                            child: Text('إعادة المحاولة'.tr, style: const TextStyle(fontFamily: 'Cairo')),
                          )
                        ],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                                      borderRadius: BorderRadius.circular(24),
                                      boxShadow: [
                                        BoxShadow(color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.04), blurRadius: 20, offset: const Offset(0, 8)),
                                      ],
                                      border: Border.all(color: isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                              decoration: BoxDecoration(
                                                color: _getStatusDetails(displayStatus)['color'].withOpacity(0.12),
                                                borderRadius: BorderRadius.circular(100),
                                              ),
                                              child: Text(
                                                _getStatusDetails(displayStatus)['text'],
                                                style: TextStyle(
                                                  color: _getStatusDetails(displayStatus)['color'], 
                                                  fontSize: 12, 
                                                  fontWeight: FontWeight.bold, 
                                                  fontFamily: 'Cairo'
                                                ),
                                              ),
                                            ),
                                            Text(
                                              displayReference,
                                              style: TextStyle(
                                                color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF), 
                                                fontSize: 16, 
                                                fontWeight: FontWeight.bold, 
                                                fontFamily: 'Cairo'
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        SizedBox(
                                          width: double.infinity,
                                          child: Text(
                                            displayTitle,
                                            textAlign: isRtl ? TextAlign.right : TextAlign.left,
                                            style: TextStyle(
                                              color: isDarkMode ? Colors.white : const Color(0xFF1E293B), 
                                              fontSize: 18, 
                                              fontWeight: FontWeight.bold, 
                                              fontFamily: 'Cairo'
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        SizedBox(
                                          width: double.infinity,
                                          child: Text(
                                            "${'تاريخ التقديم:'.tr} ${widget.complaint.date}",
                                            textAlign: isRtl ? TextAlign.right : TextAlign.left,
                                            style: TextStyle(
                                              color: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8), 
                                              fontSize: 12, 
                                              fontFamily: 'Cairo'
                                            ),
                                          ),
                                        ),
                                        const Divider(height: 32, thickness: 1.2, color: Color(0xFFF1F5F9)),
                                        _buildInfoRow('نوع الشكوى:'.tr, displayCategory, Icons.category_rounded, isRtl, isDarkMode),
                                        const SizedBox(height: 16),
                                        SizedBox(
                                          width: double.infinity,
                                          child: Text(
                                            'الوصف التفصيلي:'.tr,
                                            textAlign: isRtl ? TextAlign.right : TextAlign.left,
                                            style: TextStyle(
                                              color: isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF475569), 
                                              fontSize: 14, 
                                              fontWeight: FontWeight.bold, 
                                              fontFamily: 'Cairo'
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                            color: isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          child: Text(
                                            displayDescription,
                                            style: TextStyle(
                                              color: isDarkMode ? const Color(0xFFCBD5E1) : const Color(0xFF334155), 
                                              fontSize: 13, 
                                              height: 1.6, 
                                              fontFamily: 'Cairo'
                                            ),
                                            textAlign: isRtl ? TextAlign.right : TextAlign.left,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  
                                  const SizedBox(height: 24),
                                  
                                  SizedBox(
                                    width: double.infinity,
                                    child: Text(
                                      'مراحل معالجة الشكوى'.tr,
                                      textAlign: isRtl ? TextAlign.right : TextAlign.left,
                                      style: TextStyle(
                                        color: isDarkMode ? Colors.white : const Color(0xFF1E293B), 
                                        fontSize: 16, 
                                        fontWeight: FontWeight.bold, 
                                        fontFamily: 'Cairo'
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  
                                  displayHistory.isEmpty 
                                      ? Center(child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Text('لا توجد مراحل معالجة مسجلة حالياً'.tr, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.grey)),
                                        ))
                                      : ListView.builder(
                                          shrinkWrap: true,
                                          physics: const NeverScrollableScrollPhysics(),
                                          itemCount: displayHistory.length,
                                          itemBuilder: (context, index) {
                                            final historyItem = displayHistory[(displayHistory.length - 1) - index];
                                            final isLast = index == displayHistory.length - 1;
                                            
                                            return _buildTimelineItem(historyItem, isLast, isRtl, isDarkMode);
                                          },
                                        ),
                                ],
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 16),
                          
                          Container(
                            width: double.infinity,
                            height: 58,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isDarkMode 
                                    ? [const Color(0xFF2563EB), const Color(0xFF0284C7)]
                                    : [const Color(0xFF1D4ED8), const Color(0xFF0284C7)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(color: const Color(0xFF1E40AF).withOpacity(isDarkMode ? 0.1 : 0.25), blurRadius: 16, offset: const Offset(0, 8)),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => AttachmentsListScreen(complaint: widget.complaint)),
                                ).then((_) {
                                  if (!mounted) return;
                                  setState(() => _isLoadingCount = true);
                                  _fetchAttachmentsCount();
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _isLoadingCount
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                        )
                                      : Text(
                                          "${'عرض المرفقات'.tr}($_attachmentsCount)",
                                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
                                        ),
                                  const SizedBox(width: 10),
                                  const Icon(Icons.attach_file_rounded, color: Colors.white, size: 20),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildTimelineItem(ComplaintHistory history, bool isLast, bool isRtl, bool isDarkMode) {
    final statusDetails = _getStatusDetails(history.status);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isRtl) ...[
          _buildTimelineGraphic(statusDetails, isLast),
          const SizedBox(width: 16),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                statusDetails['text'],
                textAlign: isRtl ? TextAlign.right : TextAlign.left,
                style: TextStyle(
                  fontWeight: FontWeight.bold, 
                  color: isDarkMode ? Colors.white : const Color(0xFF1E293B), 
                  fontSize: 14, 
                  fontFamily: 'Cairo'
                ),
              ),
              const SizedBox(height: 2),
              Text(
                history.note,
                textAlign: isRtl ? TextAlign.right : TextAlign.left,
                style: TextStyle(
                  color: isDarkMode ? const Color(0xFFCBD5E1) : const Color(0xFF64748B), 
                  fontSize: 12, 
                  fontFamily: 'Cairo'
                ),
              ),
              const SizedBox(height: 4),
              Text(
                history.changedAt,
                textAlign: isRtl ? TextAlign.right : TextAlign.left,
                style: TextStyle(
                  color: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8), 
                  fontSize: 10, 
                  fontFamily: 'Cairo'
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
        if (isRtl) ...[
          const SizedBox(width: 16),
          _buildTimelineGraphic(statusDetails, isLast),
        ],
      ],
    );
  }

  Widget _buildTimelineGraphic(Map<String, dynamic> statusDetails, bool isLast) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (statusDetails['color'] as Color).withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(
            statusDetails['icon'],
            color: statusDetails['color'],
            size: 18,
          ),
        ),
        if (!isLast)
          Container(
            width: 2,
            height: 50,
            color: const Color(0xFFE2E8F0),
          ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon, bool isRtl, bool isDarkMode) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      children: [
        Icon(icon, color: const Color(0xFF0EA5E9), size: 20),
        const SizedBox(width: 8),
        Text(
          label, 
          style: TextStyle(
            color: isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B), 
            fontSize: 14, 
            fontFamily: 'Cairo'
          )
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value, 
            style: TextStyle(
              color: isDarkMode ? Colors.white : const Color(0xFF1E293B), 
              fontSize: 14, 
              fontWeight: FontWeight.w600, 
              fontFamily: 'Cairo'
            ),
            softWrap: true,
            textAlign: isRtl ? TextAlign.right : TextAlign.left,
          ),
        ),
      ],
    );
  }
}





// import 'package:complain_management/Complaint_Model.dart';
// import 'package:complain_management/attachments_list_screen.dart';
// import 'package:complain_management/services/api_service.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get_utils/src/extensions/internacionalization.dart';

// class ComplaintDetailsScreen extends StatefulWidget {
//   final Complaint complaint;

//   const ComplaintDetailsScreen({super.key, required this.complaint});

//   @override
//   State<ComplaintDetailsScreen> createState() => _ComplaintDetailsScreenState();
// }

// class _ComplaintDetailsScreenState extends State<ComplaintDetailsScreen> {
//   bool _isLoading = true;
//   String? _errorMessage;

//   String? _referenceNumber;
//   String? _title;
//   String? _complaintType;
//   String? _description;
//   String? _status;
//   List<ComplaintHistory> _apiHistory = [];

//   int _attachmentsCount = 0;
//   bool _isLoadingCount = true;

//   @override
//   void initState() {
//     super.initState();
//     _fetchComplaintDetails();
//   }

//   Future<void> _fetchComplaintDetails() async {
//     try {
//       _fetchAttachmentsCount();

//       final data = await ApiService.getComplaintDetails(widget.complaint.id);

//       if (data != null) {
//         if (!mounted) return;
//         setState(() {
//           _referenceNumber = data['reference_number'];
//           _title = data['title'];
//           _complaintType = data['complaint_type'];
//           _description = data['description'];
//           _status = data['status'];

//           if (data['histories'] != null) {
//             _apiHistory = (data['histories'] as List)
//                 .map((h) => ComplaintHistory.fromJson(h))
//                 .toList();
//           }
//           _isLoading = false;
//         });
//       } else {
//         if (!mounted) return;
//         setState(() {
//           _errorMessage = 'فشل في تحميل تفاصيل الشكوى من السيرفر';
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _errorMessage = 'حدث خطأ أثناء الاتصال: $e';
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _fetchAttachmentsCount() async {
//     try {
//       final results = await ApiService.getComplaintAttachments(
//         int.parse(widget.complaint.id.toString()),
//       );

//       if (!mounted) return;

//       if (results != null) {
//         setState(() {
//           _attachmentsCount = results.length;
//         });
//       }
//     } catch (e) {
//       debugPrint("خطأ في جلب عدد المرفقات: $e");
//     } finally {
//       if (!mounted) return;

//       setState(() {
//         _isLoadingCount = false;
//       });
//     }
//   }

//   Map<String, dynamic> _getStatusDetails(String status) {
//     switch (status) {
//       case 'new':
//         return {'text': 'شكوى جديدة'.tr, 'color': Colors.teal, 'icon': Icons.fiber_new_rounded};
//       case 'under_review':
//         return {'text': 'قيد المراجعة'.tr, 'color': Colors.orange, 'icon': Icons.hourglass_empty_rounded};
//       case 'forwarded':
//         return {'text': 'تم التوجيه للقسم المختص'.tr, 'color': Colors.blue, 'icon': Icons.alt_route_rounded};
//       case 'resolved':
//         return {'text': 'تم حل الشكوى'.tr, 'color': Colors.green, 'icon': Icons.check_circle_rounded};
//       default:
//         return {'text': 'محدث'.tr, 'color': Colors.grey, 'icon': Icons.info_outline};
//     }
//   }

//   String _getArabicCategory(String? category) {
//     if (category == 'Administrative' || category == 'إدارية'.tr) return 'شكاوى إدارية'.tr;
//     if (category == 'Educational' || category == 'تعليمية'.tr) return 'شكاوى تعليمية'.tr;
//     if (category == 'Logistics' || category == 'لوجيستية'.tr) return 'شكاوى لوجيستية'.tr;
//     return category ?? 'غير محدد'.tr;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final displayStatus = _status ?? widget.complaint.status;
//     final displayTitle = _title ?? widget.complaint.title;
//     final displayCategory = _getArabicCategory(_complaintType ?? widget.complaint.category);
//     final displayDescription = _description ?? widget.complaint.description;
//     final displayReference = _referenceNumber ?? widget.complaint.id;
//     final displayHistory = _apiHistory.isNotEmpty ? _apiHistory : widget.complaint.history;

//     return Scaffold(
//       appBar: AppBar(
//         elevation: 4,
//         shadowColor: const Color(0xFF1E40AF).withOpacity(0.15),
//         centerTitle: true,
//         // السماح لـ Flutter بوضع زر الرجوع تلقائياً حسب اتجاه اللغة الحالي
//         automaticallyImplyLeading: true,
//         leading: IconButton(
//           // استخدام الأيقونة المتكيفة مع الاتجاه تلقائياً
//           icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title:  Text(
//           'تفاصيل الشكوى'.tr,
//           style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Cairo'),
//         ),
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
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Color(0xFFF8FAFC), Color(0xFFFFFFFF)],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         child: SafeArea(
//           child: _isLoading
//               ? const Center(child: CircularProgressIndicator())
//               : _errorMessage != null
//                   ? Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Text(_errorMessage!, style: const TextStyle(fontFamily: 'Cairo', color: Colors.red)),
//                           const SizedBox(height: 10),
//                           ElevatedButton(
//                             onPressed: () {
//                               setState(() {
//                                 _isLoading = true;
//                                 _errorMessage = null;
//                                 _isLoadingCount = true;
//                               });
//                               _fetchComplaintDetails();
//                             },
//                             child:  Text('إعادة المحاولة'.tr, style: TextStyle(fontFamily: 'Cairo')),
//                           )
//                         ],
//                       ),
//                     )
//                   : Padding(
//                       padding: const EdgeInsets.all(24.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start, // جعل العناصر تبدأ من بداية اتجاه اللغة الحالي
//                         children: [
//                           Expanded(
//                             child: SingleChildScrollView(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start, // يتكيف تلقائياً مع اليمين/اليسار
//                                 children: [
//                                   Container(
//                                     width: double.infinity,
//                                     padding: const EdgeInsets.all(20),
//                                     decoration: BoxDecoration(
//                                       color: Colors.white,
//                                       borderRadius: BorderRadius.circular(24),
//                                       boxShadow: [
//                                         BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 8)),
//                                       ],
//                                       border: Border.all(color: const Color(0xFFE2E8F0)),
//                                     ),
//                                     child: Column(
//                                       crossAxisAlignment: CrossAxisAlignment.start, // يتكيف تلقائياً
//                                       children: [
//                                         Row(
//                                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                           children: [
//                                             Container(
//                                               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
//                                               decoration: BoxDecoration(
//                                                 color: _getStatusDetails(displayStatus)['color'].withOpacity(0.12),
//                                                 borderRadius: BorderRadius.circular(100),
//                                               ),
//                                               child: Text(
//                                                 _getStatusDetails(displayStatus)['text'],
//                                                 style: TextStyle(
//                                                   color: _getStatusDetails(displayStatus)['color'], 
//                                                   fontSize: 12, 
//                                                   fontWeight: FontWeight.bold, 
//                                                   fontFamily: 'Cairo'
//                                                 ),
//                                               ),
//                                             ),
//                                             Text(
//                                               displayReference,
//                                               style: const TextStyle(color: Color(0xFF1E40AF), fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
//                                             ),
//                                           ],
//                                         ),
//                                         const SizedBox(height: 16),
//                                         Text(
//                                           displayTitle,
//                                           style: const TextStyle(color: Color(0xFF1E293B), fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
//                                         ),
//                                         const SizedBox(height: 8),
//                                         Text(
//                                           "${'تاريخ التقديم:'.tr} ${widget.complaint.date}",
                                          
//                                           style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontFamily: 'Cairo'),
//                                         ),
//                                         const Divider(height: 32, thickness: 1.2, color: Color(0xFFF1F5F9)),
//                                         _buildInfoRow('نوع الشكوى:'.tr, displayCategory, Icons.category_rounded),
//                                         const SizedBox(height: 16),
//                                          Text(
//                                           'الوصف التفصيلي:'.tr,
//                                           style: TextStyle(color: Color(0xFF475569), fontSize: 14, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
//                                         ),
//                                         const SizedBox(height: 6),
//                                         Container(
//                                           width: double.infinity,
//                                           padding: const EdgeInsets.all(14),
//                                           decoration: BoxDecoration(
//                                             color: const Color(0xFFF8FAFC),
//                                             borderRadius: BorderRadius.circular(16),
//                                           ),
//                                           child: Text(
//                                             displayDescription,
//                                             style: const TextStyle(color: Color(0xFF334155), fontSize: 13, height: 1.6, fontFamily: 'Cairo'),
//                                             textAlign: TextAlign.start, // جعل النص يبدأ حسب اتجاه لغة الجهاز المعتمدة
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
                                  
//                                   const SizedBox(height: 24),
                                  
//                                    Text(
//                                     'مراحل معالجة الشكوى'.tr,
//                                     style: TextStyle(color: Color(0xFF1E293B), fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
//                                   ),
//                                   const SizedBox(height: 16),
                                  
//                                   displayHistory.isEmpty 
//                                       ?  Center(child: Padding(
//                                           padding: EdgeInsets.all(8.0),
//                                           child: Text('لا توجد مراحل معالجة مسجلة حالياً'.tr, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.grey)),
//                                         ))
//                                       : ListView.builder(
//                                           shrinkWrap: true,
//                                           physics: const NeverScrollableScrollPhysics(),
//                                           itemCount: displayHistory.length,
//                                           itemBuilder: (context, index) {
//                                             final historyItem = displayHistory[(displayHistory.length - 1) - index];
//                                             final isLast = index == displayHistory.length - 1;
                                            
//                                             return _buildTimelineItem(historyItem, isLast);
//                                           },
//                                         ),
//                                 ],
//                               ),
//                             ),
//                           ),
                          
//                           const SizedBox(height: 16),
                          
//                           Container(
//                             width: double.infinity,
//                             height: 58,
//                             decoration: BoxDecoration(
//                               gradient: const LinearGradient(
//                                 colors: [Color(0xFF1D4ED8), Color(0xFF0284C7)],
//                                 begin: Alignment.topLeft,
//                                 end: Alignment.bottomRight,
//                               ),
//                               borderRadius: BorderRadius.circular(20),
//                               boxShadow: [
//                                 BoxShadow(color: const Color(0xFF1E40AF).withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 8)),
//                               ],
//                             ),
//                             child: ElevatedButton(
//                               onPressed: () {
//                                 Navigator.push(
//                                   context,
//                                   MaterialPageRoute(builder: (context) => AttachmentsListScreen(complaint: widget.complaint)),
//                                 ).then((_) {
//                                   if (!mounted) return;
//                                   setState(() => _isLoadingCount = true);
//                                   _fetchAttachmentsCount();
//                                 });
//                               },
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: Colors.transparent,
//                                 shadowColor: Colors.transparent,
//                                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//                               ),
//                               child: Row(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   _isLoadingCount
//                                       ? const SizedBox(
//                                           width: 16,
//                                           height: 16,
//                                           child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
//                                         )
//                                       : Text(
//                                           "${'عرض المرفقات'.tr}($_attachmentsCount)",
//                                           style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
//                                         ),
//                                   const SizedBox(width: 10),
//                                   const Icon(Icons.attach_file_rounded, color: Colors.white, size: 20),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTimelineItem(ComplaintHistory history, bool isLast) {
//     final statusDetails = _getStatusDetails(history.status);

//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisAlignment: MainAxisAlignment.start, // جعل التايم لاين يبدأ من بداية اتجاه الصفحة الفعلي
//       children: [
//         // الأيقونة والخط العمودي أولاً حسب اتجاه النظام
//         Column(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: (statusDetails['color'] as Color).withOpacity(0.12),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 statusDetails['icon'],
//                 color: statusDetails['color'],
//                 size: 18,
//               ),
//             ),
//             if (!isLast)
//               Container(
//                 width: 2,
//                 height: 50,
//                 color: const Color(0xFFE2E8F0),
//               ),
//           ],
//         ),
//         const SizedBox(width: 16),
//         // نصوص الشرح والتفاصيل تتبع الأيقونة
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start, // التكيف التلقائي مع اتجاه المحاذاة
//             children: [
//               Text(
//                 statusDetails['text'],
//                 style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B), fontSize: 14, fontFamily: 'Cairo'),
//               ),
//               const SizedBox(height: 2),
//               Text(
//                 history.note,
//                 style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, fontFamily: 'Cairo'),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 history.changedAt,
//                 style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10, fontFamily: 'Cairo'),
//               ),
//               const SizedBox(height: 20),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildInfoRow(String label, String value, IconData icon) {
//   return Row(
//     mainAxisAlignment: MainAxisAlignment.start,
//     crossAxisAlignment: CrossAxisAlignment.start, // مهم للالتفاف الصحيح
//     children: [
//       Icon(icon, color: const Color(0xFF0EA5E9), size: 20),
//       const SizedBox(width: 8),
//       Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 14, fontFamily: 'Cairo')),
//       const SizedBox(width: 6),
//       Expanded(
//         child: Text(
//           value, 
//           style: const TextStyle(color: Color(0xFF1E293B), fontSize: 14, fontWeight: FontWeight.w600, fontFamily: 'Cairo'),
//           softWrap: true, // يسمح بالتفاف النص
//         ),
//       ),
//     ],
//   );
// }
// }

