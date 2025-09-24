import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

class NewLeadScreen extends StatefulWidget {
  final Map<String, dynamic>? leadData;

  const NewLeadScreen({super.key, this.leadData});

  @override
  State<NewLeadScreen> createState() => _NewLeadScreenState();
}

class _NewLeadScreenState extends State<NewLeadScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _schemaData;
  String? _error;
  bool _isSubmitting = false;

  // Form controllers
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _designationController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _budgetController = TextEditingController();

  // Dropdown values
  String? _selectedSource;
  String? _selectedUrgency;
  String? _selectedRequirementType;
  String? _selectedIndustryType;
  String? _selectedLeadStatus;
  String? _selectedType;

  // File upload
  File? _selectedFile;
  String? _fileName;

  // Country code
  String _countryCode = '+91';

  // Dropdown options
  final List<String> _sourceOptions = [
    'Referral',
    'Website',
    'Walk-in',
    'Social Media',
    'Advertisement',
    'Cold Call',
  ];
  final List<String> _urgencyOptions = ['High', 'Medium', 'Low'];
  final List<String> _requirementOptions = [
    'CCTV',
    'Networking',
    'Biometric',
    'Access Control',
    'Fire Safety',
    'Other',
  ];
  final List<String> _industryOptions = [
    'Pharma',
    'School',
    'Manufacturing',
    'Retail',
    'Healthcare',
    'IT',
    'Banking',
    'Other',
  ];
  final List<String> _statusOptions = [
    'Hold',
    'Converted',
    'Lost',
    'New',
    'Qualified',
    'Unqualified',
  ];
  final List<String> _typeOptions = ['AMC', 'Other'];

  @override
  void initState() {
    super.initState();
    _loadUISchema();
    _populateFormIfEditing();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _companyNameController.dispose();
    _designationController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _populateFormIfEditing() {
    if (widget.leadData != null) {
      final data = widget.leadData!;
      _fullNameController.text = data['name'] ?? '';
      _companyNameController.text = data['company'] ?? '';
      _designationController.text = data['designation'] ?? '';
      _phoneController.text = (data['phone'] ?? '')
          .replaceAll('+91 ', '')
          .replaceAll('*', '')
          .replaceAll(' ', '');
      _emailController.text = data['email'] ?? '';
      _addressController.text = data['address'] ?? '';
      _budgetController.text = data['budget'] ?? '';

      _selectedSource = data['source'];
      _selectedUrgency = data['urgency'];
      _selectedRequirementType = data['requirement'];
      _selectedIndustryType = data['industry'];
      _selectedLeadStatus = data['status'];
      _selectedType = data['type'];
    }
  }

  Future<void> _loadUISchema() async {
    try {
      debugPrint('🔄 NEW_LEAD: Loading UI schema from backend...');

      final response = await http
          .get(
            Uri.parse('http://10.0.2.2:8000/api/ui/new-lead-screen'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('✅ NEW_LEAD: Successfully loaded schema from backend');

        setState(() {
          _schemaData = data;
          _isLoading = false;
          _error = null;
        });
      } else {
        throw Exception('Failed to load schema: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('! NEW_LEAD: Backend unavailable, using fallback: $e');
      _loadFallbackSchema();
    }
  }

  void _loadFallbackSchema() {
    debugPrint('🔄 NEW_LEAD: Using fallback schema');

    final fallbackSchema = {
      'type': 'screen',
      'title': 'New Leads',
      'appbar': {
        'title': 'New Leads',
        'backgroundColor': '#007C2F',
        'foregroundColor': '#FFFFFF',
        'showBackButton': true,
        'actions': [
          {
            'type': 'notification_bell',
            'hasUnread': true,
            'count': 2,
            'action': 'onNotificationTap',
          },
        ],
      },
    };

    setState(() {
      _schemaData = fallbackSchema;
      _isLoading = false;
      _error = null;
    });
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
      return 'Name can only contain letters and spaces';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    if (!RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
      return 'Please enter a valid 10-digit phone number';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Address is required';
    }
    if (value.trim().length < 10) {
      return 'Address must be at least 10 characters';
    }
    return null;
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final fileSize = await file.length();

        // Check file size (2MB limit)
        if (fileSize > 2 * 1024 * 1024) {
          Get.snackbar(
            'File Too Large',
            'Please select a file smaller than 2MB',
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return;
        }

        setState(() {
          _selectedFile = file;
          _fileName = result.files.single.name;
        });

        debugPrint(
          '📎 NEW_LEAD: File selected: $_fileName (${fileSize} bytes)',
        );
      }
    } catch (e) {
      debugPrint('❌ NEW_LEAD: Error picking file: $e');
      Get.snackbar(
        'File Selection Error',
        'Failed to select file. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validate dropdowns
    if (_selectedSource == null) {
      Get.snackbar(
        'Validation Error',
        'Please select a source',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    if (_selectedUrgency == null) {
      Get.snackbar(
        'Validation Error',
        'Please select urgency',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    if (_selectedRequirementType == null) {
      Get.snackbar(
        'Validation Error',
        'Please select requirement type',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    if (_selectedIndustryType == null) {
      Get.snackbar(
        'Validation Error',
        'Please select industry type',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    if (_selectedLeadStatus == null) {
      Get.snackbar(
        'Validation Error',
        'Please select lead status',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    if (_selectedType == null) {
      Get.snackbar(
        'Validation Error',
        'Please select type',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      debugPrint('📤 NEW_LEAD: Submitting form...');

      final leadData = {
        'full_name': _fullNameController.text.trim(),
        'company_name': _companyNameController.text.trim(),
        'designation': _designationController.text.trim(),
        'phone_number': '$_countryCode${_phoneController.text.trim()}',
        'email': _emailController.text.trim(),
        'address': _addressController.text.trim(),
        'budget_range': _budgetController.text.trim(),
        'source': _selectedSource,
        'urgency': _selectedUrgency,
        'requirement_type': _selectedRequirementType,
        'industry_type': _selectedIndustryType,
        'lead_status': _selectedLeadStatus,
        'type': _selectedType,
        'file_name': _fileName,
      };

      debugPrint('📋 NEW_LEAD: Lead data: $leadData');

      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      Get.snackbar(
        'Success',
        widget.leadData != null
            ? 'Lead updated successfully!'
            : 'Lead created successfully!',
        backgroundColor: const Color(0xFF007C2F),
        colorText: Colors.white,
      );

      // Navigate back
      Get.back();
    } catch (e) {
      debugPrint('❌ NEW_LEAD: Error submitting form: $e');
      Get.snackbar(
        'Error',
        'Failed to submit lead. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F5F5),
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF007C2F)),
          ),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        appBar: AppBar(
          title: const Text('New Lead'),
          backgroundColor: const Color(0xFF007C2F),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $_error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadUISchema,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return _buildScreen();
  }

  Widget _buildScreen() {
    final appbarData = _schemaData!['appbar'] as Map<String, dynamic>;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: _buildAppBar(appbarData),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar(Map<String, dynamic> appbarData) {
    final title = appbarData['title'] as String;
    final backgroundColor = Color(
      int.parse(appbarData['backgroundColor'].substring(1), radix: 16) +
          0xFF000000,
    );
    final foregroundColor = Color(
      int.parse(appbarData['foregroundColor'].substring(1), radix: 16) +
          0xFF000000,
    );
    final showBackButton = appbarData['showBackButton'] as bool? ?? false;
    final actions = appbarData['actions'] as List<dynamic>? ?? [];

    return AppBar(
      title: Text(title),
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      automaticallyImplyLeading: showBackButton,
      actions: actions.map<Widget>((actionData) {
        final actionType = actionData['type'] as String;
        if (actionType == 'notification_bell') {
          final hasUnread = actionData['hasUnread'] as bool? ?? false;
          return IconButton(
            onPressed: () {
              debugPrint('📱 NEW_LEAD: Notification tapped');
              // TODO: Navigate to notification screen
            },
            icon: Stack(
              children: [
                const Icon(Icons.notifications),
                if (hasUnread)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 12,
                        minHeight: 12,
                      ),
                      child: Text(
                        '${actionData['count'] ?? ''}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      }).toList(),
    );
  }

  Widget _buildBody() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Text Fields
                  _buildTextField(
                    controller: _fullNameController,
                    label: 'Full Name',
                    validator: _validateName,
                    required: true,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _companyNameController,
                    label: 'Company Name ( Optional )',
                    required: false,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _designationController,
                    label: 'Designation ( Optional )',
                    required: false,
                  ),
                  const SizedBox(height: 16),
                  _buildPhoneField(),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _emailController,
                    label: 'Email',
                    validator: _validateEmail,
                    required: true,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _addressController,
                    label: 'Address',
                    validator: _validateAddress,
                    required: true,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _budgetController,
                    label: 'Budget Range',
                    required: false,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 24),

                  // Dropdown Fields
                  _buildDropdownField(
                    label: 'Source',
                    value: _selectedSource,
                    options: _sourceOptions,
                    onChanged: (value) =>
                        setState(() => _selectedSource = value),
                    required: true,
                  ),
                  const SizedBox(height: 16),
                  _buildDropdownField(
                    label: 'Urgency',
                    value: _selectedUrgency,
                    options: _urgencyOptions,
                    onChanged: (value) =>
                        setState(() => _selectedUrgency = value),
                    required: true,
                  ),
                  const SizedBox(height: 16),
                  _buildDropdownField(
                    label: 'Requirement Type',
                    value: _selectedRequirementType,
                    options: _requirementOptions,
                    onChanged: (value) =>
                        setState(() => _selectedRequirementType = value),
                    required: true,
                  ),
                  const SizedBox(height: 16),
                  _buildDropdownField(
                    label: 'Industry Type',
                    value: _selectedIndustryType,
                    options: _industryOptions,
                    onChanged: (value) =>
                        setState(() => _selectedIndustryType = value),
                    required: true,
                  ),
                  const SizedBox(height: 16),
                  _buildDropdownField(
                    label: 'Lead Status',
                    value: _selectedLeadStatus,
                    options: _statusOptions,
                    onChanged: (value) =>
                        setState(() => _selectedLeadStatus = value),
                    required: true,
                  ),
                  const SizedBox(height: 16),
                  _buildDropdownField(
                    label: 'Type',
                    value: _selectedType,
                    options: _typeOptions,
                    onChanged: (value) => setState(() => _selectedType = value),
                    required: true,
                  ),
                  const SizedBox(height: 24),

                  // File Upload
                  _buildFileUpload(),
                  const SizedBox(height: 100), // Space for submit button
                ],
              ),
            ),
          ),

          // Submit Button
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007C2F),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Text(
                        widget.leadData != null ? 'Update' : 'Submit',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    bool required = false,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF007C2F)),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Number',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE0E0E0)),
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
              ),
              child: Text(
                _countryCode,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _phoneController,
                validator: _validatePhone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFF007C2F)),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.red),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> options,
    required void Function(String?) onChanged,
    bool required = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          onChanged: onChanged,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF007C2F)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          hint: const Text('Select'),
          items: options.map((String option) {
            return DropdownMenuItem<String>(value: option, child: Text(option));
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildFileUpload() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Upload photo',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickFile,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              border: Border.all(
                color: const Color(0xFFE0E0E0),
                style: BorderStyle.solid,
              ),
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.cloud_upload_outlined,
                    size: 32,
                    color: Color(0xFF007C2F),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _fileName ?? 'Click to upload',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: _fileName != null
                        ? const Color(0xFF007C2F)
                        : const Color(0xFF666666),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Aadhar Card Image in PNG or JPG (max 2Mb)',
                  style: TextStyle(fontSize: 12, color: Color(0xFF999999)),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
