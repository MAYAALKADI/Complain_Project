import 'package:complain_management/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';

class AddComplaintScreen extends StatefulWidget {
  final String initialCategory;

  const AddComplaintScreen({super.key, required this.initialCategory});

  @override
  State<AddComplaintScreen> createState() => _AddComplaintScreenState();
}

class _AddComplaintScreenState extends State<AddComplaintScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String? _selectedCategory;

  bool _isAnonymous = false;
  bool _isLoading = false;

  List<PlatformFile> _pickedFiles = [];
  final int _maxFilesLimit = 5;

  final List<String> _categories = [
    'شكاوى تعليمية',
    'شكاوى إدارية',
    'شكاوى لوجيستية',
  ];

  @override
  void initState() {
    super.initState();

    if (_categories.contains(widget.initialCategory)) {
      _selectedCategory = widget.initialCategory;
    } else {
      _selectedCategory = _categories[0];
    }
  }

  Future<void> _submitComplaint() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    bool success = await ApiService.storeComplaint(
      title: _titleController.text.trim(),
      categoryName: _selectedCategory ?? 'شكاوى تعليمية', 
      description: _descriptionController.text.trim(),
      files: _pickedFiles,
      isAnonymous: _isAnonymous,
    );

    setState(() => _isLoading = false);

    if (success) {
      _showSuccessDialog(context);
    } else {
      _showErrorSnackBar("server_error".tr);
    }
  }

  Future<void> _pickFiles() async {
    if (_pickedFiles.length >= _maxFilesLimit) {
      _showLimitSnackBar();
      return;
    }

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'],
      );

      if (result != null) {
        setState(() {
          if (_pickedFiles.length + result.files.length <= _maxFilesLimit) {
            _pickedFiles.addAll(result.files);
          } else {
            int remainingSlots = _maxFilesLimit - _pickedFiles.length;
            _pickedFiles.addAll(result.files.take(remainingSlots));
            _showLimitSnackBar();
          }
        });
      }
    } catch (e) {
      debugPrint("خطأ في اختيار الملفات: $e");
    }
  }

  void _showLimitSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'max_files_limit_alert'.trArgs(['$_maxFilesLimit']),
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFEA580C),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _removeFile(int index) {
    setState(() {
      _pickedFiles.removeAt(index);
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (!_categories.contains(_selectedCategory)) {
      _selectedCategory = _categories[0];
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 4,
        shadowColor: const Color(0xFF1E40AF).withOpacity(0.15),
        centerTitle: true,
        automaticallyImplyLeading: false, 
        leading: IconButton(
          icon: Icon(
            isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'add_new_complaint'.tr, 
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            fontFamily: 'Cairo',
          ),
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
          child: Stack(
            children: [
              SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDarkMode 
                                ? const Color(0xFF38BDF8).withOpacity(0.1) 
                                : const Color(0xFF1E40AF).withOpacity(0.06),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDarkMode 
                                  ? const Color(0xFF38BDF8).withOpacity(0.2) 
                                  : const Color(0xFF1E40AF).withOpacity(0.12),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF),
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'fill_fields_instruction'.tr, 
                                  style: TextStyle(
                                    color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF),
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        // 1️⃣ عنوان الشكوى
                        _buildSectionTitle('complaint_title_label'.tr, isDarkMode, isRtl), 
                        _buildCardContainer(
                          isDarkMode: isDarkMode,
                          child: TextFormField(
                            controller: _titleController,
                            enabled: !_isLoading,
                            textAlign: isRtl ? TextAlign.right : TextAlign.left,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                              color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: _buildInputDecoration(
                              hintText: 'title_hint'.tr,
                              isDarkMode: isDarkMode,
                            ), 
                            validator: (value) => value == null || value.isEmpty
                                ? 'title_validation'.tr
                                : null,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // 2️⃣ نوع الشكوى
                        _buildSectionTitle('complaint_type_label'.tr, isDarkMode, isRtl), 
                        _buildCardContainer(
                          isDarkMode: isDarkMode,
                          child: DropdownButtonFormField<String>(
                            value: _selectedCategory,
                            dropdownColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                              color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: _buildInputDecoration(
                              hintText: 'choose_category'.tr,
                              isDarkMode: isDarkMode,
                            ), 
                            items: _isLoading
                                ? null
                                : _categories.map((String category) {
                                    return DropdownMenuItem<String>(
                                      value: category, 
                                      child: Align(
                                        alignment: isRtl ? Alignment.centerRight : Alignment.centerLeft,
                                        child: Text(
                                          category.tr,
                                          style: TextStyle(color: isDarkMode ? Colors.white : const Color(0xFF1E293B)),
                                        ),
                                      ), 
                                    );
                                  }).toList(),
                            onChanged: _isLoading
                                ? null
                                : (newValue) {
                                    setState(() {
                                      _selectedCategory = newValue;
                                    });
                                  },
                            validator: (value) => value == null
                                ? 'please_choose_category'.tr
                                : null,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // 3️⃣ الوصف التفصيلي
                        _buildSectionTitle('detailed_description_label'.tr, isDarkMode, isRtl), 
                        _buildCardContainer(
                          isDarkMode: isDarkMode,
                          child: TextFormField(
                            controller: _descriptionController,
                            maxLines: 4,
                            enabled: !_isLoading,
                            textAlign: isRtl ? TextAlign.right : TextAlign.left,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                              color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
                            ),
                            decoration: _buildInputDecoration(
                              hintText: 'description_hint'.tr,
                              isDarkMode: isDarkMode,
                            ), 
                            validator: (value) => value == null || value.isEmpty
                                ? 'description_validation'.tr
                                : null,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // 4️⃣ خصوصية الهوية
                        _buildSectionTitle('identity_privacy_label'.tr, isDarkMode, isRtl), 
                        _buildCardContainer(
                          isDarkMode: isDarkMode,
                          child: SwitchListTile.adaptive(
                            activeColor: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 4,
                            ),
                            title: Text(
                              'anonymous_title'.tr, 
                              textAlign: isRtl ? TextAlign.right : TextAlign.left,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isDarkMode ? Colors.white : const Color(0xFF334155),
                              ),
                            ),
                            subtitle: Text(
                              'anonymous_subtitle'.tr, 
                              textAlign: isRtl ? TextAlign.right : TextAlign.left,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11,
                                color: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                              ),
                            ),
                            value: _isAnonymous,
                            onChanged: _isLoading
                                ? null
                                : (bool value) {
                                    setState(() {
                                      _isAnonymous = value;
                                    });
                                  },
                          ),
                        ),

                        const SizedBox(height: 24),

                        // 🛠️ الإصلاح الجوهري هنا: تغليف Title بـ Expanded داخل ה-Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: _buildSectionTitle('upload_attachments_label'.tr, isDarkMode, isRtl),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Text(
                                '(${_pickedFiles.length}/$_maxFilesLimit)',
                                style: TextStyle(
                                  color: _pickedFiles.length >= _maxFilesLimit
                                      ? Colors.red
                                      : (isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        InkWell(
                          onTap: _isLoading ? null : _pickFiles,
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 28),
                            decoration: BoxDecoration(
                              color: _pickedFiles.isEmpty
                                  ? (isDarkMode ? const Color(0xFF1E293B) : Colors.white)
                                  : (isDarkMode ? const Color(0xFF0EA5E9).withOpacity(0.08) : const Color(0xFF0EA5E9).withOpacity(0.03)),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.04),
                                  blurRadius: 15,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                              border: Border.all(
                                color: _pickedFiles.isEmpty
                                    ? (isDarkMode ? const Color(0xFF475569) : const Color(0xFFCBD5E1))
                                    : const Color(0xFF0EA5E9),
                                width: 1.8,
                              ),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0EA5E9).withOpacity(0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _pickedFiles.isEmpty
                                        ? Icons.cloud_upload_rounded
                                        : Icons.add_moderator_rounded,
                                    color: const Color(0xFF0EA5E9),
                                    size: 36,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'click_to_add_files'.tr, 
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'PNG, JPG, PDF, DOCX',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF94A3B8),
                                    fontFamily: 'Cairo',
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        if (_pickedFiles.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _pickedFiles.length,
                            itemBuilder: (context, index) {
                              final file = _pickedFiles[index];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.02),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: isDarkMode ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        Icons.description_rounded,
                                        color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF),
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            file.name.length > 25
                                                ? '${file.name.substring(0, 22)}...'
                                                : file.name,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Cairo',
                                              color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
                                            ),
                                          ),
                                          Text(
                                            '${(file.size / 1024).toStringAsFixed(1)} KB',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_sweep_rounded,
                                        color: Color(0xFFEF4444),
                                        size: 22,
                                      ),
                                      onPressed: _isLoading
                                          ? null
                                          : () => _removeFile(index),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],

                        const SizedBox(height: 36),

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
                              BoxShadow(
                                color: const Color(0xFF1E40AF).withOpacity(isDarkMode ? 0.1 : 0.3),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submitComplaint,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.send_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _isLoading
                                        ? 'submitting_complaint'.tr
                                        : 'confirm_and_send'.tr,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15, 
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              if (_isLoading)
                Container(
                  color: Colors.black.withOpacity(0.3),
                  child: Center(
                    child: CircularProgressIndicator(color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1D4ED8)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDarkMode, bool isRtl) {
    return Container(
      width: double.infinity,
      alignment: isRtl ? Alignment.centerRight : Alignment.centerLeft,
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0, right: 4.0),
      child: Text(
        title,
        textAlign: isRtl ? TextAlign.right : TextAlign.left,
        style: TextStyle(
          color: isDarkMode ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
          fontSize: 14,
          fontWeight: FontWeight.bold,
          fontFamily: 'Cairo',
        ),
      ),
    );
  }

  Widget _buildCardContainer({required Widget child, required bool isDarkMode}) {
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.15 : 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  InputDecoration _buildInputDecoration({required String hintText, required bool isDarkMode}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        color: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
        fontSize: 13,
        fontFamily: 'Cairo',
        fontWeight: FontWeight.w500,
      ),
      fillColor: Colors.transparent,
      filled: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF), width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
      ),
    );
  }

  void _showSuccessDialog(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: Padding(
            padding: const EdgeInsets.all(28.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF10B981),
                    size: 54,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'success_title'.tr,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
                    fontFamily: 'Cairo',
                  ),
                ), 
                const SizedBox(height: 10),
                Text(
                  'success_subtitle'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    fontFamily: 'Cairo',
                    height: 1.5,
                  ),
                ), 
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDarkMode ? const Color(0xFF2563EB) : const Color(0xFF1E40AF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 2,
                    ),
                    child: Text(
                      'ok'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ), 
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}












// import 'package:complain_management/services/api_service.dart';
// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:get/get.dart';

// class AddComplaintScreen extends StatefulWidget {
//   final String initialCategory;

//   const AddComplaintScreen({super.key, required this.initialCategory});

//   @override
//   State<AddComplaintScreen> createState() => _AddComplaintScreenState();
// }

// class _AddComplaintScreenState extends State<AddComplaintScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _titleController = TextEditingController();
//   final TextEditingController _descriptionController = TextEditingController();
//   String? _selectedCategory;

//   bool _isAnonymous = false;
//   bool _isLoading = false;

//   List<PlatformFile> _pickedFiles = [];
//   final int _maxFilesLimit = 5;

//   final List<String> _categories = [
//     'شكاوى تعليمية',
//     'شكاوى إدارية',
//     'شكاوى لوجيستية',
//   ];

//   @override
//   void initState() {
//     super.initState();

//     if (_categories.contains(widget.initialCategory)) {
//       _selectedCategory = widget.initialCategory;
//     } else {
//       _selectedCategory = _categories[0];
//     }
//   }

//   Future<void> _submitComplaint() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() => _isLoading = true);

//     // 🚀 تم تمرير المتغير _isAnonymous بنجاح إلى سيرفر اللارافيل
//     bool success = await ApiService.storeComplaint(
//       title: _titleController.text.trim(),
//       categoryName: _selectedCategory ?? 'شكاوى تعليمية', 
//       description: _descriptionController.text.trim(),
//       files: _pickedFiles,
//       isAnonymous: _isAnonymous, // 👈 تم الربط هنا
//     );

//     setState(() => _isLoading = false);

//     if (success) {
//       _showSuccessDialog(context);
//     } else {
//       _showErrorSnackBar("server_error".tr);
//     }
//   }

//   Future<void> _pickFiles() async {
//     if (_pickedFiles.length >= _maxFilesLimit) {
//       _showLimitSnackBar();
//       return;
//     }

//     try {
//       FilePickerResult? result = await FilePicker.platform.pickFiles(
//         allowMultiple: true,
//         type: FileType.custom,
//         allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'],
//       );

//       if (result != null) {
//         setState(() {
//           if (_pickedFiles.length + result.files.length <= _maxFilesLimit) {
//             _pickedFiles.addAll(result.files);
//           } else {
//             int remainingSlots = _maxFilesLimit - _pickedFiles.length;
//             _pickedFiles.addAll(result.files.take(remainingSlots));
//             _showLimitSnackBar();
//           }
//         });
//       }
//     } catch (e) {
//       debugPrint("خطأ في اختيار الملفات: $e");
//     }
//   }

//   void _showLimitSnackBar() {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           'max_files_limit_alert'.trArgs(['$_maxFilesLimit']),
//           style: const TextStyle(
//             fontFamily: 'Cairo',
//             fontSize: 13,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         backgroundColor: const Color(0xFFEA580C),
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       ),
//     );
//   }

//   void _showErrorSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           message,
//           style: const TextStyle(
//             fontFamily: 'Cairo',
//             fontSize: 13,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         backgroundColor: Colors.red.shade700,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       ),
//     );
//   }

//   void _removeFile(int index) {
//     setState(() {
//       _pickedFiles.removeAt(index);
//     });
//   }

//   @override
//   void dispose() {
//     _titleController.dispose();
//     _descriptionController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final bool isRtl = Directionality.of(context) == TextDirection.rtl;
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;

//     if (!_categories.contains(_selectedCategory)) {
//       _selectedCategory = _categories[0];
//     }

//     return Scaffold(
//       backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//       appBar: AppBar(
//         elevation: 4,
//         shadowColor: const Color(0xFF1E40AF).withOpacity(0.15),
//         centerTitle: true,
//         automaticallyImplyLeading: false, 
        
//         // ⬅️ إصلاح اتجاه سهم الرجوع الديناميكي ليدعم العربية والإنجليزية بذكاء
//         leading: IconButton(
//           icon: Icon(
//             isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded,
//             color: Colors.white,
//             size: 18,
//           ),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Text(
//           'add_new_complaint'.tr, 
//           style: const TextStyle(
//             color: Colors.white,
//             fontWeight: FontWeight.bold,
//             fontSize: 18,
//             fontFamily: 'Cairo',
//           ),
//         ),
//         flexibleSpace: Container(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: isDarkMode 
//                   ? [const Color(0xFF1E3A8A), const Color(0xFF0F172A)] 
//                   : [const Color(0xFF1D4ED8), const Color(0xFF0284C7)],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//       ),
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: isDarkMode
//                 ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
//                 : [const Color(0xFFF8FAFC), const Color(0xFFFFFFFF)],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         child: SafeArea(
//           child: Stack(
//             children: [
//               SingleChildScrollView(
//                 child: Padding(
//                   padding: const EdgeInsets.all(24.0),
//                   child: Form(
//                     key: _formKey,
//                     child: Column(
//                       crossAxisAlignment: isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//                       children: [
//                         Container(
//                           width: double.infinity,
//                           padding: const EdgeInsets.all(16),
//                           decoration: BoxDecoration(
//                             color: isDarkMode 
//                                 ? const Color(0xFF38BDF8).withOpacity(0.1) 
//                                 : const Color(0xFF1E40AF).withOpacity(0.06),
//                             borderRadius: BorderRadius.circular(20),
//                             border: Border.all(
//                               color: isDarkMode 
//                                   ? const Color(0xFF38BDF8).withOpacity(0.2) 
//                                   : const Color(0xFF1E40AF).withOpacity(0.12),
//                             ),
//                           ),
//                           child: Row(
//                             children: [
//                               Icon(
//                                 Icons.info_outline_rounded,
//                                 color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF),
//                                 size: 22,
//                               ),
//                               const SizedBox(width: 10),
//                               Expanded(
//                                 child: Text(
//                                   'fill_fields_instruction'.tr, 
//                                   style: TextStyle(
//                                     color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF),
//                                     fontSize: 13,
//                                     fontWeight: FontWeight.bold,
//                                     fontFamily: 'Cairo',
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),

