import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SignupScreen extends StatefulWidget {
  final String roleName;
  final int roleId;

  const SignupScreen({super.key, required this.roleName, required this.roleId});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  bool _isLoading = true;
  bool _isSubmitting = false;
  Map<String, dynamic>? _uiSchema;
  String? _error;

  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // Form controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _aadhaarController = TextEditingController();
  final TextEditingController _panController = TextEditingController();
  final TextEditingController _licenseController = TextEditingController();
  final TextEditingController _additionalExpertiseController =
      TextEditingController();

  String _countryCode = '+91';
  String? _selectedExpertise;
  bool _termsAccepted = false;

  @override
  void initState() {
    super.initState();
    _getParameters();
    _loadUISchema();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _aadhaarController.dispose();
    _panController.dispose();
    _licenseController.dispose();
    _additionalExpertiseController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _getParameters() {
    final phoneNumber = Get.parameters['phone_number'];
    final countryCode = Get.parameters['country_code'];

    if (phoneNumber != null) {
      _phoneController.text = phoneNumber;
    }
    if (countryCode != null) {
      _countryCode = countryCode;
    }

    debugPrint(
      '🔄 SIGNUP: Parameters - Role: ${widget.roleName}, Phone: $phoneNumber',
    );
  }

  Future<void> _loadUISchema() async {
    try {
      debugPrint('🔄 SIGNUP: Loading UI schema for ${widget.roleName}...');

      String endpoint;
      switch (widget.roleId) {
        case 1:
          endpoint = 'field_signup';
          break;
        case 2:
          endpoint = 'delivery_signup';
          break;
        case 3:
          endpoint = 'sales_signup';
          break;
        default:
          endpoint = 'field_signup';
      }

      final response = await http
          .get(
            Uri.parse('http://10.0.2.2:8000/api/ui/$endpoint'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('✅ SIGNUP: Successfully loaded schema from backend');
        setState(() {
          _uiSchema = data;
          _isLoading = false;
        });
        return;
      }
    } catch (e) {
      debugPrint('⚠️ SIGNUP: Backend unavailable, using fallback: $e');
    }

    // Fallback to local schema
    debugPrint('🔄 SIGNUP: Using fallback schema');
    setState(() {
      _uiSchema = _getFallbackSchema();
      _isLoading = false;
    });
  }

  Map<String, dynamic> _getFallbackSchema() {
    return {
      "type": "screen",
      "title": "Hi, Welcome ${widget.roleName}",
      "role_name": widget.roleName,
      "role_id": widget.roleId,
    };
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_termsAccepted) {
      Get.snackbar(
        'Terms Required',
        'Please accept the Terms and Conditions to continue',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      debugPrint('🔄 SIGNUP: Attempting signup for ${widget.roleName}...');

      Map<String, dynamic> signupData = {
        'name': _nameController.text.trim(),
        'country_code': _countryCode,
        'phone_number': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'address': _addressController.text.trim(),
        'aadhaar': _aadhaarController.text.trim(),
        'pan': _panController.text.trim(),
        'role_id': widget.roleId,
      };

      // Add role-specific fields
      if (widget.roleId == 2) {
        // Delivery Person
        signupData['license'] = _licenseController.text.trim();
      } else if (widget.roleId == 1) {
        // Field Executive
        signupData['expertise'] = _selectedExpertise;
        signupData['additional_expertise'] = _additionalExpertiseController.text
            .trim();
      }

      final response = await http
          .post(
            Uri.parse('http://10.0.2.2:8000/api/auth/signup'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: json.encode(signupData),
          )
          .timeout(const Duration(seconds: 10));

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        debugPrint(
          '✅ SIGNUP: Signup successful, navigating to OTP verification',
        );
        Get.snackbar(
          'Success',
          'Account created successfully! Please verify your phone number.',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Navigate to OTP verification
        Get.offNamed(
          '/otp_verification',
          parameters: {
            'otp_token': data['otp_token'],
            'role_id': widget.roleId.toString(),
            'role_name': widget.roleName,
            'phone_number': '$_countryCode${_phoneController.text.trim()}',
          },
        );
      } else {
        debugPrint('❌ SIGNUP: Signup failed');
        Get.snackbar(
          'Signup Failed',
          data['error'] ?? 'Failed to create account. Please try again.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('❌ SIGNUP: Error during signup: $e');
      Get.snackbar(
        'Signup Error',
        'Failed to connect to server. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  // Validation methods
  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    if (value.length < 10) {
      return 'Phone number must be at least 10 digits';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'Phone number must contain only digits';
    }
    return null;
  }

  String? _validateAddress(String? value) {
    if (value == null || value.isEmpty) {
      return 'Address is required';
    }
    if (value.length < 10) {
      return 'Please enter a complete address';
    }
    return null;
  }

  String? _validateAadhaar(String? value) {
    if (value == null || value.isEmpty) {
      return 'Aadhaar number is required';
    }
    if (value.length != 12) {
      return 'Aadhaar number must be 12 digits';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'Aadhaar number must contain only digits';
    }
    return null;
  }

  String? _validatePAN(String? value) {
    if (value == null || value.isEmpty) {
      return 'PAN number is required';
    }
    if (value.length != 10) {
      return 'PAN number must be 10 characters';
    }
    if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$').hasMatch(value.toUpperCase())) {
      return 'Please enter a valid PAN number';
    }
    return null;
  }

  String? _validateLicense(String? value) {
    if (value == null || value.isEmpty) {
      return 'License number is required';
    }
    if (value.length < 5) {
      return 'Please enter a valid license number';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: Text('Sign Up', style: const TextStyle(color: Colors.black)),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Color(0xFF4CAF50)),
                    SizedBox(height: 16),
                    Text('Loading signup form...'),
                  ],
                ),
              )
            : _buildSignupForm(),
      ),
    );
  }

  Widget _buildSignupForm() {
    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hi, Welcome',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Text(
                widget.roleName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4CAF50),
                ),
              ),
            ],
          ),
        ),

        // Scrollable form
        Expanded(
          child: Form(
            key: _formKey,
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
                _buildTextField(
                  controller: _nameController,
                  label: 'Name',
                  hint: 'Enter your full name',
                  validator: _validateName,
                ),

                const SizedBox(height: 16),

                _buildPhoneField(),

                const SizedBox(height: 16),

                _buildTextField(
                  controller: _emailController,
                  label: 'Email',
                  hint: 'Enter your email address',
                  validator: _validateEmail,
                  keyboardType: TextInputType.emailAddress,
                ),

                const SizedBox(height: 16),

                _buildTextField(
                  controller: _addressController,
                  label: 'Address',
                  hint: 'Enter your address',
                  validator: _validateAddress,
                  maxLines: 3,
                ),

                const SizedBox(height: 16),

                _buildTextField(
                  controller: _aadhaarController,
                  label: 'Aadhaar Card Number',
                  hint: 'Enter 12-digit Aadhaar number',
                  validator: _validateAadhaar,
                  keyboardType: TextInputType.number,
                ),

                const SizedBox(height: 16),

                _buildTextField(
                  controller: _panController,
                  label: 'PAN Card Number',
                  hint: 'Enter 10-character PAN number',
                  validator: _validatePAN,
                  textCapitalization: TextCapitalization.characters,
                ),

                // Role-specific fields
                if (widget.roleId == 2) ...[
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _licenseController,
                    label: 'License Number',
                    hint: 'Enter your license number',
                    validator: _validateLicense,
                  ),
                ],

                if (widget.roleId == 1) ...[
                  const SizedBox(height: 16),
                  _buildExpertiseDropdown(),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _additionalExpertiseController,
                    label: 'Add More',
                    hint: 'Additional expertise (optional)',
                  ),
                ],

                const SizedBox(height: 24),

                // File upload placeholders
                _buildFileUploadSection(),

                const SizedBox(height: 24),

                // Terms checkbox
                _buildTermsCheckbox(),

                const SizedBox(height: 24),

                // Sign up button
                _buildSignupButton(),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    TextCapitalization? textCapitalization,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization ?? TextCapitalization.none,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF4CAF50)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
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
          'Phone Number',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_countryCode, style: const TextStyle(fontSize: 16)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _phoneController,
                validator: _validatePhone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: 'Enter your phone number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFF4CAF50)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExpertiseDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Expertise',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedExpertise,
          decoration: InputDecoration(
            hintText: 'Select your expertise',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF4CAF50)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          items: ['CCTV Expert', 'Laptop Expert', 'PC Expert']
              .map(
                (expertise) =>
                    DropdownMenuItem(value: expertise, child: Text(expertise)),
              )
              .toList(),
          onChanged: (value) {
            setState(() {
              _selectedExpertise = value;
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select your expertise';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildFileUploadSection() {
    List<Widget> uploadButtons = [
      _buildFileUploadButton('Upload Aadhaar Card'),
      _buildFileUploadButton('Upload PAN Card'),
    ];

    if (widget.roleId == 2) {
      // Delivery Person
      uploadButtons.addAll([
        _buildFileUploadButton('Upload License Front'),
        _buildFileUploadButton('Upload License Back'),
      ]);
    }

    return Column(children: uploadButtons);
  }

  Widget _buildFileUploadButton(String label) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      child: OutlinedButton.icon(
        onPressed: () {
          Get.snackbar(
            'Coming Soon',
            'File upload functionality will be available soon',
            backgroundColor: Colors.blue,
            colorText: Colors.white,
          );
        },
        icon: const Icon(Icons.upload_file, color: Color(0xFF4CAF50)),
        label: Text(label, style: const TextStyle(color: Color(0xFF4CAF50))),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          side: const BorderSide(color: Color(0xFF4CAF50)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Widget _buildTermsCheckbox() {
    return Row(
      children: [
        Checkbox(
          value: _termsAccepted,
          onChanged: (value) {
            setState(() {
              _termsAccepted = value ?? false;
            });
          },
          activeColor: const Color(0xFF4CAF50),
        ),
        const Expanded(
          child: Text(
            'I agree to Terms and Conditions',
            style: TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildSignupButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _handleSignup,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4CAF50),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 2,
        ),
        child: _isSubmitting
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Text(
                'Sign Up',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
      ),
    );
  }
}
