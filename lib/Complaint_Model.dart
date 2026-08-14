// 1. كلاس فرعي لتمثيل كل خطوة في سجل الشكوى (كما هو)
class ComplaintHistory {
  final String status;
  final String note;
  final String changedAt;

  ComplaintHistory({
    required this.status,
    required this.note,
    required this.changedAt,
  });

  // 🌟 أضيفي هذه الدالة (Constructor) ليختفي الخطأ تماماً تحت الـ fromJson
  factory ComplaintHistory.fromJson(Map<String, dynamic> json) {
    return ComplaintHistory(
      // تأكدي أن المفاتيح 'status' و 'note' و 'created_at' تطابق ما يرسله سيرفر لارافل
      status: json['status'] ?? 'under_review', 
      note: json['note'] ?? 'لا توجد ملاحظات',
      // إذا كان السيرفر يرسل الحقل باسم created_at نقوم بتحويله هنا لنص
      changedAt: json['created_at'] ?? json['changed_at'] ?? '', 
    );
  }
}

// 2. كلاس الشكوى الرئيسي المحدث
class Complaint {
  final String id;
  final String referenceNumber;
  final String title;
  final String category;
  final String date;
  final String status;
  final String description; // حقل اختياري إذا لم يأتِ من السيرفر نضع قيمة افتراضية
  final List<dynamic> attachments;
  final List<dynamic> history;

  Complaint({
    required this.id,
    required this.referenceNumber,
    required this.title,
    required this.category,
    required this.date,
    required this.status,
    this.description = '',
    this.attachments = const [],
    this.history = const [],
  });

  // المصنع الذكي لتحويل الـ الـ الـ JSON القادم من اللارافيل إلى كائن فلاتر
  factory Complaint.fromJson(Map<String, dynamic> json) {
    // معالجة التاريخ لاقتصاص الوقت وعرض السنة-الشهر-اليوم فقط
    String rawDate = json['created_at'] ?? '';
    String formattedDate = rawDate.contains('T') ? rawDate.split('T')[0] : rawDate;

    return Complaint(
      id: json['id'].toString(), // تحويل الـ int إلى String ليتوافق مع واجهتكِ
      referenceNumber: json['reference_number'] ?? '',
      title: json['title'] ?? '',
      category: json['complaint_type'] ?? 'General',
      date: formattedDate,
      status: json['status'] ?? 'new', // القيمة الافتراضية القادمة من السيرفر هي 'new'
    );
  }
}