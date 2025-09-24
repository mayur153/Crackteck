import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

class NewMeetingScreen extends StatefulWidget {
  final Map<String, dynamic>? meetingData;

  const NewMeetingScreen({super.key, this.meetingData});

  @override
  State<NewMeetingScreen> createState() => _NewMeetingScreenState();
}

class _NewMeetingScreenState extends State<NewMeetingScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _schemaData;
  String? _error;
  bool _isSubmitting = false;

  // Form controllers
  final _formKey = GlobalKey<FormState>();
  final _leadIdController = TextEditingController();
  final _clientNameController = TextEditingController();
  final _meetingTitleController = TextEditingController();
  final _locationController = TextEditingController();
  final _agendaController = TextEditingController();
  final _followUpTaskController = TextEditingController();

  // Dropdown values
  String? _selectedStatus;
  String? _selectedMeetingType;
  String? _selectedPriority;
  String? _selectedDuration;

  // Date and time values
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  // File upload
  File? _selectedFile;
  String? _fileName;

  // Dropdown options
  final List<String> _statusOptions = [
    'Scheduled',
    'Pending',
    'Confirmed',
    'Cancelled',
  ];
  final List<String> _meetingTypeOptions = [
    'Sales Meeting',
    'Product Demo',
    'Follow-up Meeting',
    'Contract Discussion',
    'Technical Meeting',
    'Client Presentation',
  ];
  final List<String> _priorityOptions = ['High', 'Medium', 'Low'];
  final List<String> _durationOptions = [
    '30 minutes',
    '1 hour',
    '1.5 hours',
    '2 hours',
    'Half day',
    'Full day',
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
    _clientNameController.dispose();
    _meetingTitleController.dispose();
    _locationController.dispose();
    _agendaController.dispose();
    _followUpTaskController.dispose();
    super.dispose();
  }

  void _populateFormData() {
    if (widget.meetingData != null) {
      final data = widget.meetingData!;
      _leadIdController.text = data['leadId'] ?? '';
      _clientNameController.text = data['clientName'] ?? '';
      _meetingTitleController.text = data['title'] ?? '';
      _locationController.text = data['location'] ?? '';
      _agendaController.text = data['agenda'] ?? '';
      _followUpTaskController.text = data['followUpTask'] ?? '';

      _selectedStatus = data['status'];
      _selectedMeetingType = data['type'];
      _selectedPriority = data['priority'];
      _selectedDuration = data['duration'];

      // Parse date and time
      if (data['date'] != null) {
        try {
          // For now, set to current date - in real implementation, parse the date
          _selectedDate = DateTime.now();
        } catch (e) {
          debugPrint('Error parsing date: $e');
        }
      }

      if (data['time'] != null) {
        try {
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
      debugPrint('🔄 NEW_MEETING: Loading UI schema from backend...');

      final response = await http
          .get(
            Uri.parse('http://10.0.2.2:8000/api/ui/new-meeting-screen'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('✅ NEW_MEETING: Successfully loaded schema from backend');

        setState(() {
          _schemaData = data;
          _isLoading = false;
          _error = null;
        });
      } else {
        throw Exception('Failed to load schema: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('! NEW_MEETING: Backend unavailable, using fallback: $e');
      setState(() {
        _isLoading = false;
        _error = e.toString();
        _schemaData = _getFallbackSchema();
      });
    }
  }

  Map<String, dynamic> _getFallbackSchema() {
    debugPrint('🔄 NEW_MEETING: Using fallback schema');
    return {
      'type': 'screen',
      'title': 'New Meeting',
      'appbar': {
        'title': 'New Meeting',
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
            'title': 'Meeting Information',
            'fields': [],
          },
        ],
      },
    };
  }

  void _handleAction(String action, Map<String, dynamic>? data) {
    debugPrint('🎯 NEW_MEETING: Handling action: $action');

    switch (action) {
      case 'onSubmitMeeting':
        _submitForm();
        break;
      case 'onNotificationTap':
        debugPrint('📱 NEW_MEETING: Notification tapped');
        Get.snackbar(
          'Notifications',
          'Opening notifications...',
          backgroundColor: const Color(0xFF007C2F),
          colorText: Colors.white,
        );
        break;
      default:
        debugPrint('❓ NEW_MEETING: Unknown action: $action');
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
      debugPrint('📤 NEW_MEETING: Submitting meeting form...');

      // Prepare form data
      final formData = {
        'leadId': _leadIdController.text,
        'clientName': _clientNameController.text,
        'meetingTitle': _meetingTitleController.text,
        'location': _locationController.text,
        'agenda': _agendaController.text,
        'followUpTask': _followUpTaskController.text,
        'status': _selectedStatus,
        'meetingType': _selectedMeetingType,
        'priority': _selectedPriority,
        'duration': _selectedDuration,
        'meetingDate': _selectedDate?.toIso8601String(),
        'meetingTime': '${_selectedTime?.hour}:${_selectedTime?.minute}',
        'attachments': _fileName,
      };

      debugPrint('📋 NEW_MEETING: Form data: $formData');

      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      Get.snackbar(
        'Success',
        widget.meetingData != null
            ? 'Meeting updated successfully!'
            : 'Meeting created successfully!',
        backgroundColor: const Color(0xFF4CAF50),
        colorText: Colors.white,
      );

      // Navigate back
      Get.back();
    } catch (e) {
      debugPrint('❌ NEW_MEETING: Submit error: $e');
      Get.snackbar(
        'Error',
        'Failed to submit meeting. Please try again.',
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

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf', 'doc', 'docx'],
      );

      if (result != null) {
        setState(() {
          _selectedFile = File(result.files.single.path!);
          _fileName = result.files.single.name;
        });

        // Check file size (2MB limit)
        final fileSize = await _selectedFile!.length();
        if (fileSize > 2 * 1024 * 1024) {
          setState(() {
            _selectedFile = null;
            _fileName = null;
          });
          Get.snackbar(
            'File Too Large',
            'Please select a file smaller than 2MB',
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      debugPrint('Error picking file: $e');
      Get.snackbar(
        'Error',
        'Failed to pick file. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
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
          'Date *',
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
          'Time *',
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

  Widget _buildFileUploadField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Attachments',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickFile,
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
                Expanded(
                  child: Text(
                    _fileName ??
                        'Click to upload (PNG, JPG, PDF, DOC - Max 2MB)',
                    style: TextStyle(
                      fontSize: 16,
                      color: _fileName != null ? Colors.black : Colors.grey,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.attach_file, color: Colors.grey),
              ],
            ),
          ),
        ),
        if (_fileName != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 16),
                const SizedBox(width: 4),
                Text(
                  'File selected: $_fileName',
                  style: const TextStyle(color: Colors.green, fontSize: 12),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedFile = null;
                      _fileName = null;
                    });
                  },
                  child: const Icon(Icons.close, color: Colors.red, size: 16),
                ),
              ],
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
          title: const Text('New Meeting'),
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
          title: const Text('New Meeting'),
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
        title: Text(_schemaData?['title'] ?? 'New Meeting'),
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
            icon: const Icon(Icons.notifications),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Meeting Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Lead ID
              _buildTextField(
                controller: _leadIdController,
                label: 'Lead ID',
                required: true,
                validator: (value) => _validateRequired(value, 'Lead ID'),
              ),
              const SizedBox(height: 16),

              // Client Name
              _buildTextField(
                controller: _clientNameController,
                label: 'Client / Lead Name',
                required: true,
                validator: (value) => _validateRequired(value, 'Client Name'),
              ),
              const SizedBox(height: 16),

              // Date and Time Row
              Row(
                children: [
                  Expanded(child: _buildDateField()),
                  const SizedBox(width: 16),
                  Expanded(child: _buildTimeField()),
                ],
              ),
              const SizedBox(height: 16),

              // Status
              _buildDropdownField(
                value: _selectedStatus,
                label: 'Status',
                items: _statusOptions,
                onChanged: (value) => setState(() => _selectedStatus = value),
                required: true,
              ),
              const SizedBox(height: 16),

              // Meeting Title
              _buildTextField(
                controller: _meetingTitleController,
                label: 'Meeting Title',
                required: true,
                validator: (value) => _validateRequired(value, 'Meeting Title'),
              ),
              const SizedBox(height: 16),

              // Meeting Type
              _buildDropdownField(
                value: _selectedMeetingType,
                label: 'Meeting Type',
                items: _meetingTypeOptions,
                onChanged: (value) =>
                    setState(() => _selectedMeetingType = value),
                required: true,
              ),
              const SizedBox(height: 16),

              // Location
              _buildTextField(
                controller: _locationController,
                label: 'Location / Meeting Link',
                required: false,
              ),
              const SizedBox(height: 16),

              // Agenda
              _buildTextField(
                controller: _agendaController,
                label: 'Meeting Agenda / Notes',
                required: false,
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Follow-up Task
              _buildTextField(
                controller: _followUpTaskController,
                label: 'Follow-up Task',
                required: false,
              ),
              const SizedBox(height: 16),

              // Priority and Duration Row
              Row(
                children: [
                  Expanded(
                    child: _buildDropdownField(
                      value: _selectedPriority,
                      label: 'Priority',
                      items: _priorityOptions,
                      onChanged: (value) =>
                          setState(() => _selectedPriority = value),
                      required: true,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildDropdownField(
                      value: _selectedDuration,
                      label: 'Duration',
                      items: _durationOptions,
                      onChanged: (value) =>
                          setState(() => _selectedDuration = value),
                      required: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // File Upload
              _buildFileUploadField(),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => _handleAction('onSubmitMeeting', null),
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
                          widget.meetingData != null
                              ? 'Update Meeting'
                              : 'Submit',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
