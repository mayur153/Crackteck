import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class NewFollowUpScreen extends StatefulWidget {
  final Map<String, dynamic>? followUpData;

  const NewFollowUpScreen({super.key, this.followUpData});

  @override
  State<NewFollowUpScreen> createState() => _NewFollowUpScreenState();
}

class _NewFollowUpScreenState extends State<NewFollowUpScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _schemaData;
  String? _error;
  bool _isSubmitting = false;

  // Form controllers
  final _formKey = GlobalKey<FormState>();
  final _leadIdController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _companyController = TextEditingController();
  final _objectiveController = TextEditingController();
  final _notesController = TextEditingController();

  // Dropdown values
  String? _selectedPriority;
  String? _selectedType;
  String? _selectedStatus;
  String? _selectedLeadSource;

  // Date and time values
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  // Country code
  String _countryCode = '+91';

  // Dropdown options
  final List<String> _priorityOptions = ['High', 'Medium', 'Low'];
  final List<String> _typeOptions = [
    'Sales Call',
    'Product Demo',
    'Proposal Review',
    'Contract Discussion',
    'Technical Meeting',
    'Site Visit',
  ];
  final List<String> _statusOptions = [
    'Scheduled',
    'In Progress',
    'Completed',
    'Overdue',
    'Cancelled',
  ];
  final List<String> _leadSourceOptions = [
    'Website',
    'Referral',
    'Cold Call',
    'Social Media',
    'Advertisement',
    'Trade Show',
  ];

  @override
  void initState() {
    super.initState();
    _loadUISchema();
    _populateFormData();
  }

  @override
  void dispose() {
    _leadIdController.dispose();
    _contactNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _companyController.dispose();
    _objectiveController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _populateFormData() {
    if (widget.followUpData != null) {
      final data = widget.followUpData!;
      _leadIdController.text = data['leadId'] ?? '';
      _contactNameController.text = data['contactName'] ?? '';
      _phoneController.text = data['phone']?.replaceFirst('+91', '') ?? '';
      _emailController.text = data['email'] ?? '';
      _companyController.text = data['company'] ?? '';
      _objectiveController.text = data['objective'] ?? '';
      _notesController.text = data['notes'] ?? '';

      _selectedPriority = data['priority'];
      _selectedType = data['type'];
      _selectedStatus = data['status'];
      _selectedLeadSource = data['leadSource'];

      // Parse date and time
      if (data['scheduledDate'] != null) {
        try {
          // Assuming date format is "DD MMM YYYY"
          final dateStr = data['scheduledDate'] as String;
          // For now, set to current date - in real implementation, parse the date
          _selectedDate = DateTime.now();
        } catch (e) {
          debugPrint('Error parsing date: $e');
        }
      }

      if (data['scheduledTime'] != null) {
        try {
          // Assuming time format is "HH:MM AM/PM"
          final timeStr = data['scheduledTime'] as String;
          // For now, set to current time - in real implementation, parse the time
          _selectedTime = TimeOfDay.now();
        } catch (e) {
          debugPrint('Error parsing time: $e');
        }
      }
    }
  }

  Future<void> _loadUISchema() async {
    try {
      debugPrint('🔄 NEW_FOLLOW_UP: Loading UI schema from backend...');

      final response = await http
          .get(
            Uri.parse('http://10.0.2.2:8000/api/ui/new-follow-up-screen'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('✅ NEW_FOLLOW_UP: Successfully loaded schema from backend');

        setState(() {
          _schemaData = data;
          _isLoading = false;
          _error = null;
        });
      } else {
        throw Exception('Failed to load schema: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('! NEW_FOLLOW_UP: Backend unavailable, using fallback: $e');
      setState(() {
        _isLoading = false;
        _error = e.toString();
        _schemaData = _getFallbackSchema();
      });
    }
  }

  Map<String, dynamic> _getFallbackSchema() {
    debugPrint('🔄 NEW_FOLLOW_UP: Using fallback schema');
    return {
      'type': 'screen',
      'title': 'New Follow-Up',
      'appbar': {
        'title': 'New Follow-Up',
        'backgroundColor': '#007C2F',
        'foregroundColor': '#FFFFFF',
        'showBackButton': true,
      },
      'body': {
        'type': 'scroll_view',
        'padding': {'all': 16},
        'children': [
          {
            'type': 'form_section',
            'title': 'Follow-Up Information',
            'fields': [],
          },
        ],
      },
    };
  }

  void _handleAction(String action, Map<String, dynamic>? data) {
    debugPrint('🎯 NEW_FOLLOW_UP: Handling action: $action');

    switch (action) {
      case 'onSubmitFollowUp':
        _submitForm();
        break;
      case 'onNotificationTap':
        debugPrint('📱 NEW_FOLLOW_UP: Notification tapped');
        Get.snackbar(
          'Notifications',
          'Opening notifications...',
          backgroundColor: const Color(0xFF007C2F),
          colorText: Colors.white,
        );
        break;
      default:
        debugPrint('❓ NEW_FOLLOW_UP: Unknown action: $action');
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      Get.snackbar(
        'Validation Error',
        'Please fill in all required fields correctly',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (_selectedDate == null || _selectedTime == null) {
      Get.snackbar(
        'Validation Error',
        'Please select both date and time',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      debugPrint('📤 NEW_FOLLOW_UP: Submitting follow-up form...');

      // Prepare form data
      final formData = {
        'leadId': _leadIdController.text,
        'contactName': _contactNameController.text,
        'phone': '$_countryCode${_phoneController.text}',
        'email': _emailController.text,
        'company': _companyController.text,
        'objective': _objectiveController.text,
        'priority': _selectedPriority,
        'type': _selectedType,
        'status': _selectedStatus,
        'leadSource': _selectedLeadSource,
        'scheduledDate': _selectedDate?.toIso8601String(),
        'scheduledTime': '${_selectedTime?.hour}:${_selectedTime?.minute}',
        'notes': _notesController.text,
      };

      debugPrint('📋 NEW_FOLLOW_UP: Form data: $formData');

      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      Get.snackbar(
        'Success',
        widget.followUpData != null
            ? 'Follow-up updated successfully!'
            : 'Follow-up created successfully!',
        backgroundColor: const Color(0xFF4CAF50),
        colorText: Colors.white,
      );

      // Navigate back
      Get.back();
    } catch (e) {
      debugPrint('❌ NEW_FOLLOW_UP: Submit error: $e');
      Get.snackbar(
        'Error',
        'Failed to submit follow-up. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!GetUtils.isEmail(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    if (value.trim().length < 10) {
      return 'Please enter a valid phone number';
    }
    return null;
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
          label + (required ? ' *' : ''),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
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
          'Contact Number *',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  bottomLeft: Radius.circular(8),
                ),
                color: Colors.grey[100],
              ),
              child: Text(_countryCode, style: const TextStyle(fontSize: 16)),
            ),
            Expanded(
              child: TextFormField(
                controller: _phoneController,
                validator: _validatePhone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(8),
                      bottomRight: Radius.circular(8),
                    ),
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
    required String? value,
    required String label,
    required List<String> items,
    required void Function(String?) onChanged,
    bool required = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label + (required ? ' *' : ''),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          onChanged: onChanged,
          validator: required
              ? (value) => value == null ? '$label is required' : null
              : null,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
          ),
          items: items.map((String item) {
            return DropdownMenuItem<String>(value: item, child: Text(item));
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Scheduled Date *',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _selectDate,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedDate != null
                      ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                      : 'Select date',
                  style: TextStyle(
                    fontSize: 16,
                    color: _selectedDate != null ? Colors.black : Colors.grey,
                  ),
                ),
                const Icon(Icons.calendar_today, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Scheduled Time *',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _selectTime,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedTime != null
                      ? _selectedTime!.format(context)
                      : 'Select time',
                  style: TextStyle(
                    fontSize: 16,
                    color: _selectedTime != null ? Colors.black : Colors.grey,
                  ),
                ),
                const Icon(Icons.access_time, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('New Follow-Up'),
          backgroundColor: const Color(0xFF007C2F),
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF007C2F)),
          ),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('New Follow-Up'),
          backgroundColor: const Color(0xFF007C2F),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Failed to load form'),
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.grey)),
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

    return Scaffold(
      appBar: AppBar(
        title: Text(_schemaData?['title'] ?? 'New Follow-Up'),
        backgroundColor: Color(
          int.parse(
            _schemaData?['appbar']?['backgroundColor']?.replaceFirst(
                  '#',
                  '0xFF',
                ) ??
                '0xFF007C2F',
          ),
        ),
        foregroundColor: Color(
          int.parse(
            _schemaData?['appbar']?['foregroundColor']?.replaceFirst(
                  '#',
                  '0xFF',
                ) ??
                '0xFFFFFFFF',
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _handleAction('onNotificationTap', null),
            icon: Stack(
              children: [
                const Icon(Icons.notifications),
                if (_schemaData?['appbar']?['actions']?[0]?['hasUnread'] ==
                    true)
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
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '${_schemaData?['appbar']?['actions']?[0]?['count'] ?? ''}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Follow-Up Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Lead ID
                    _buildTextField(
                      controller: _leadIdController,
                      label: 'Lead ID',
                      validator: (value) => _validateRequired(value, 'Lead ID'),
                      required: true,
                    ),
                    const SizedBox(height: 16),

                    // Contact Name
                    _buildTextField(
                      controller: _contactNameController,
                      label: 'Contact Name',
                      validator: (value) =>
                          _validateRequired(value, 'Contact Name'),
                      required: true,
                    ),
                    const SizedBox(height: 16),

                    // Phone Number
                    _buildPhoneField(),
                    const SizedBox(height: 16),

                    // Email
                    _buildTextField(
                      controller: _emailController,
                      label: 'Email',
                      validator: _validateEmail,
                      required: true,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),

                    // Company Name
                    _buildTextField(
                      controller: _companyController,
                      label: 'Company Name',
                      validator: (value) =>
                          _validateRequired(value, 'Company Name'),
                      required: true,
                    ),
                    const SizedBox(height: 16),

                    // Follow-up Objective
                    _buildTextField(
                      controller: _objectiveController,
                      label: 'Follow-up Objective',
                      validator: (value) =>
                          _validateRequired(value, 'Follow-up Objective'),
                      required: true,
                    ),
                    const SizedBox(height: 16),

                    // Priority Level
                    _buildDropdownField(
                      value: _selectedPriority,
                      label: 'Priority Level',
                      items: _priorityOptions,
                      onChanged: (value) =>
                          setState(() => _selectedPriority = value),
                      required: true,
                    ),
                    const SizedBox(height: 16),

                    // Follow-up Type
                    _buildDropdownField(
                      value: _selectedType,
                      label: 'Follow-up Type',
                      items: _typeOptions,
                      onChanged: (value) =>
                          setState(() => _selectedType = value),
                      required: true,
                    ),
                    const SizedBox(height: 16),

                    // Status
                    _buildDropdownField(
                      value: _selectedStatus,
                      label: 'Status',
                      items: _statusOptions,
                      onChanged: (value) =>
                          setState(() => _selectedStatus = value),
                      required: true,
                    ),
                    const SizedBox(height: 16),

                    // Lead Source
                    _buildDropdownField(
                      value: _selectedLeadSource,
                      label: 'Lead Source',
                      items: _leadSourceOptions,
                      onChanged: (value) =>
                          setState(() => _selectedLeadSource = value),
                      required: false,
                    ),
                    const SizedBox(height: 16),

                    // Scheduled Date
                    _buildDateField(),
                    const SizedBox(height: 16),

                    // Scheduled Time
                    _buildTimeField(),
                    const SizedBox(height: 16),

                    // Notes
                    _buildTextField(
                      controller: _notesController,
                      label: 'Notes/Remarks',
                      required: false,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),

          // Submit Button
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _isSubmitting
                  ? null
                  : () => _handleAction('onSubmitFollowUp', null),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF007C2F),
                foregroundColor: Colors.white,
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
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      widget.followUpData != null
                          ? 'Update Follow-Up'
                          : 'Submit',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