//                         const SizedBox(height: 28),

//                         _buildSectionTitle('complaint_title_label'.tr, isDarkMode), 
//                         _buildCardContainer(
//                           isDarkMode: isDarkMode,
//                           child: TextFormField(
//                             controller: _titleController,
//                             enabled: !_isLoading,
//                             textAlign: isRtl ? TextAlign.right : TextAlign.left,
//                             style: TextStyle(
//                               fontFamily: 'Cairo',
//                               fontSize: 14,
//                               color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
//                               fontWeight: FontWeight.w600,
//                             ),
//                             decoration: _buildInputDecoration(
//                               hintText: 'title_hint'.tr,
//                               isDarkMode: isDarkMode,
//                             ), 
//                             validator: (value) => value == null || value.isEmpty
//                                 ? 'title_validation'.tr
//                                 : null,
//                           ),
//                         ),

//                         const SizedBox(height: 24),

//                         _buildSectionTitle('complaint_type_label'.tr, isDarkMode), 
//                         _buildCardContainer(
//                           isDarkMode: isDarkMode,
//                           child: DropdownButtonFormField<String>(
//                             value: _selectedCategory,
//                             dropdownColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
//                             style: TextStyle(
//                               fontFamily: 'Cairo',
//                               fontSize: 14,
//                               color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
//                               fontWeight: FontWeight.w600,
//                             ),
//                             decoration: _buildInputDecoration(
//                               hintText: 'choose_category'.tr,
//                               isDarkMode: isDarkMode,
//                             ), 
//                             items: _isLoading
//                                 ? null
//                                 : _categories.map((String category) {
//                                     return DropdownMenuItem<String>(
//                                       value: category, 
//                                       child: Align(
//                                         alignment: isRtl ? Alignment.centerRight : Alignment.centerLeft,
//                                         child: Text(
//                                           category.tr,
//                                           style: TextStyle(color: isDarkMode ? Colors.white : const Color(0xFF1E293B)),
//                                         ),
//                                       ), 
//                                     );
//                                   }).toList(),
//                             onChanged: _isLoading
//                                 ? null
//                                 : (newValue) {
//                                     setState(() {
//                                       _selectedCategory = newValue;
//                                     });
//                                   },
//                             validator: (value) => value == null
//                                 ? 'please_choose_category'.tr
//                                 : null,
//                           ),
//                         ),

