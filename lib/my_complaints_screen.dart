import 'package:complain_management/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:complain_management/Complaint_Model.dart';
import 'package:complain_management/complaint_details_screen.dart';
import 'package:get/get.dart';

class MyComplaintsScreen extends StatefulWidget {
  const MyComplaintsScreen({super.key});

  @override
  State<MyComplaintsScreen> createState() => _MyComplaintsScreenState();
}

class _MyComplaintsScreenState extends State<MyComplaintsScreen> {
  String _selectedFilter = 'الكل'.tr; 
  
  List<Complaint> _apiComplaints = [];
  bool _isLoading = true;
  String _errorMessage = '';

  // ✅ 1. إعادة ترتيب الفلاتر لتبدأ بـ "الكل"
  final List<String> _filters = [
    'الكل',
    'جديدة', 
    'جاري العمل عليها', 
    'منجزة', 
    'محولة للنائب الاداري', 
    'مرفوضة', 
  ];

  @override
  void initState() {
    super.initState();
    _loadComplaints();
  }

  Future<void> _loadComplaints() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final responseData = await ApiService.getMyComplaints();

      if (responseData != null && responseData['status'] == true && responseData['data'] != null) {
        final List<dynamic> complaintsJson = responseData['data'];
        setState(() {
          _apiComplaints = complaintsJson.map((json) => Complaint.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = responseData?['message'] ?? 'فشل في استرجاع البيانات المحدثة'.tr;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ غير متوقع أثناء معالجة البيانات.'.tr;
        _isLoading = false;
      });
    }
  }

  String _mapFilterToStatus(String filter) {
    if (filter == 'جديدة'.tr) return 'new';
    if (filter == 'جاري العمل عليها'.tr) return 'in_progress';
    if (filter == 'منجزة'.tr) return 'completed';
    if (filter == 'محولة للنائب الاداري'.tr) return 'forwarded';
    if (filter == 'مرفوضة'.tr) return 'rejected';
    return 'all';
  }

  Map<String, dynamic> _getStatusDetails(String status) {
    switch (status) {
      case 'new':
      case 'opened':
        return {'text': 'جديدة'.tr, 'color': const Color(0xFF0284C7)};

      case 'in_progress':
      case 'processing':
      case 'under_review':
        return {'text': 'جاري العمل عليها'.tr, 'color': const Color(0xFFF59E0B)};

      case 'completed':
      case 'resolved':
        return {'text': 'منجزة'.tr, 'color': const Color(0xFF10B981)};

      case 'forwarded':
      case 'forwarded_to_vp':
        return {'text': 'محولة للنائب الاداري'.tr, 'color': const Color(0xFF6366F1)};

      case 'rejected':
        return {'text': 'مرفوضة'.tr, 'color': const Color(0xFFEF4444)};

      default:
        return {'text': status.tr, 'color': const Color(0xFF64748B)};
    }
  }

