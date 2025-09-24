import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class LoginScreen extends StatefulWidget {
  final String roleName;
  final int roleId;

  const LoginScreen({
    super.key,
    required this.roleName,
    required this.roleId,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = true;
  bool _isSubmitting = false;
  Map<String, dynamic>? _uiSchema;
  String? _error;
  
  final TextEditingController _phoneController = TextEditingController();
  String _countryCode = '+91';
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _loadUISchema();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadUISchema() async {
    try {
      debugPrint('🔄 LOGIN: Loading UI schema for ${widget.roleName}...');

      String endpoint;
      switch (widget.roleId) {
        case 1:
          endpoint = 'field_login';
          break;
        case 2:
          endpoint = 'delivery_login';
          break;
        case 3:
          endpoint = 'sales_login';
          break;
        default:
          endpoint = 'field_login';
      }

      final response = await http
          .get(
            Uri.parse('http://10.0.2.2:8000/api/ui/$endpoint'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('✅ LOGIN: Successfully loaded schema from backend');
        setState(() {
          _uiSchema = data;
          _isLoading = false;
        });
        return;
      }
    } catch (e) {
      debugPrint('⚠️ LOGIN: Backend unavailable, using fallback: $e');
    }

    // Fallback to local schema
    debugPrint('🔄 LOGIN: Using fallback schema');
    setState(() {
      _uiSchema = _getFallbackSchema();
      _isLoading = false;
    });
  }

  Map<String, dynamic> _getFallbackSchema() {
    return {
      "type": "screen",
      "title": "Welcome Back!",
      "role_name": widget.roleName,
      "role_id": widget.roleId,
    };
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      debugPrint('🔄 LOGIN: Attempting login for ${widget.roleName}...');

      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/auth/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'country_code': _countryCode,
          'phone_number': _phoneController.text.trim(),
          'role_id': widget.roleId,
        }),
      ).timeout(const Duration(seconds: 10));

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        // User exists, navigate to OTP verification
        debugPrint('✅ LOGIN: User exists, navigating to OTP verification');
        Get.toNamed('/otp_verification', parameters: {
          'otp_token': data['otp_token'],
          'role_id': widget.roleId.toString(),
          'role_name': widget.roleName,
          'phone_number': '${_countryCode}${_phoneController.text.trim()}',
        });
      } else {
        // User doesn't exist, show message and navigate to signup
        debugPrint('⚠️ LOGIN: User not found, redirecting to signup');
        Get.snackbar(
          'Account Not Found',
          data['message'] ?? 'You have to sign up first',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
        
        // Navigate to signup after a short delay
        Future.delayed(const Duration(seconds: 2), () {
          _navigateToSignup();
        });
      }
    } catch (e) {
      debugPrint('❌ LOGIN: Error during login: $e');
      Get.snackbar(
        'Login Error',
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

  void _navigateToSignup() {
    String signupRoute;
    switch (widget.roleId) {
      case 1:
        signupRoute = '/field_signup';
        break;
      case 2:
        signupRoute = '/delivery_signup';
        break;
      case 3:
        signupRoute = '/sales_signup';
        break;
      default:
        signupRoute = '/field_signup';
    }

    Get.toNamed(signupRoute, parameters: {
      'role_id': widget.roleId.toString(),
      'role_name': widget.roleName,
      'phone_number': _phoneController.text.trim(),
      'country_code': _countryCode,
    });
  }

  String? _validatePhoneNumber(String? value) {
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
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Color(0xFF4CAF50)),
                    SizedBox(height: 16),
                    Text('Loading login form...'),
                  ],
                ),
              )
            : _buildLoginForm(),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            
            // Welcome Back title
            const Text(
              'Welcome Back!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Role name
            Text(
              widget.roleName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Color(0xFF4CAF50),
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Country code and phone number
            Row(
              children: [
                // Country code dropdown
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _countryCode,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // Phone number field
                Expanded(
                  child: TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: _validatePhoneNumber,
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
            
            const SizedBox(height: 40),
            
            // Login button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _handleLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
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
                        'Login',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
            
            const Spacer(),
            
            // Sign up link
            Center(
              child: GestureDetector(
                onTap: _navigateToSignup,
                child: RichText(
                  text: const TextSpan(
                    text: "Don't have account? ",
                    style: TextStyle(color: Colors.black, fontSize: 14),
                    children: [
                      TextSpan(
                        text: 'Sign Up',
                        style: TextStyle(
                          color: Color(0xFF4CAF50),
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