//                         const SizedBox(height: 24),

//                         _buildSectionTitle('detailed_description_label'.tr, isDarkMode), 
//                         _buildCardContainer(
//                           isDarkMode: isDarkMode,
//                           child: TextFormField(
//                             controller: _descriptionController,
//                             maxLines: 4,
//                             enabled: !_isLoading,
//                             textAlign: isRtl ? TextAlign.right : TextAlign.left,
//                             style: TextStyle(
//                               fontFamily: 'Cairo',
//                               fontSize: 14,
//                               color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
//                             ),
//                             decoration: _buildInputDecoration(
//                               hintText: 'description_hint'.tr,
//                               isDarkMode: isDarkMode,
//                             ), 
//                             validator: (value) => value == null || value.isEmpty
//                                 ? 'description_validation'.tr
//                                 : null,
//                           ),
//                         ),

//                         const SizedBox(height: 24),

//                         _buildSectionTitle('identity_privacy_label'.tr, isDarkMode), 
//                         _buildCardContainer(
//                           isDarkMode: isDarkMode,
//                           child: SwitchListTile.adaptive(
//                             activeColor: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF),
//                             contentPadding: const EdgeInsets.symmetric(
//                               horizontal: 20,
//                               vertical: 4,
//                             ),
//                             title: Text(
//                               'anonymous_title'.tr, 
//                               style: TextStyle(
//                                 fontFamily: 'Cairo',
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.bold,
//                                 color: isDarkMode ? Colors.white : const Color(0xFF334155),
//                               ),
//                             ),
//                             subtitle: Text(
//                               'anonymous_subtitle'.tr, 
//                               style: TextStyle(
//                                 fontFamily: 'Cairo',
//                                 fontSize: 11,
//                                 color: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
//                               ),
//                             ),
//                             value: _isAnonymous,
//                             onChanged: _isLoading
//                                 ? null
//                                 : (bool value) {
//                                     setState(() {
//                                       _isAnonymous = value;
//                                     });
//                                   },
//                           ),
//                         ),

//                         const SizedBox(height: 24),

//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             _buildSectionTitle('upload_attachments_label'.tr, isDarkMode), 
//                             Text(
//                               '(${_pickedFiles.length}/$_maxFilesLimit)',
//                               style: TextStyle(
//                                 color: _pickedFiles.length >= _maxFilesLimit
//                                     ? Colors.red
//                                     : (isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
//                                 fontSize: 12,
//                                 fontWeight: FontWeight.bold,
//                                 fontFamily: 'Cairo',
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 10),

//                         InkWell(
//                           onTap: _isLoading ? null : _pickFiles,
//                           borderRadius: BorderRadius.circular(24),
//                           child: Container(
//                             width: double.infinity,
//                             padding: const EdgeInsets.symmetric(vertical: 28),
//                             decoration: BoxDecoration(
//                               color: _pickedFiles.isEmpty
//                                   ? (isDarkMode ? const Color(0xFF1E293B) : Colors.white)
//                                   : (isDarkMode ? const Color(0xFF0EA5E9).withOpacity(0.08) : const Color(0xFF0EA5E9).withOpacity(0.03)),
//                               borderRadius: BorderRadius.circular(24),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.04),
//                                   blurRadius: 15,
//                                   offset: const Offset(0, 8),
//                                 ),
//                               ],
//                               border: Border.all(
//                                 color: _pickedFiles.isEmpty
//                                     ? (isDarkMode ? const Color(0xFF475569) : const Color(0xFFCBD5E1))
//                                     : const Color(0xFF0EA5E9),
//                                 width: 1.8,
//                               ),
//                             ),
//                             child: Column(
//                               children: [
//                                 Container(
//                                   padding: const EdgeInsets.all(14),
//                                   decoration: BoxDecoration(
//                                     color: const Color(0xFF0EA5E9).withOpacity(0.12),
//                                     shape: BoxShape.circle,
//                                   ),
//                                   child: Icon(
//                                     _pickedFiles.isEmpty
//                                         ? Icons.cloud_upload_rounded
//                                         : Icons.add_moderator_rounded,
//                                     color: const Color(0xFF0EA5E9),
//                                     size: 36,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 12),
//                                 Text(
//                                   'click_to_add_files'.tr, 
//                                   style: TextStyle(
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.bold,
//                                     color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
//                                     fontFamily: 'Cairo',
//                                   ),
//                                 ),
//                                 const SizedBox(height: 4),
//                                 const Text(
//                                   'PNG, JPG, PDF, DOCX',
//                                   style: TextStyle(
//                                     fontSize: 11,
//                                     color: Color(0xFF94A3B8),
//                                     fontFamily: 'Cairo',
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),

//                         if (_pickedFiles.isNotEmpty) ...[
//                           const SizedBox(height: 16),
//                           ListView.builder(
//                             shrinkWrap: true,
//                             physics: const NeverScrollableScrollPhysics(),
//                             itemCount: _pickedFiles.length,
//                             itemBuilder: (context, index) {
//                               final file = _pickedFiles[index];
//                               return Container(
//                                 margin: const EdgeInsets.only(bottom: 10),
//                                 padding: const EdgeInsets.all(12),
//                                 decoration: BoxDecoration(
//                                   color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
//                                   borderRadius: BorderRadius.circular(16),
//                                   border: Border.all(
//                                     color: isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
//                                   ),
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: Colors.black.withOpacity(0.02),
//                                       blurRadius: 6,
//                                       offset: const Offset(0, 3),
//                                     ),
//                                   ],
//                                 ),
//                                 child: Row(
//                                   children: [
//                                     Container(
//                                       padding: const EdgeInsets.all(8),
//                                       decoration: BoxDecoration(
//                                         color: isDarkMode ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
//                                         borderRadius: BorderRadius.circular(12),
//                                       ),
//                                       child: Icon(
//                                         Icons.description_rounded,
//                                         color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF),
//                                         size: 24,
//                                       ),
//                                     ),
//                                     const SizedBox(width: 14),
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             file.name.length > 25
//                                                 ? '${file.name.substring(0, 22)}...'
//                                                 : file.name,
//                                             style: TextStyle(
//                                               fontSize: 13,
//                                               fontWeight: FontWeight.bold,
//                                               fontFamily: 'Cairo',
//                                               color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
//                                             ),
//                                           ),
//                                           Text(
//                                             '${(file.size / 1024).toStringAsFixed(1)} KB',
//                                             style: TextStyle(
//                                               fontSize: 11,
//                                               color: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
//                                               fontWeight: FontWeight.w500,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                     IconButton(
//                                       icon: const Icon(
//                                         Icons.delete_sweep_rounded,
//                                         color: Color(0xFFEF4444),
//                                         size: 22,
//                                       ),
//                                       onPressed: _isLoading
//                                           ? null
//                                           : () => _removeFile(index),
//                                     ),
//                                   ],
//                                 ),
//                               );
//                             },
//                           ),
//                         ],