  String _getLocalizedCategory(String category) {
    final cleanCategory = category.trim().toLowerCase();
    if (cleanCategory == 'administrative' || cleanCategory == 'إدارية'.tr) {
      return 'شكاوى إدارية'.tr;
    } else if (cleanCategory == 'educational' || cleanCategory == 'تعليمية'.tr) {
      return 'شكاوى تعليمية'.tr;
    } else if (cleanCategory == 'logistics' || cleanCategory == 'لوجيستية'.tr) {
      return 'شكاوى لوجيستية'.tr;
    }
    return category.tr;
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    final String mappedStatus = _mapFilterToStatus(_selectedFilter);
    final filteredComplaints = mappedStatus == 'all'
        ? _apiComplaints
        : _apiComplaints.where((c) {
            if (mappedStatus == 'in_progress') {
              return c.status == 'in_progress' || c.status == 'processing' || c.status == 'under_review';
            }
            if (mappedStatus == 'forwarded') {
              return c.status == 'forwarded' || c.status == 'forwarded_to_vp';
            }
            if (mappedStatus == 'completed') {
              return c.status == 'completed' || c.status == 'resolved';
            }
            return c.status == mappedStatus;
          }).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 4,
        shadowColor: const Color(0xFF1E40AF).withOpacity(0.15),
        centerTitle: true,
        leading: Container(
          alignment: isRtl ? Alignment.centerLeft : Alignment.centerRight,
          child: IconButton(
            icon: Icon(
              isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded, 
              color: Colors.white, 
              size: 18
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          'شكاويّ المقدمة'.tr,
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
      body: Column(
        children: [
          // شريط الفلاتر
          Container(
            color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              // ✅ 2. إزالة reverse: isRtl ليعمل التمرير بشكل طبيعي مع اتجاه اللغة
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: _filters.map((filter) {
                  final localizedFilter = filter.tr;
                  final isSelected = _selectedFilter == localizedFilter;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: ChoiceChip(
                      label: Text(
                        localizedFilter,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isSelected 
                              ? Colors.white 
                              : (isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: isDarkMode ? const Color(0xFF2563EB) : const Color(0xFF1D4ED8),
                      backgroundColor: isDarkMode ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                      onSelected: (bool selected) {
                        setState(() {
                          _selectedFilter = localizedFilter;
                        });
                      },
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
                      side: BorderSide.none,
                      showCheckmark: false,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // القائمة والكرت المطور
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1D4ED8))))
                : _errorMessage.isNotEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                              const SizedBox(height: 12),
                              Text(_errorMessage, style: const TextStyle(fontFamily: 'Cairo', color: Colors.redAccent, fontSize: 13), textAlign: TextAlign.center),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: _loadComplaints,
                                icon: const Icon(Icons.refresh, size: 16),
                                label: Text('إعادة المحاولة'.tr, style: const TextStyle(fontFamily: 'Cairo')),
                              )
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        color: const Color(0xFF1D4ED8),
                        backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                        onRefresh: _loadComplaints,
                        child: filteredComplaints.isEmpty
                            ? ListView(
                                children: [
                                  SizedBox(height: MediaQuery.of(context).size.height * 0.25),
                                  Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.layers_clear_outlined, size: 48, color: Color(0xFF94A3B8)),
                                        const SizedBox(height: 12),
                                        Text(
                                          'لا توجد شكاوى تندرج تحت هذه الفئة حالياً'.tr,
                                          style: const TextStyle(fontFamily: 'Cairo', color: Color(0xFF94A3B8), fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(20),
                                itemCount: filteredComplaints.length,
                                itemBuilder: (context, index) {
                                  final item = filteredComplaints[index];
                                  final statusInfo = _getStatusDetails(item.status);

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0), 
                                        width: 1.2
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.02), 
                                          blurRadius: 12, 
                                          offset: const Offset(0, 4)
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: InkWell(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(builder: (context) => ComplaintDetailsScreen(complaint: item)),
                                          );
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(16.0),
                                          child: Column(
                                            crossAxisAlignment: isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: (statusInfo['color'] as Color).withOpacity(0.1),
                                                      borderRadius: BorderRadius.circular(100),
                                                    ),
                                                    child: Text(
                                                      statusInfo['text'],
                                                      style: TextStyle(
                                                        color: statusInfo['color'],
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.bold,
                                                        fontFamily: 'Cairo',
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    item.referenceNumber,
                                                    style: TextStyle(
                                                      color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1D4ED8),
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.bold,
                                                      fontFamily: 'Cairo',
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 12),
                                              Align(
                                                alignment: isRtl ? Alignment.centerLeft : Alignment.centerRight,
                                                child: Text(
                                                  item.title,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.bold,
                                                    fontFamily: 'Cairo',
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              
                                              Row(
                                                mainAxisAlignment: isRtl ? MainAxisAlignment.start : MainAxisAlignment.end,
                                                mainAxisSize: MainAxisSize.max,
                                                children: [
                                                  if (isRtl) const Icon(Icons.bookmark_outline_rounded, size: 14, color: Color(0xFF94A3B8)),
                                                  if (!isRtl) const SizedBox(width: 4),
                                                  
                                                  Text(
                                                    _getLocalizedCategory(item.category),
                                                    style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontFamily: 'Cairo'),
                                                  ),
                                                  
                                                  if (!isRtl) const SizedBox(width: 4),
                                                  if (!isRtl) const Icon(Icons.bookmark_outline_rounded, size: 14, color: Color(0xFF94A3B8)),
                                                ],
                                              ),
                                              const Divider(height: 24, thickness: 1, color: Color(0xFFF1F5F9)),
                                              
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    '${'تاريخ التقديم'.tr}: ${item.date}',
                                                    style: TextStyle(
                                                      color: isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B), 
                                                      fontSize: 11, 
                                                      fontFamily: 'Cairo'
                                                    ),
                                                  ),
                                                  Icon(
                                                    isRtl ? Icons.arrow_back_ios_new_rounded : Icons.arrow_forward_ios_rounded, 
                                                    size: 14, 
                                                    color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1D4ED8)
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
          ),
        ],
      ),
    );
  }
}










// import 'package:complain_management/services/api_service.dart';
// import 'package:flutter/material.dart';
// import 'package:complain_management/Complaint_Model.dart';
// import 'package:complain_management/complaint_details_screen.dart';
// import 'package:get/get.dart';

// class MyComplaintsScreen extends StatefulWidget {
//   const MyComplaintsScreen({super.key});

//   @override
//   State<MyComplaintsScreen> createState() => _MyComplaintsScreenState();
// }

// class _MyComplaintsScreenState extends State<MyComplaintsScreen> {
//   String _selectedFilter = 'الكل'.tr; 
  
//   List<Complaint> _apiComplaints = [];
//   bool _isLoading = true;
//   String _errorMessage = '';

//   final List<String> _filters = [
//     'مرفوضة', 
//     'محولة للنائب الاداري', 
//     'منجزة', 
//     'جاري العمل عليها', 
//     'جديدة', 
//     'الكل'
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _loadComplaints();
//   }

//   Future<void> _loadComplaints() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = '';
//     });

//     try {
//       final responseData = await ApiService.getMyComplaints();

//       if (responseData != null && responseData['status'] == true && responseData['data'] != null) {
//         final List<dynamic> complaintsJson = responseData['data'];
//         setState(() {
//           _apiComplaints = complaintsJson.map((json) => Complaint.fromJson(json)).toList();
//           _isLoading = false;
//         });
//       } else {
//         setState(() {
//           _errorMessage = responseData?['message'] ?? 'فشل في استرجاع البيانات المحدثة'.tr;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'حدث خطأ غير متوقع أثناء معالجة البيانات.'.tr;
//         _isLoading = false;
//       });
//     }
//   }

//   String _mapFilterToStatus(String filter) {
//   if (filter == 'جديدة'.tr) return 'new';
//   if (filter == 'جاري العمل عليها'.tr) return 'in_progress'; // سنطابقها في التصفية بالفلتر
//   if (filter == 'منجزة'.tr) return 'completed';
//   if (filter == 'محولة للنائب الاداري'.tr) return 'forwarded';
//   if (filter == 'مرفوضة'.tr) return 'rejected';
//   return 'all';
// }

//   Map<String, dynamic> _getStatusDetails(String status) {
//   switch (status) {
//     case 'new':
//     case 'opened':
//       return {'text': 'جديدة'.tr, 'color': const Color(0xFF0284C7)};

//     // 👈 إضافة processing و under_review لظهور النص بالعربي ولون برتقالي
//     case 'in_progress':
//     case 'processing':
//     case 'under_review':
//       return {'text': 'جاري العمل عليها'.tr, 'color': const Color(0xFFF59E0B)};

//     case 'completed':
//     case 'resolved':
//       return {'text': 'منجزة'.tr, 'color': const Color(0xFF10B981)};

//     case 'forwarded':
//     case 'forwarded_to_vp':
//       return {'text': 'محولة للنائب الاداري'.tr, 'color': const Color(0xFF6366F1)};

//     case 'rejected':
//       return {'text': 'مرفوضة'.tr, 'color': const Color(0xFFEF4444)};

//     default:
//       return {'text': status.tr, 'color': const Color(0xFF64748B)};
//   }
// }

//   String _getLocalizedCategory(String category) {
//     final cleanCategory = category.trim().toLowerCase();
//     if (cleanCategory == 'administrative' || cleanCategory == 'إدارية'.tr) {
//       return 'شكاوى إدارية'.tr;
//     } else if (cleanCategory == 'educational' || cleanCategory == 'تعليمية'.tr) {
//       return 'شكاوى تعليمية'.tr;
//     } else if (cleanCategory == 'logistics' || cleanCategory == 'لوجيستية'.tr) {
//       return 'شكاوى لوجيستية'.tr;
//     }
//     return category.tr;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isRtl = Directionality.of(context) == TextDirection.rtl;
//     // 🎭 كشف حالة الثيم الحالي
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
//     final String mappedStatus = _mapFilterToStatus(_selectedFilter);
// final filteredComplaints = mappedStatus == 'all'
//     ? _apiComplaints
//     : _apiComplaints.where((c) {
//         if (mappedStatus == 'in_progress') {
//           // 👈 هنا يتم فحص كل القيم التي تعبر عن جاري العمل من الباك إند
//           return c.status == 'in_progress' || c.status == 'processing' || c.status == 'under_review';
//         }
//         if (mappedStatus == 'forwarded') {
//           return c.status == 'forwarded' || c.status == 'forwarded_to_vp';
//         }
//         if (mappedStatus == 'completed') {
//           return c.status == 'completed' || c.status == 'resolved';
//         }
//         return c.status == mappedStatus;
//       }).toList();

//     return Scaffold(
//       backgroundColor: Theme.of(context).scaffoldBackgroundColor, // خلفية متجاوبة
//       appBar: AppBar(
//         elevation: 4,
//         shadowColor: const Color(0xFF1E40AF).withOpacity(0.15),
//         centerTitle: true,
//         leading: Container(
//           alignment: isRtl ? Alignment.centerLeft : Alignment.centerRight,
//           child: IconButton(
//             icon: Icon(
//               isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded, 
//               color: Colors.white, 
//               size: 18
//             ),
//             onPressed: () => Navigator.pop(context),
//           ),
//         ),
//         title: Text(
//           'شكاويّ المقدمة'.tr,
//           style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Cairo'),
//         ),
//         flexibleSpace: Container(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: isDarkMode 
//                   ? [const Color(0xFF1E3A8A), const Color(0xFF0F172A)] // ألوان تدرج داكنة للأشرطة
//                   : [const Color(0xFF1D4ED8), const Color(0xFF0284C7)],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//       ),
//       body: Column(
//         children: [
//           // شريط الفلاتر متجاوب اللون
//           Container(
//             color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
//             padding: const EdgeInsets.symmetric(vertical: 14),
//             child: SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               reverse: isRtl, 
//               padding: const EdgeInsets.symmetric(horizontal: 16),
//               child: Row(
//                 children: _filters.map((filter) {
//                   final localizedFilter = filter.tr;
//                   final isSelected = _selectedFilter == localizedFilter;
//                   return Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 5),
//                     child: ChoiceChip(
//                       label: Text(
//                         localizedFilter,
//                         style: TextStyle(
//                           fontFamily: 'Cairo',
//                           fontSize: 12,
//                           fontWeight: FontWeight.bold,
//                           color: isSelected 
//                               ? Colors.white 
//                               : (isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
//                         ),
//                       ),
//                       selected: isSelected,
//                       selectedColor: isDarkMode ? const Color(0xFF2563EB) : const Color(0xFF1D4ED8),
//                       backgroundColor: isDarkMode ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
//                       onSelected: (bool selected) {
//                         setState(() {
//                           _selectedFilter = localizedFilter;
//                         });
//                       },
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
//                       side: BorderSide.none,
//                       showCheckmark: false,
//                       materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//                     ),
//                   );
//                 }).toList(),
//               ),
//             ),
//           ),

//           // القائمة والكرت المطور
//           Expanded(
//             child: _isLoading
//                 ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1D4ED8))))
//                 : _errorMessage.isNotEmpty
//                     ? Center(
//                         child: Padding(
//                           padding: const EdgeInsets.all(20.0),
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
//                               const SizedBox(height: 12),
//                               Text(_errorMessage, style: const TextStyle(fontFamily: 'Cairo', color: Colors.redAccent, fontSize: 13), textAlign: TextAlign.center),
//                               const SizedBox(height: 16),
//                               ElevatedButton.icon(
//                                 onPressed: _loadComplaints,
//                                 icon: const Icon(Icons.refresh, size: 16),
//                                 label: Text('إعادة المحاولة'.tr, style: const TextStyle(fontFamily: 'Cairo')),
//                               )
//                             ],
//                           ),
//                         ),
//                       )
//                     : RefreshIndicator(
//                         color: const Color(0xFF1D4ED8),
//                         backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
//                         onRefresh: _loadComplaints,
//                         child: filteredComplaints.isEmpty
//                             ? ListView(
//                                 children: [
//                                   SizedBox(height: MediaQuery.of(context).size.height * 0.25),
//                                   Center(
//                                     child: Column(
//                                       mainAxisAlignment: MainAxisAlignment.center,
//                                       children: [
//                                         const Icon(Icons.layers_clear_outlined, size: 48, color: Color(0xFF94A3B8)),
//                                         const SizedBox(height: 12),
//                                         Text(
//                                           'لا توجد شكاوى تندرج تحت هذه الفئة حالياً'.tr,
//                                           style: const TextStyle(fontFamily: 'Cairo', color: Color(0xFF94A3B8), fontSize: 13),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               )
//                             : ListView.builder(
//                                 padding: const EdgeInsets.all(20),
//                                 itemCount: filteredComplaints.length,
//                                 itemBuilder: (context, index) {
//                                   final item = filteredComplaints[index];
//                                   final statusInfo = _getStatusDetails(item.status);

//                                   return Container(
//                                     margin: const EdgeInsets.only(bottom: 16),
//                                     decoration: BoxDecoration(
//                                       color: isDarkMode ? const Color(0xFF1E293B) : Colors.white, // ألوان خلفية الكروت متجاوبة
//                                       borderRadius: BorderRadius.circular(20),
//                                       border: Border.all(
//                                         color: isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0), 
//                                         width: 1.2
//                                       ),
//                                       boxShadow: [
//                                         BoxShadow(
//                                           color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.02), 
//                                           blurRadius: 12, 
//                                           offset: const Offset(0, 4)
//                                         ),
//                                       ],
//                                     ),
//                                     child: ClipRRect(
//                                       borderRadius: BorderRadius.circular(20),
//                                       child: InkWell(
//                                         onTap: () {
//                                           Navigator.push(
//                                             context,
//                                             MaterialPageRoute(builder: (context) => ComplaintDetailsScreen(complaint: item)),
//                                           );
//                                         },
//                                         child: Padding(
//                                           padding: const EdgeInsets.all(16.0),
//                                           child: Column(
//                                             crossAxisAlignment: isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//                                             children: [
//                                               Row(
//                                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                 children: [
//                                                   Container(
//                                                     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//                                                     decoration: BoxDecoration(
//                                                       color: (statusInfo['color'] as Color).withOpacity(0.1),
//                                                       borderRadius: BorderRadius.circular(100),
//                                                     ),
//                                                     child: Text(
//                                                       statusInfo['text'],
//                                                       style: TextStyle(
//                                                         color: statusInfo['color'],
//                                                         fontSize: 11,
//                                                         fontWeight: FontWeight.bold,
//                                                         fontFamily: 'Cairo',
//                                                       ),
//                                                     ),
//                                                   ),
//                                                   Text(
//                                                     item.referenceNumber,
//                                                     style: TextStyle(
//                                                       color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1D4ED8),
//                                                       fontSize: 13,
//                                                       fontWeight: FontWeight.bold,
//                                                       fontFamily: 'Cairo',
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                               const SizedBox(height: 12),
//                                               Align(
//                                                 alignment: isRtl ? Alignment.centerLeft : Alignment.centerRight,
//                                                 child: Text(
//                                                   item.title,
//                                                   maxLines: 1,
//                                                   overflow: TextOverflow.ellipsis,
//                                                   style: TextStyle(
//                                                     color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
//                                                     fontSize: 15,
//                                                     fontWeight: FontWeight.bold,
//                                                     fontFamily: 'Cairo',
//                                                   ),
//                                                 ),
//                                               ),
//                                               const SizedBox(height: 8),
                                              
//                                               Row(
//                                                 mainAxisAlignment: isRtl ? MainAxisAlignment.start : MainAxisAlignment.end,
//                                                 mainAxisSize: MainAxisSize.max,
//                                                 children: [
//                                                   if (isRtl) const Icon(Icons.bookmark_outline_rounded, size: 14, color: Color(0xFF94A3B8)),
//                                                   if (!isRtl) const SizedBox(width: 4),
                                                  
//                                                   Text(
//                                                     _getLocalizedCategory(item.category),
//                                                     style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontFamily: 'Cairo'),
//                                                   ),
                                                  
//                                                   if (!isRtl) const SizedBox(width: 4),
//                                                   if (!isRtl) const Icon(Icons.bookmark_outline_rounded, size: 14, color: Color(0xFF94A3B8)),
//                                                 ],
//                                               ),
//                                               const Divider(height: 24, thickness: 1, color: Color(0xFFF1F5F9)),
                                              
//                                               Row(
//                                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                 children: [
//                                                   Text(
//                                                     '${'تاريخ التقديم'.tr}: ${item.date}',
//                                                     style: TextStyle(
//                                                       color: isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B), 
//                                                       fontSize: 11, 
//                                                       fontFamily: 'Cairo'
//                                                     ),
//                                                   ),
//                                                   Icon(
//                                                     isRtl ? Icons.arrow_back_ios_new_rounded : Icons.arrow_forward_ios_rounded, 
//                                                     size: 14, 
//                                                     color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1D4ED8)
//                                                   ),
//                                                 ],
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   );
//                                 },
//                               ),
//                       ),
//           ),
//         ],
//       ),
//     );
//   }
// }



// import 'package:complain_management/services/api_service.dart';
// import 'package:flutter/material.dart';
// import 'package:complain_management/Complaint_Model.dart';
// import 'package:complain_management/complaint_details_screen.dart';
// import 'package:get/get.dart';

// class MyComplaintsScreen extends StatefulWidget {
//   const MyComplaintsScreen({super.key});

//   @override
//   State<MyComplaintsScreen> createState() => _MyComplaintsScreenState();
// }

// class _MyComplaintsScreenState extends State<MyComplaintsScreen> {
//   String _selectedFilter = 'الكل'.tr; 
  
//   List<Complaint> _apiComplaints = [];
//   bool _isLoading = true;
//   String _errorMessage = '';

//   final List<String> _filters = [
//     'مرفوضة', 
//     'محولة للنائب الاداري', 
//     'منجزة', 
//     'جاري العمل عليها', 
//     'جديدة', 
//     'الكل'
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _loadComplaints();
//   }

//   Future<void> _loadComplaints() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = '';
//     });

//     try {
//       final responseData = await ApiService.getMyComplaints();

//       if (responseData != null && responseData['status'] == true && responseData['data'] != null) {
//         final List<dynamic> complaintsJson = responseData['data'];
//         setState(() {
//           _apiComplaints = complaintsJson.map((json) => Complaint.fromJson(json)).toList();
//           _isLoading = false;
//         });
//       } else {
//         setState(() {
//           _errorMessage = responseData?['message'] ?? 'فشل في استرجاع البيانات المحدثة'.tr;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'حدث خطأ غير متوقع أثناء معالجة البيانات.'.tr;
//         _isLoading = false;
//       });
//     }
//   }

//   String _mapFilterToStatus(String filter) {
//     if (filter == 'جديدة'.tr) return 'new';
//     if (filter == 'جاري العمل عليها'.tr) return 'in_progress';
//     if (filter == 'منجزة'.tr) return 'completed';
//     if (filter == 'محولة للنائب الاداري'.tr) return 'forwarded_to_vp';
//     if (filter == 'مرفوضة'.tr) return 'rejected';
//     return 'all';
//   }

//   Map<String, dynamic> _getStatusDetails(String status) {
//     switch (status) {
//       case 'new':
//         return {'text': 'جديدة'.tr, 'color': const Color(0xFF0284C7)};
//       case 'in_progress':
//         return {'text': 'جاري العمل عليها'.tr, 'color': const Color(0xFFF59E0B)};
//       case 'completed':
//         return {'text': 'منجزة'.tr, 'color': const Color(0xFF10B981)};
//       case 'forwarded_to_vp':
//         return {'text': 'محولة للنائب الاداري'.tr, 'color': const Color(0xFF6366F1)};
//       case 'rejected':
//         return {'text': 'مرفوضة'.tr, 'color': const Color(0xFFEF4444)};
//       default:
//         return {'text': status, 'color': const Color(0xFF64748B)};
//     }
//   }

//   String _getLocalizedCategory(String category) {
//     final cleanCategory = category.trim().toLowerCase();
//     if (cleanCategory == 'administrative' || cleanCategory == 'إدارية'.tr) {
//       return 'شكاوى إدارية'.tr;
//     } else if (cleanCategory == 'educational' || cleanCategory == 'تعليمية'.tr) {
//       return 'شكاوى تعليمية'.tr;
//     } else if (cleanCategory == 'logistics' || cleanCategory == 'لوجيستية'.tr) {
//       return 'شكاوى لوجيستية'.tr;
//     }
//     return category.tr;
//   }

//   @override
//   Widget build(BuildContext context) {
//     // 🌍 تحديد اتجاه اللغة الحالي للواجهة
//     final isRtl = Directionality.of(context) == TextDirection.rtl;
    
//     final String mappedStatus = _mapFilterToStatus(_selectedFilter);
//     final filteredComplaints = mappedStatus == 'all'
//         ? _apiComplaints
//         : _apiComplaints.where((c) => c.status == mappedStatus).toList();

//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//             appBar: AppBar(
//         elevation: 4,
//         shadowColor: const Color(0xFF1E40AF).withOpacity(0.15),
//         centerTitle: true,
//         //automaticallyImplyLeading: false, // مهم جداً لمنع ظهور سهم افتراضي
        
//         // ✅ التعديل هنا: استخدام Row للتحكم بمكان السهم بدقة
//         leading: Container(
//           alignment: isRtl ? Alignment.centerLeft : Alignment.centerRight,
//           child: IconButton(
//             icon: Icon(
//               // الأيقونة نفسها تتغير حسب اللغة لضمان أن رأس السهم يشير للخارج
//               isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded, 
//               color: Colors.white, 
//               size: 18
//             ),
//             onPressed: () => Navigator.pop(context),
//           ),
//         ),
        
        
//         title: Text(
//           'شكاويّ المقدمة'.tr,
//           style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Cairo'),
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
//       body: Column(
//         children: [
//           // شريط الفلاتر
//           Container(
//             color: Colors.white,
//             padding: const EdgeInsets.symmetric(vertical: 14),
//             child: SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               reverse: isRtl, 
//               padding: const EdgeInsets.symmetric(horizontal: 16),
//               child: Row(
//                 children: _filters.map((filter) {
//                   final localizedFilter = filter.tr;
//                   final isSelected = _selectedFilter == localizedFilter;
//                   return Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 5),
//                     child: ChoiceChip(
//                       label: Text(
//                         localizedFilter,
//                         style: TextStyle(
//                           fontFamily: 'Cairo',
//                           fontSize: 12,
//                           fontWeight: FontWeight.bold,
//                           color: isSelected ? Colors.white : const Color(0xFF64748B),
//                         ),
//                       ),
//                       selected: isSelected,
//                       selectedColor: const Color(0xFF1D4ED8),
//                       backgroundColor: const Color(0xFFF1F5F9),
//                       onSelected: (bool selected) {
//                         setState(() {
//                           _selectedFilter = localizedFilter;
//                         });
//                       },
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
//                       side: BorderSide.none,
//                       showCheckmark: false,
//                       materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//                     ),
//                   );
//                 }).toList(),
//               ),
//             ),
//           ),

//           // القائمة والكرت المطور
//           Expanded(
//             child: _isLoading
//                 ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1D4ED8))))
//                 : _errorMessage.isNotEmpty
//                     ? Center(
//                         child: Padding(
//                           padding: const EdgeInsets.all(20.0),
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
//                               const SizedBox(height: 12),
//                               Text(_errorMessage, style: const TextStyle(fontFamily: 'Cairo', color: Colors.redAccent, fontSize: 13), textAlign: TextAlign.center),
//                               const SizedBox(height: 16),
//                               ElevatedButton.icon(
//                                 onPressed: _loadComplaints,
//                                 icon: const Icon(Icons.refresh, size: 16),
//                                 label: Text('إعادة المحاولة'.tr, style: const TextStyle(fontFamily: 'Cairo')),
//                               )
//                             ],
//                           ),
//                         ),
//                       )
//                     : RefreshIndicator(
//                         color: const Color(0xFF1D4ED8),
//                         backgroundColor: Colors.white,
//                         onRefresh: _loadComplaints,
//                         child: filteredComplaints.isEmpty
//                             ? ListView(
//                                 children: [
//                                   SizedBox(height: MediaQuery.of(context).size.height * 0.25),
//                                   Center(
//                                     child: Column(
//                                       mainAxisAlignment: MainAxisAlignment.center,
//                                       children: [
//                                         const Icon(Icons.layers_clear_outlined, size: 48, color: Color(0xFF94A3B8)),
//                                         const SizedBox(height: 12),
//                                         Text(
//                                           'لا توجد شكاوى تندرج تحت هذه الفئة حالياً'.tr,
//                                           style: const TextStyle(fontFamily: 'Cairo', color: Color(0xFF94A3B8), fontSize: 13),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               )
//                             : ListView.builder(
//                                 padding: const EdgeInsets.all(20),
//                                 itemCount: filteredComplaints.length,
//                                 itemBuilder: (context, index) {
//                                   final item = filteredComplaints[index];
//                                   final statusInfo = _getStatusDetails(item.status);

//                                   return Container(
//                                     margin: const EdgeInsets.only(bottom: 16),
//                                     decoration: BoxDecoration(
//                                       color: Colors.white,
//                                       borderRadius: BorderRadius.circular(20),
//                                       border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
//                                       boxShadow: [
//                                         BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 12, offset: const Offset(0, 4)),
//                                       ],
//                                     ),
//                                     child: ClipRRect(
//                                       borderRadius: BorderRadius.circular(20),
//                                       child: InkWell(
//                                         onTap: () {
//                                           Navigator.push(
//                                             context,
//                                             MaterialPageRoute(builder: (context) => ComplaintDetailsScreen(complaint: item)),
//                                           );
//                                         },
//                                         child: Padding(
//                                           padding: const EdgeInsets.all(16.0),
//                                           child: Column(
//                                             // 🔄 هنا التعديل السحري للمحاذاة:
//                                             // إذا كان الاتجاه عربي (Rtl) تصبح المحاذاة لليمين (End) أي تحت الـ CMP مباشرة.
//                                             // إذا كان الاتجاه إنجليزي تصبح المحاذاة لليسار (Start) أي تحت كبسولة الحالة.
//                                             crossAxisAlignment: isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//                                             children: [
//                                               Row(
//                                                 // السطر العلوي يحافظ على الكبسولة والـ ID في أطراف الكرت دائماً حسب اتجاه اللغة
//                                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                 children: [
//                                                   Container(
//                                                     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//                                                     decoration: BoxDecoration(
//                                                       color: (statusInfo['color'] as Color).withOpacity(0.1),
//                                                       borderRadius: BorderRadius.circular(100),
//                                                     ),
//                                                     child: Text(
//                                                       statusInfo['text'],
//                                                       style: TextStyle(
//                                                         color: statusInfo['color'],
//                                                         fontSize: 11,
//                                                         fontWeight: FontWeight.bold,
//                                                         fontFamily: 'Cairo',
//                                                       ),
//                                                     ),
//                                                   ),
//                                                   Text(
//                                                     item.referenceNumber,
//                                                     style: const TextStyle(
//                                                       color: Color(0xFF1D4ED8),
//                                                       fontSize: 13,
//                                                       fontWeight: FontWeight.bold,
//                                                       fontFamily: 'Cairo',
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                               const SizedBox(height: 12),
//                                                Align(
//                                                 alignment: isRtl ? Alignment.centerLeft : Alignment.centerRight,
//                                                 child: Text(
//                                                   item.title,
//                                                   maxLines: 1,
//                                                   overflow: TextOverflow.ellipsis,
//                                                   style: const TextStyle(
//                                                     color: Color(0xFF1E293B),
//                                                     fontSize: 15,
//                                                     fontWeight: FontWeight.bold,
//                                                     fontFamily: 'Cairo',
//                                                   ),
//                                                 ),
//                                               ),
//                                               const SizedBox(height: 8),
                                              
//                                               // سطر تصنيف الشكوى والأيقونة مع ضبط اتجاه العناصر داخلياً
//                                                Row(
//                                                 mainAxisAlignment: isRtl ? MainAxisAlignment.start : MainAxisAlignment.end,
//                                                 mainAxisSize: MainAxisSize.max, // مهم جداً لضمان أخذ العرض كاملاً للمحاذاة الصحيحة
//                                                 children: [
//                                                   if (isRtl) const Icon(Icons.bookmark_outline_rounded, size: 14, color: Color(0xFF94A3B8)),
//                                                   if (!isRtl) const SizedBox(width: 4),
                                                  
//                                                   Text(
//                                                     _getLocalizedCategory(item.category),
//                                                     style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontFamily: 'Cairo'),
//                                                   ),
                                                  
//                                                   if (isRtl) const SizedBox(width: 4),
//                                                   if (isRtl) const Icon(Icons.bookmark_outline_rounded, size: 14, color: Color(0xFF94A3B8)),
//                                                 ],
//                                               ),
//                                               const Divider(height: 24, thickness: 1, color: Color(0xFFF1F5F9)),
                                              
//                                               // السطر السفلي (التاريخ وسهم التفاصيل)
//                                               Row(
//                                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                 children: [
//                                                   Text(
//                                                     '${'تاريخ التقديم'.tr}: ${item.date}',
//                                                     style: const TextStyle(color: Color(0xFF64748B), fontSize: 11, fontFamily: 'Cairo'),
//                                                   ),
//                                                   Icon(
//                                                     isRtl ? Icons.arrow_back_ios_new_rounded : Icons.arrow_forward_ios_rounded, 
//                                                     size: 14, 
//                                                     color: const Color(0xFF1D4ED8)
//                                                   ),
//                                                 ],
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   );
//                                 },
//                               ),
//                       ),
//           ),
//         ],
//       ),
//     );
//   }
// }