//                         const SizedBox(height: 36),

//                         Container(
//                           width: double.infinity,
//                           height: 58,
//                           decoration: BoxDecoration(
//                             gradient: LinearGradient(
//                               colors: isDarkMode 
//                                   ? [const Color(0xFF2563EB), const Color(0xFF0284C7)]
//                                   : [const Color(0xFF1D4ED8), const Color(0xFF0284C7)],
//                               begin: Alignment.topLeft,
//                               end: Alignment.bottomRight,
//                             ),
//                             borderRadius: BorderRadius.circular(20),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: const Color(0xFF1E40AF).withOpacity(isDarkMode ? 0.1 : 0.3),
//                                 blurRadius: 16,
//                                 offset: const Offset(0, 8),
//                               ),
//                             ],
//                           ),
//                           child: ElevatedButton(
//                             onPressed: _isLoading ? null : _submitComplaint,
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.transparent,
//                               shadowColor: Colors.transparent,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                             ),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 const Icon(
//                                   Icons.send_rounded,
//                                   color: Colors.white,
//                                   size: 20,
//                                 ),
//                                 const SizedBox(width: 10),
//                                 Expanded(
//                                   child: Text(
//                                     _isLoading
//                                         ? 'submitting_complaint'.tr
//                                         : 'confirm_and_send'.tr,
//                                     textAlign: TextAlign.center,
//                                     style: const TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 15, 
//                                       fontWeight: FontWeight.bold,
//                                       fontFamily: 'Cairo',
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),

//               if (_isLoading)
//                 Container(
//                   color: Colors.black.withOpacity(0.3),
//                   child: Center(
//                     child: CircularProgressIndicator(color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1D4ED8)),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSectionTitle(String title, bool isDarkMode) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8.0, left: 4.0, right: 4.0),
//       child: Text(
//         title,
//         style: TextStyle(
//           color: isDarkMode ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
//           fontSize: 14,
//           fontWeight: FontWeight.bold,
//           fontFamily: 'Cairo',
//         ),
//       ),
//     );
//   }

//   Widget _buildCardContainer({required Widget child, required bool isDarkMode}) {
//     return Container(
//       decoration: BoxDecoration(
//         color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(isDarkMode ? 0.15 : 0.04),
//             blurRadius: 16,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       child: child,
//     );
//   }

//   InputDecoration _buildInputDecoration({required String hintText, required bool isDarkMode}) {
//     return InputDecoration(
//       hintText: hintText,
//       hintStyle: TextStyle(
//         color: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
//         fontSize: 13,
//         fontFamily: 'Cairo',
//         fontWeight: FontWeight.w500,
//       ),
//       fillColor: Colors.transparent,
//       filled: true,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(18),
//         borderSide: BorderSide.none,
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(18),
//         borderSide: BorderSide.none,
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(18),
//         borderSide: BorderSide(color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF), width: 1.8),
//       ),
//       errorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(18),
//         borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
//       ),
//       focusedErrorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(18),
//         borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
//       ),
//     );
//   }

//   void _showSuccessDialog(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return Dialog(
//           backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(28),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(28.0),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF10B981).withOpacity(0.15),
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(
//                     Icons.check_circle_rounded,
//                     color: Color(0xFF10B981),
//                     size: 54,
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 Text(
//                   'success_title'.tr,
//                   style: TextStyle(
//                     fontSize: 19,
//                     fontWeight: FontWeight.bold,
//                     color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
//                     fontFamily: 'Cairo',
//                   ),
//                 ), 
//                 const SizedBox(height: 10),
//                 Text(
//                   'success_subtitle'.tr,
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontSize: 13,
//                     color: isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
//                     fontFamily: 'Cairo',
//                     height: 1.5,
//                   ),
//                 ), 
//                 const SizedBox(height: 28),
//                 SizedBox(
//                   width: double.infinity,
//                   height: 50,
//                   child: ElevatedButton(
//                     onPressed: () {
//                       Navigator.pop(context);
//                       Navigator.pop(context);
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: isDarkMode ? const Color(0xFF2563EB) : const Color(0xFF1E40AF),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(14),
//                       ),
//                       elevation: 2,
//                     ),
//                     child: Text(
//                       'ok'.tr,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontFamily: 'Cairo',
//                         fontWeight: FontWeight.bold,
//                         fontSize: 15,
//                       ),
//                     ), 
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }


// import 'package:complain_management/services/api_service.dart';
// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:get/get.dart';

// class AddComplaintScreen extends StatefulWidget {
//   final String initialCategory;

//   const AddComplaintScreen({super.key, required this.initialCategory});

//   @override
//   State<AddComplaintScreen> createState() => _AddComplaintScreenState();
// }

// class _AddComplaintScreenState extends State<AddComplaintScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _titleController = TextEditingController();
//   final TextEditingController _descriptionController = TextEditingController();
//   String? _selectedCategory;

//   bool _isAnonymous = false;
//   bool _isLoading = false;

//   List<PlatformFile> _pickedFiles = [];
//   final int _maxFilesLimit = 5;

//   final List<String> _categories = [
//     'شكاوى تعليمية',
//     'شكاوى إدارية',
//     'شكاوى لوجيستية',
//   ];

//   @override
//   void initState() {
//     super.initState();

//     if (_categories.contains(widget.initialCategory)) {
//       _selectedCategory = widget.initialCategory;
//     } else {
//       _selectedCategory = _categories[0];
//     }
//   }

//   Future<void> _submitComplaint() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() => _isLoading = true);

//     bool success = await ApiService.storeComplaint(
//       title: _titleController.text.trim(),
//       categoryName: _selectedCategory ?? 'شكاوى تعليمية', 
//       description: _descriptionController.text.trim(),
//       files: _pickedFiles,
//       isAnonymous: _isAnonymous,
//     );

//     setState(() => _isLoading = false);

//     if (success) {
//       _showSuccessDialog(context);
//     } else {
//       _showErrorSnackBar("server_error".tr);
//     }
//   }

//   Future<void> _pickFiles() async {
//     if (_pickedFiles.length >= _maxFilesLimit) {
//       _showLimitSnackBar();
//       return;
//     }

//     try {
//       FilePickerResult? result = await FilePicker.platform.pickFiles(
//         allowMultiple: true,
//         type: FileType.custom,
//         allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'],
//       );

//       if (result != null) {
//         setState(() {
//           if (_pickedFiles.length + result.files.length <= _maxFilesLimit) {
//             _pickedFiles.addAll(result.files);
//           } else {
//             int remainingSlots = _maxFilesLimit - _pickedFiles.length;
//             _pickedFiles.addAll(result.files.take(remainingSlots));
//             _showLimitSnackBar();
//           }
//         });
//       }
//     } catch (e) {
//       debugPrint("خطأ في اختيار الملفات: $e");
//     }
//   }

//   void _showLimitSnackBar() {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           'max_files_limit_alert'.trArgs(['$_maxFilesLimit']),
//           style: const TextStyle(
//             fontFamily: 'Cairo',
//             fontSize: 13,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         backgroundColor: const Color(0xFFEA580C),
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       ),
//     );
//   }

//   void _showErrorSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           message,
//           style: const TextStyle(
//             fontFamily: 'Cairo',
//             fontSize: 13,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         backgroundColor: Colors.red.shade700,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       ),
//     );
//   }

//   void _removeFile(int index) {
//     setState(() {
//       _pickedFiles.removeAt(index);
//     });
//   }

//   @override
//   void dispose() {
//     _titleController.dispose();
//     _descriptionController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final bool isRtl = Directionality.of(context) == TextDirection.rtl;
//     // 🎭 كشف حالة الثيم الحالي
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;

//     if (!_categories.contains(_selectedCategory)) {
//       _selectedCategory = _categories[0];
//     }

//     return Scaffold(
//       backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//       appBar: AppBar(
//         elevation: 4,
//         shadowColor: const Color(0xFF1E40AF).withOpacity(0.15),
//         centerTitle: true,
//         automaticallyImplyLeading: true,
//         leading: IconButton(
//           icon: Icon(
//             isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded,
//             color: Colors.white,
//             size: 18,
//           ),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Text(
//           'add_new_complaint'.tr, 
//           style: const TextStyle(
//             color: Colors.white,
//             fontWeight: FontWeight.bold,
//             fontSize: 18,
//             fontFamily: 'Cairo',
//           ),
//         ),
//         flexibleSpace: Container(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: isDarkMode 
//                   ? [const Color(0xFF1E3A8A), const Color(0xFF0F172A)] 
//                   : [const Color(0xFF1D4ED8), const Color(0xFF0284C7)],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//       ),
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: isDarkMode
//                 ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
//                 : [const Color(0xFFF8FAFC), const Color(0xFFFFFFFF)],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         child: SafeArea(
//           child: Stack(
//             children: [
//               SingleChildScrollView(
//                 child: Padding(
//                   padding: const EdgeInsets.all(24.0),
//                   child: Form(
//                     key: _formKey,
//                     child: Column(
//                       crossAxisAlignment: isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//                       children: [
//                         // صندوق الإرشادات المتجاوب
//                         Container(
//                           width: double.infinity,
//                           padding: const EdgeInsets.all(16),
//                           decoration: BoxDecoration(
//                             color: isDarkMode 
//                                 ? const Color(0xFF38BDF8).withOpacity(0.1) 
//                                 : const Color(0xFF1E40AF).withOpacity(0.06),
//                             borderRadius: BorderRadius.circular(20),
//                             border: Border.all(
//                               color: isDarkMode 
//                                   ? const Color(0xFF38BDF8).withOpacity(0.2) 
//                                   : const Color(0xFF1E40AF).withOpacity(0.12),
//                             ),
//                           ),
//                           child: Row(
//                             children: [
//                               Icon(
//                                 Icons.info_outline_rounded,
//                                 color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF),
//                                 size: 22,
//                               ),
//                               const SizedBox(width: 10),
//                               Expanded(
//                                 child: Text(
//                                   'fill_fields_instruction'.tr, 
//                                   style: TextStyle(
//                                     color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF),
//                                     fontSize: 13,
//                                     fontWeight: FontWeight.bold,
//                                     fontFamily: 'Cairo',
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),

//                         const SizedBox(height: 28),

//                         _buildSectionTitle('complaint_title_label'.tr, isDarkMode), 
//                         _buildCardContainer(
//                           isDarkMode: isDarkMode,
//                           child: TextFormField(
//                             controller: _titleController,
//                             enabled: !_isLoading,
//                             style: TextStyle(
//                               fontFamily: 'Cairo',
//                               fontSize: 14,
//                               color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
//                               fontWeight: FontWeight.w600,
//                             ),
//                             decoration: _buildInputDecoration(
//                               hintText: 'title_hint'.tr,
//                               isDarkMode: isDarkMode,
//                             ), 
//                             validator: (value) => value == null || value.isEmpty
//                                 ? 'title_validation'.tr
//                                 : null,
//                           ),
//                         ),

//                         const SizedBox(height: 24),

//                         _buildSectionTitle('complaint_type_label'.tr, isDarkMode), 
//                         _buildCardContainer(
//                           isDarkMode: isDarkMode,
//                           child: DropdownButtonFormField<String>(
//                             value: _selectedCategory,
//                             dropdownColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
//                             style: TextStyle(
//                               fontFamily: 'Cairo',
//                               fontSize: 14,
//                               color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
//                               fontWeight: FontWeight.w600,
//                             ),
//                             decoration: _buildInputDecoration(
//                               hintText: 'choose_category'.tr,
//                               isDarkMode: isDarkMode,
//                             ), 
//                             items: _isLoading
//                                 ? null
//                                 : _categories.map((String category) {
//                                     return DropdownMenuItem<String>(
//                                       value: category, 
//                                       child: Text(
//                                         category.tr,
//                                         style: TextStyle(color: isDarkMode ? Colors.white : const Color(0xFF1E293B)),
//                                       ), 
//                                     );
//                                   }).toList(),
//                             onChanged: _isLoading
//                                 ? null
//                                 : (newValue) {
//                                     setState(() {
//                                       _selectedCategory = newValue;
//                                     });
//                                   },
//                             validator: (value) => value == null
//                                 ? 'please_choose_category'.tr
//                                 : null,
//                           ),
//                         ),

//                         const SizedBox(height: 24),

//                         _buildSectionTitle('detailed_description_label'.tr, isDarkMode), 
//                         _buildCardContainer(
//                           isDarkMode: isDarkMode,
//                           child: TextFormField(
//                             controller: _descriptionController,
//                             maxLines: 4,
//                             enabled: !_isLoading,
//                             style: TextStyle(
//                               fontFamily: 'Cairo',
//                               fontSize: 14,
//                               color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
//                             ),
//                             decoration: _buildInputDecoration(
//                               hintText: 'description_hint'.tr,
//                               isDarkMode: isDarkMode,
//                             ), 
//                             validator: (value) => value == null || value.isEmpty
//                                 ? 'description_validation'.tr
//                                 : null,
//                           ),
//                         ),

//                         const SizedBox(height: 24),

//                         _buildSectionTitle('identity_privacy_label'.tr, isDarkMode), 
//                         _buildCardContainer(
//                           isDarkMode: isDarkMode,
//                           child: SwitchListTile.adaptive(
//                             activeColor: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF),
//                             contentPadding: const EdgeInsets.symmetric(
//                               horizontal: 20,
//                               vertical: 4,
//                             ),
//                             title: Text(
//                               'anonymous_title'.tr, 
//                               style: TextStyle(
//                                 fontFamily: 'Cairo',
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.bold,
//                                 color: isDarkMode ? Colors.white : const Color(0xFF334155),
//                               ),
//                             ),
//                             subtitle: Text(
//                               'anonymous_subtitle'.tr, 
//                               style: TextStyle(
//                                 fontFamily: 'Cairo',
//                                 fontSize: 11,
//                                 color: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
//                               ),
//                             ),
//                             value: _isAnonymous,
//                             onChanged: _isLoading
//                                 ? null
//                                 : (bool value) {
//                                     setState(() {
//                                       _isAnonymous = value;
//                                     });
//                                   },
//                           ),
//                         ),

//                         const SizedBox(height: 24),

//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             _buildSectionTitle('upload_attachments_label'.tr, isDarkMode), 
//                             Text(
//                               '(${_pickedFiles.length}/$_maxFilesLimit)',
//                               style: TextStyle(
//                                 color: _pickedFiles.length >= _maxFilesLimit
//                                     ? Colors.red
//                                     : (isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
//                                 fontSize: 12,
//                                 fontWeight: FontWeight.bold,
//                                 fontFamily: 'Cairo',
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 10),

//                         InkWell(
//                           onTap: _isLoading ? null : _pickFiles,
//                           borderRadius: BorderRadius.circular(24),
//                           child: Container(
//                             width: double.infinity,
//                             padding: const EdgeInsets.symmetric(vertical: 28),
//                             decoration: BoxDecoration(
//                               color: _pickedFiles.isEmpty
//                                   ? (isDarkMode ? const Color(0xFF1E293B) : Colors.white)
//                                   : (isDarkMode ? const Color(0xFF0EA5E9).withOpacity(0.08) : const Color(0xFF0EA5E9).withOpacity(0.03)),
//                               borderRadius: BorderRadius.circular(24),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.04),
//                                   blurRadius: 15,
//                                   offset: const Offset(0, 8),
//                                 ),
//                               ],
//                               border: Border.all(
//                                 color: _pickedFiles.isEmpty
//                                     ? (isDarkMode ? const Color(0xFF475569) : const Color(0xFFCBD5E1))
//                                     : const Color(0xFF0EA5E9),
//                                 width: 1.8,
//                               ),
//                             ),
//                             child: Column(
//                               children: [
//                                 Container(
//                                   padding: const EdgeInsets.all(14),
//                                   decoration: BoxDecoration(
//                                     color: const Color(0xFF0EA5E9).withOpacity(0.12),
//                                     shape: BoxShape.circle,
//                                   ),
//                                   child: Icon(
//                                     _pickedFiles.isEmpty
//                                         ? Icons.cloud_upload_rounded
//                                         : Icons.add_moderator_rounded,
//                                     color: const Color(0xFF0EA5E9),
//                                     size: 36,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 12),
//                                 Text(
//                                   'click_to_add_files'.tr, 
//                                   style: TextStyle(
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.bold,
//                                     color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
//                                     fontFamily: 'Cairo',
//                                   ),
//                                 ),
//                                 const SizedBox(height: 4),
//                                 TextStyle(
//                                   fontSize: 11,
//                                   color: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
//                                   fontFamily: 'Cairo',
//                                   fontWeight: FontWeight.w500,
//                                 ).runtimeType == TextStyle ? const Text(
//                                   'PNG, JPG, PDF, DOCX',
//                                   style: TextStyle(
//                                     fontSize: 11,
//                                     color: Color(0xFF94A3B8),
//                                     fontFamily: 'Cairo',
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ) : const SizedBox(),
//                               ],
//                             ),
//                           ),
//                         ),

//                         if (_pickedFiles.isNotEmpty) ...[
//                           const SizedBox(height: 16),
//                           ListView.builder(
//                             shrinkWrap: true,
//                             physics: const NeverScrollableScrollPhysics(),
//                             itemCount: _pickedFiles.length,
//                             itemBuilder: (context, index) {
//                               final file = _pickedFiles[index];
//                               return Container(
//                                 margin: const EdgeInsets.only(bottom: 10),
//                                 padding: const EdgeInsets.all(12),
//                                 decoration: BoxDecoration(
//                                   color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
//                                   borderRadius: BorderRadius.circular(16),
//                                   border: Border.all(
//                                     color: isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
//                                   ),
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: Colors.black.withOpacity(0.02),
//                                       blurRadius: 6,
//                                       offset: const Offset(0, 3),
//                                     ),
//                                   ],
//                                 ),
//                                 child: Row(
//                                   children: [
//                                     Container(
//                                       padding: const EdgeInsets.all(8),
//                                       decoration: BoxDecoration(
//                                         color: isDarkMode ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
//                                         borderRadius: BorderRadius.circular(12),
//                                       ),
//                                       child: Icon(
//                                         Icons.description_rounded,
//                                         color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF),
//                                         size: 24,
//                                       ),
//                                     ),
//                                     const SizedBox(width: 14),
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             file.name.length > 25
//                                                 ? '${file.name.substring(0, 22)}...'
//                                                 : file.name,
//                                             style: TextStyle(
//                                               fontSize: 13,
//                                               fontWeight: FontWeight.bold,
//                                               fontFamily: 'Cairo',
//                                               color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
//                                             ),
//                                           ),
//                                           Text(
//                                             '${(file.size / 1024).toStringAsFixed(1)} KB',
//                                             style: TextStyle(
//                                               fontSize: 11,
//                                               color: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
//                                               fontWeight: FontWeight.w500,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                     IconButton(
//                                       icon: const Icon(
//                                         Icons.delete_sweep_rounded,
//                                         color: Color(0xFFEF4444),
//                                         size: 22,
//                                       ),
//                                       onPressed: _isLoading
//                                           ? null
//                                           : () => _removeFile(index),
//                                     ),
//                                   ],
//                                 ),
//                               );
//                             },
//                           ),
//                         ],

//                         const SizedBox(height: 36),

//                         // زر الإرسال المتجاوب التدرج
//                         Container(
//                           width: double.infinity,
//                           height: 58,
//                           decoration: BoxDecoration(
//                             gradient: LinearGradient(
//                               colors: isDarkMode 
//                                   ? [const Color(0xFF2563EB), const Color(0xFF0284C7)]
//                                   : [const Color(0xFF1D4ED8), const Color(0xFF0284C7)],
//                               begin: Alignment.topLeft,
//                               end: Alignment.bottomRight,
//                             ),
//                             borderRadius: BorderRadius.circular(20),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: const Color(0xFF1E40AF).withOpacity(isDarkMode ? 0.1 : 0.3),
//                                 blurRadius: 16,
//                                 offset: const Offset(0, 8),
//                               ),
//                             ],
//                           ),
//                           child: ElevatedButton(
//                             onPressed: _isLoading ? null : _submitComplaint,
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.transparent,
//                               shadowColor: Colors.transparent,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                             ),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 const Icon(
//                                   Icons.send_rounded,
//                                   color: Colors.white,
//                                   size: 20,
//                                 ),
//                                 const SizedBox(width: 10),
//                                 Expanded(
//                                   child: Text(
//                                     _isLoading
//                                         ? 'submitting_complaint'.tr
//                                         : 'confirm_and_send'.tr,
//                                     textAlign: TextAlign.center,
//                                     style: const TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 15, 
//                                       fontWeight: FontWeight.bold,
//                                       fontFamily: 'Cairo',
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),

//               if (_isLoading)
//                 Container(
//                   color: Colors.black.withOpacity(0.3),
//                   child: Center(
//                     child: CircularProgressIndicator(color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1D4ED8)),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSectionTitle(String title, bool isDarkMode) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8.0, left: 4.0, right: 4.0),
//       child: Text(
//         title,
//         style: TextStyle(
//           color: isDarkMode ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
//           fontSize: 14,
//           fontWeight: FontWeight.bold,
//           fontFamily: 'Cairo',
//         ),
//       ),
//     );
//   }

//   Widget _buildCardContainer({required Widget child, required bool isDarkMode}) {
//     return Container(
//       decoration: BoxDecoration(
//         color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(isDarkMode ? 0.15 : 0.04),
//             blurRadius: 16,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       child: child,
//     );
//   }

//   InputDecoration _buildInputDecoration({required String hintText, required bool isDarkMode}) {
//     return InputDecoration(
//       hintText: hintText,
//       hintStyle: TextStyle(
//         color: isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
//         fontSize: 13,
//         fontFamily: 'Cairo',
//         fontWeight: FontWeight.w500,
//       ),
//       fillColor: Colors.transparent,
//       filled: true,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(18),
//         borderSide: BorderSide.none,
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(18),
//         borderSide: BorderSide.none,
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(18),
//         borderSide: BorderSide(color: isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E40AF), width: 1.8),
//       ),
//       errorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(18),
//         borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
//       ),
//       focusedErrorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(18),
//         borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
//       ),
//     );
//   }

//   void _showSuccessDialog(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return Dialog(
//           backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(28),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(28.0),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF10B981).withOpacity(0.15),
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(
//                     Icons.check_circle_rounded,
//                     color: Color(0xFF10B981),
//                     size: 54,
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 Text(
//                   'success_title'.tr,
//                   style: TextStyle(
//                     fontSize: 19,
//                     fontWeight: FontWeight.bold,
//                     color: isDarkMode ? Colors.white : const Color(0xFF1E293B),
//                     fontFamily: 'Cairo',
//                   ),
//                 ), 
//                 const SizedBox(height: 10),
//                 Text(
//                   'success_subtitle'.tr,
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontSize: 13,
//                     color: isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
//                     fontFamily: 'Cairo',
//                     height: 1.5,
//                   ),
//                 ), 
//                 const SizedBox(height: 28),
//                 SizedBox(
//                   width: double.infinity,
//                   height: 50,
//                   child: ElevatedButton(
//                     onPressed: () {
//                       Navigator.pop(context);
//                       Navigator.pop(context);
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: isDarkMode ? const Color(0xFF2563EB) : const Color(0xFF1E40AF),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(14),
//                       ),
//                       elevation: 2,
//                     ),
//                     child: Text(
//                       'ok'.tr,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontFamily: 'Cairo',
//                         fontWeight: FontWeight.bold,
//                         fontSize: 15,
//                       ),
//                     ), 
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }



// import 'package:complain_management/services/api_service.dart';
// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:get/get.dart';

// class AddComplaintScreen extends StatefulWidget {
//   final String initialCategory;

//   const AddComplaintScreen({super.key, required this.initialCategory});

//   @override
//   State<AddComplaintScreen> createState() => _AddComplaintScreenState();
// }

// class _AddComplaintScreenState extends State<AddComplaintScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _titleController = TextEditingController();
//   final TextEditingController _descriptionController = TextEditingController();
//   String? _selectedCategory;

//   bool _isAnonymous = false;
//   bool _isLoading = false;

//   List<PlatformFile> _pickedFiles = [];
//   final int _maxFilesLimit = 5;

//   // الاحتفاظ بالكلمات العربية داخل الكود كما هي تماماً دون أي تغيير
//   final List<String> _categories = [
//     'شكاوى تعليمية',
//     'شكاوى إدارية',
//     'شكاوى لوجيستية',
//   ];

//   @override
//   void initState() {
//     super.initState();

//     // فحص أمان للقيمة الابتدائية القادمة للشاشة
//     if (_categories.contains(widget.initialCategory)) {
//       _selectedCategory = widget.initialCategory;
//     } else {
//       _selectedCategory = _categories[0];
//     }
//   }

//   Future<void> _submitComplaint() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() => _isLoading = true);

//     bool success = await ApiService.storeComplaint(
//       title: _titleController.text.trim(),
//       categoryName:
//           _selectedCategory ??
//           'شكاوى تعليمية', // ترسل القيمة العربية الثابتة للسيرفر
//       description: _descriptionController.text.trim(),
//       files: _pickedFiles,
//       isAnonymous: _isAnonymous,
//     );

//     setState(() => _isLoading = false);

//     if (success) {
//       _showSuccessDialog(context);
//     } else {
//       _showErrorSnackBar("server_error".tr);
//     }
//   }

//   Future<void> _pickFiles() async {
//     if (_pickedFiles.length >= _maxFilesLimit) {
//       _showLimitSnackBar();
//       return;
//     }

//     try {
//       FilePickerResult? result = await FilePicker.platform.pickFiles(
//         allowMultiple: true,
//         type: FileType.custom,
//         allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'],
//       );

//       if (result != null) {
//         setState(() {
//           if (_pickedFiles.length + result.files.length <= _maxFilesLimit) {
//             _pickedFiles.addAll(result.files);
//           } else {
//             int remainingSlots = _maxFilesLimit - _pickedFiles.length;
//             _pickedFiles.addAll(result.files.take(remainingSlots));
//             _showLimitSnackBar();
//           }
//         });
//       }
//     } catch (e) {
//       debugPrint("خطأ في اختيار الملفات: $e");
//     }
//   }

//   void _showLimitSnackBar() {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           'max_files_limit_alert'.trArgs(['$_maxFilesLimit']),
//           style: const TextStyle(
//             fontFamily: 'Cairo',
//             fontSize: 13,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         backgroundColor: const Color(0xFFEA580C),
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       ),
//     );
//   }

//   void _showErrorSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           message,
//           style: const TextStyle(
//             fontFamily: 'Cairo',
//             fontSize: 13,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         backgroundColor: Colors.red.shade700,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       ),
//     );
//   }

//   void _removeFile(int index) {
//     setState(() {
//       _pickedFiles.removeAt(index);
//     });
//   }

//   @override
//   void dispose() {
//     _titleController.dispose();
//     _descriptionController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final bool isRtl = Directionality.of(context) == TextDirection.rtl;

//     // خطوة أمان لمنع الكراش عند قلب اللغة فجأة والشاشة مفتوحة
//     if (!_categories.contains(_selectedCategory)) {
//       _selectedCategory = _categories[0];
//     }

//     return Scaffold(
//       appBar: AppBar(
//         elevation: 4,
//         shadowColor: const Color(0xFF1E40AF).withOpacity(0.15),
//         centerTitle: true,
//         automaticallyImplyLeading: true,
//         leading: IconButton(
//           icon: const Icon(
//             Icons.arrow_back_ios_new_rounded,
//             color: Colors.white,
//             size: 18,
//           ),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Text(
//           'add_new_complaint'.tr, // تمت إضافة الـ .tr هنا
//           style: const TextStyle(
//             color: Colors.white,
//             fontWeight: FontWeight.bold,
//             fontSize: 18,
//             fontFamily: 'Cairo',
//           ),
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
//           child: Stack(
//             children: [
//               SingleChildScrollView(
//                 child: Padding(
//                   padding: const EdgeInsets.all(24.0),
//                   child: Form(
//                     key: _formKey,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Container(
//                           width: double.infinity,
//                           padding: const EdgeInsets.all(16),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFF1E40AF).withOpacity(0.06),
//                             borderRadius: BorderRadius.circular(20),
//                             border: Border.all(
//                               color: const Color(0xFF1E40AF).withOpacity(0.12),
//                             ),
//                           ),
//                           child: Row(
//                             children: [
//                               const Icon(
//                                 Icons.info_outline_rounded,
//                                 color: Color(0xFF1E40AF),
//                                 size: 22,
//                               ),
//                               const SizedBox(width: 10),
//                               Expanded(
//                                 child: Text(
//                                   'fill_fields_instruction'
//                                       .tr, // تمت إضافة الـ .tr هنا
//                                   style: const TextStyle(
//                                     color: Color(0xFF1E40AF),
//                                     fontSize: 13,
//                                     fontWeight: FontWeight.bold,
//                                     fontFamily: 'Cairo',
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),

//                         const SizedBox(height: 28),

//                         _buildSectionTitle(
//                           'complaint_title_label'.tr,
//                         ), // تمت إضافة الـ .tr هنا
//                         _buildCardContainer(
//                           child: TextFormField(
//                             controller: _titleController,
//                             enabled: !_isLoading,
//                             style: const TextStyle(
//                               fontFamily: 'Cairo',
//                               fontSize: 14,
//                               fontWeight: FontWeight.w600,
//                             ),
//                             decoration: _buildInputDecoration(
//                               hintText: 'title_hint'.tr,
//                             ), // تمت إضافة الـ .tr هنا
//                             validator: (value) => value == null || value.isEmpty
//                                 ? 'title_validation'.tr
//                                 : null,
//                           ),
//                         ),

//                         const SizedBox(height: 24),

//                         _buildSectionTitle(
//                           'complaint_type_label'.tr,
//                         ), // تمت إضافة الـ .tr هنا
//                         _buildCardContainer(
//                           child: DropdownButtonFormField<String>(
//                             value: _selectedCategory,
//                             style: const TextStyle(
//                               fontFamily: 'Cairo',
//                               fontSize: 14,
//                               color: Color(0xFF1E293B),
//                               fontWeight: FontWeight.w600,
//                             ),
//                             decoration: _buildInputDecoration(
//                               hintText: 'choose_category'.tr,
//                             ), // تمت إضافة الـ .tr هنا
//                             items: _isLoading
//                                 ? null
//                                 : _categories.map((String category) {
//                                     return DropdownMenuItem<String>(
//                                       value:
//                                           category, // القيمة البرمجية تظل العربية الأصلية الثابتة لمنع الكراش
//                                       child: Text(
//                                         category.tr,
//                                       ), // النص المعروض للمستخدم يترجم بحرية تامة!
//                                     );
//                                   }).toList(),
//                             onChanged: _isLoading
//                                 ? null
//                                 : (newValue) {
//                                     setState(() {
//                                       _selectedCategory = newValue;
//                                     });
//                                   },
//                             validator: (value) => value == null
//                                 ? 'please_choose_category'.tr
//                                 : null,
//                           ),
//                         ),

//                         const SizedBox(height: 24),

//                         _buildSectionTitle(
//                           'detailed_description_label'.tr,
//                         ), // تمت إضافة الـ .tr هنا
//                         _buildCardContainer(
//                           child: TextFormField(
//                             controller: _descriptionController,
//                             maxLines: 4,
//                             enabled: !_isLoading,
//                             style: const TextStyle(
//                               fontFamily: 'Cairo',
//                               fontSize: 14,
//                             ),
//                             decoration: _buildInputDecoration(
//                               hintText: 'description_hint'.tr,
//                             ), // تمت إضافة الـ .tr هنا
//                             validator: (value) => value == null || value.isEmpty
//                                 ? 'description_validation'.tr
//                                 : null,
//                           ),
//                         ),

//                         const SizedBox(height: 24),

//                         _buildSectionTitle(
//                           'identity_privacy_label'.tr,
//                         ), // تمت إضافة الـ .tr هنا
//                         _buildCardContainer(
//                           child: SwitchListTile.adaptive(
//                             activeColor: const Color(0xFF1E40AF),
//                             contentPadding: const EdgeInsets.symmetric(
//                               horizontal: 20,
//                               vertical: 4,
//                             ),
//                             title: Text(
//                               'anonymous_title'.tr, // تمت إضافة الـ .tr هنا
//                               style: const TextStyle(
//                                 fontFamily: 'Cairo',
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.bold,
//                                 color: Color(0xFF334155),
//                               ),
//                             ),
//                             subtitle: Text(
//                               'anonymous_subtitle'.tr, // تمت إضافة الـ .tr هنا
//                               style: const TextStyle(
//                                 fontFamily: 'Cairo',
//                                 fontSize: 11,
//                                 color: Color(0xFF94A3B8),
//                               ),
//                             ),
//                             value: _isAnonymous,
//                             onChanged: _isLoading
//                                 ? null
//                                 : (bool value) {
//                                     setState(() {
//                                       _isAnonymous = value;
//                                     });
//                                   },
//                           ),
//                         ),

//                         const SizedBox(height: 24),

//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             _buildSectionTitle(
//                               'upload_attachments_label'.tr,
//                             ), // تمت إضافة الـ .tr هنا
//                             Text(
//                               '(${_pickedFiles.length}/$_maxFilesLimit)',
//                               style: TextStyle(
//                                 color: _pickedFiles.length >= _maxFilesLimit
//                                     ? Colors.red
//                                     : const Color(0xFF64748B),
//                                 fontSize: 12,
//                                 fontWeight: FontWeight.bold,
//                                 fontFamily: 'Cairo',
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 10),

//                         InkWell(
//                           onTap: _isLoading ? null : _pickFiles,
//                           borderRadius: BorderRadius.circular(24),
//                           child: Container(
//                             width: double.infinity,
//                             padding: const EdgeInsets.symmetric(vertical: 28),
//                             decoration: BoxDecoration(
//                               color: _pickedFiles.isEmpty
//                                   ? Colors.white
//                                   : const Color(0xFF0EA5E9).withOpacity(0.03),
//                               borderRadius: BorderRadius.circular(24),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withOpacity(0.03),
//                                   blurRadius: 15,
//                                   offset: const Offset(0, 8),
//                                 ),
//                               ],
//                               border: Border.all(
//                                 color: _pickedFiles.isEmpty
//                                     ? const Color(0xFFCBD5E1)
//                                     : const Color(0xFF0EA5E9),
//                                 width: 1.8,
//                               ),
//                             ),
//                             child: Column(
//                               children: [
//                                 Container(
//                                   padding: const EdgeInsets.all(14),
//                                   decoration: BoxDecoration(
//                                     color: const Color(
//                                       0xFF0EA5E9,
//                                     ).withOpacity(0.12),
//                                     shape: BoxShape.circle,
//                                   ),
//                                   child: Icon(
//                                     _pickedFiles.isEmpty
//                                         ? Icons.cloud_upload_rounded
//                                         : Icons.add_moderator_rounded,
//                                     color: const Color(0xFF0EA5E9),
//                                     size: 36,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 12),
//                                 Text(
//                                   'click_to_add_files'
//                                       .tr, // تمت إضافة الـ .tr هنا
//                                   style: const TextStyle(
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.bold,
//                                     color: Color(0xFF1E293B),
//                                     fontFamily: 'Cairo',
//                                   ),
//                                 ),
//                                 const SizedBox(height: 4),
//                                 const Text(
//                                   'PNG, JPG, PDF, DOCX',
//                                   style: TextStyle(
//                                     fontSize: 11,
//                                     color: Color(0xFF94A3B8),
//                                     fontFamily: 'Cairo',
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),

//                         if (_pickedFiles.isNotEmpty) ...[
//                           const SizedBox(height: 16),
//                           ListView.builder(
//                             shrinkWrap: true,
//                             physics: const NeverScrollableScrollPhysics(),
//                             itemCount: _pickedFiles.length,
//                             itemBuilder: (context, index) {
//                               final file = _pickedFiles[index];
//                               return Container(
//                                 margin: const EdgeInsets.only(bottom: 10),
//                                 padding: const EdgeInsets.all(12),
//                                 decoration: BoxDecoration(
//                                   color: Colors.white,
//                                   borderRadius: BorderRadius.circular(16),
//                                   border: Border.all(
//                                     color: const Color(0xFFE2E8F0),
//                                   ),
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: Colors.black.withOpacity(0.02),
//                                       blurRadius: 6,
//                                       offset: const Offset(0, 3),
//                                     ),
//                                   ],
//                                 ),
//                                 child: Row(
//                                   children: [
//                                     Container(
//                                       padding: const EdgeInsets.all(8),
//                                       decoration: BoxDecoration(
//                                         color: const Color(0xFFF1F5F9),
//                                         borderRadius: BorderRadius.circular(12),
//                                       ),
//                                       child: const Icon(
//                                         Icons.description_rounded,
//                                         color: Color(0xFF1E40AF),
//                                         size: 24,
//                                       ),
//                                     ),
//                                     const SizedBox(width: 14),
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             file.name.length > 25
//                                                 ? '${file.name.substring(0, 22)}...'
//                                                 : file.name,
//                                             style: const TextStyle(
//                                               fontSize: 13,
//                                               fontWeight: FontWeight.bold,
//                                               fontFamily: 'Cairo',
//                                               color: Color(0xFF1E293B),
//                                             ),
//                                           ),
//                                           Text(
//                                             '${(file.size / 1024).toStringAsFixed(1)} KB',
//                                             style: const TextStyle(
//                                               fontSize: 11,
//                                               color: Color(0xFF94A3B8),
//                                               fontWeight: FontWeight.w500,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                     IconButton(
//                                       icon: const Icon(
//                                         Icons.delete_sweep_rounded,
//                                         color: Color(0xFFEF4444),
//                                         size: 22,
//                                       ),
//                                       onPressed: _isLoading
//                                           ? null
//                                           : () => _removeFile(index),
//                                     ),
//                                   ],
//                                 ),
//                               );
//                             },
//                           ),
//                         ],

//                         const SizedBox(height: 36),

//                         Container(
//                           width: double.infinity,
//                           height: 58,
//                           decoration: BoxDecoration(
//                             gradient: const LinearGradient(
//                               colors: [Color(0xFF1D4ED8), Color(0xFF0284C7)],
//                               begin: Alignment.topLeft,
//                               end: Alignment.bottomRight,
//                             ),
//                             borderRadius: BorderRadius.circular(20),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: const Color(0xFF1E40AF).withOpacity(0.3),
//                                 blurRadius: 16,
//                                 offset: const Offset(0, 8),
//                               ),
//                             ],
//                           ),
//                           child: ElevatedButton(
//                             onPressed: _isLoading ? null : _submitComplaint,
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.transparent,
//                               shadowColor: Colors.transparent,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                             ),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 const Icon(
//                                   Icons.send_rounded,
//                                   color: Colors.white,
//                                   size: 20,
//                                 ),
//                                 const SizedBox(width: 10),
//                                 // 🛠️ تم تغليف النص بـ Expanded لحمايته من الـ Overflow عند الطول
//                                 Expanded(
//                                   child: Text(
//                                     _isLoading
//                                         ? 'submitting_complaint'.tr
//                                         : 'confirm_and_send'.tr,
//                                     // textAlign: TextAlign.center لضمان توسط النص إذا نزل لسطرين
//                                     textAlign: TextAlign.center,
//                                     style: const TextStyle(
//                                       color: Colors.white,
//                                       fontSize:
//                                           15, // تصغير بسيط جداً من 16 إلى 15 لمرونة أكبر مع اللغات
//                                       fontWeight: FontWeight.bold,
//                                       fontFamily: 'Cairo',
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),

//               if (_isLoading)
//                 Container(
//                   color: Colors.black.withOpacity(0.15),
//                   child: const Center(
//                     child: CircularProgressIndicator(color: Color(0xFF1D4ED8)),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSectionTitle(String title) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8.0, left: 4.0, right: 4.0),
//       child: Text(
//         title,
//         style: const TextStyle(
//           color: Color(0xFF334155),
//           fontSize: 14,
//           fontWeight: FontWeight.bold,
//           fontFamily: 'Cairo',
//         ),
//       ),
//     );
//   }

//   Widget _buildCardContainer({required Widget child}) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 16,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       child: child,
//     );
//   }

//   InputDecoration _buildInputDecoration({required String hintText}) {
//     return InputDecoration(
//       hintText: hintText,
//       hintStyle: const TextStyle(
//         color: Color(0xFF94A3B8),
//         fontSize: 13,
//         fontFamily: 'Cairo',
//         fontWeight: FontWeight.w500,
//       ),
//       fillColor: Colors.transparent,
//       filled: true,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(18),
//         borderSide: BorderSide.none,
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(18),
//         borderSide: BorderSide.none,
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(18),
//         borderSide: const BorderSide(color: Color(0xFF1E40AF), width: 1.8),
//       ),
//       errorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(18),
//         borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
//       ),
//       focusedErrorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(18),
//         borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
//       ),
//     );
//   }

//   void _showSuccessDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return Dialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(28),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(28.0),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF10B981).withOpacity(0.15),
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(
//                     Icons.check_circle_rounded,
//                     color: Color(0xFF10B981),
//                     size: 54,
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 Text(
//                   'success_title'.tr,
//                   style: const TextStyle(
//                     fontSize: 19,
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xFF1E293B),
//                     fontFamily: 'Cairo',
//                   ),
//                 ), // تمت إضافة الـ .tr هنا
//                 const SizedBox(height: 10),
//                 Text(
//                   'success_subtitle'.tr,
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(
//                     fontSize: 13,
//                     color: Color(0xFF64748B),
//                     fontFamily: 'Cairo',
//                     height: 1.5,
//                   ),
//                 ), // تمت إضافة الـ .tr هنا
//                 const SizedBox(height: 28),
//                 SizedBox(
//                   width: double.infinity,
//                   height: 50,
//                   child: ElevatedButton(
//                     onPressed: () {
//                       Navigator.pop(context);
//                       Navigator.pop(context);
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF1E40AF),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(14),
//                       ),
//                       elevation: 2,
//                     ),
//                     child: Text(
//                       'ok'.tr,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontFamily: 'Cairo',
//                         fontWeight: FontWeight.bold,
//                         fontSize: 15,
//                       ),
//                     ), // تمت إضافة الـ .tr هنا
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }


