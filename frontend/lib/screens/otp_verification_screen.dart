import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

class OTPVerificationScreen extends StatefulWidget {
  const OTPVerificationScreen({super.key});

  @override
  State<OTPVerificationScreen> createState() => _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends State<OTPVerificationScreen> {
  bool _isLoading = true;
  bool _isVerifying = false;
  Map<String, dynamic>? _uiSchema;
  String? _error;
  
  final List<TextEditingController> _otpControllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  
  Timer? _timer;
  int _remainingSeconds = 90;
  bool _canResend = false;
  
  String? _otpToken;
  String? _roleName;
  int? _roleId;
  String? _phoneNumber;

  @override
  void initState() {
    super.initState();
    _getParameters();
    _loadUISchema();
    _startTimer();
  }

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    _timer?.cancel();
    super.dispose();
  }

  void _getParameters() {
    _otpToken = Get.parameters['otp_token'];
    _roleName = Get.parameters['role_name'];
    _roleId = int.tryParse(Get.parameters['role_id'] ?? '1');
    _phoneNumber = Get.parameters['phone_number'];
    
    debugPrint('🔄 OTP: Parameters - Token: $_otpToken, Role: $_roleName, Phone: $_phoneNumber');
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _canResend = true;
          timer.cancel();
        }
      });
    });
  }

  Future<void> _loadUISchema() async {
    try {
      debugPrint('🔄 OTP: Loading UI schema...');

      final response = await http
          .get(
            Uri.parse('http://10.0.2.2:8000/api/ui/otp_verification'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('✅ OTP: Successfully loaded schema from backend');
        setState(() {
          _uiSchema = data;
          _isLoading = false;
        });
        return;
      }
    } catch (e) {
      debugPrint('⚠️ OTP: Backend unavailable, using fallback: $e');
    }

    // Fallback to local schema
    debugPrint('🔄 OTP: Using fallback schema');
    setState(() {
      _uiSchema = _getFallbackSchema();
      _isLoading = false;
    });
  }

  Map<String, dynamic> _getFallbackSchema() {
    return {
      "type": "screen",
      "title": "Verifying your number",
      "subtitle": "Enter the 6-digit code sent to your phone",
    };
  }

  Future<void> _verifyOTP() async {
    String otp = _otpControllers.map((controller) => controller.text).join();
    
    if (otp.length != 6) {
      Get.snackbar(
        'Invalid OTP',
        'Please enter all 6 digits',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    setState(() {
      _isVerifying = true;
    });

    try {
      debugPrint('🔄 OTP: Verifying OTP...');

      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/auth/verify-otp'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'otp_token': _otpToken,
          'otp': otp,
        }),
      ).timeout(const Duration(seconds: 10));

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        debugPrint('✅ OTP: Verification successful');
        Get.snackbar(
          'Success',
          'OTP verified successfully!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        
        // Navigate to role-based location screen (Coming Soon)
        Get.offAllNamed('/location', parameters: {
          'role_id': _roleId.toString(),
          'role_name': _roleName ?? '',
        });
      } else {
        debugPrint('❌ OTP: Verification failed');
        Get.snackbar(
          'Verification Failed',
          data['error'] ?? 'Invalid OTP. Please try again.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        _clearOTP();
      }
    } catch (e) {
      debugPrint('❌ OTP: Error during verification: $e');
      Get.snackbar(
        'Verification Error',
        'Failed to verify OTP. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isVerifying = false;
      });
    }
  }

  Future<void> _resendOTP() async {
    if (!_canResend) return;

    try {
      debugPrint('🔄 OTP: Resending OTP...');

      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/auth/resend-otp'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'otp_token': _otpToken,
        }),
      ).timeout(const Duration(seconds: 10));

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        debugPrint('✅ OTP: OTP resent successfully');
        Get.snackbar(
          'OTP Resent',
          'A new OTP has been sent to your phone',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        
        // Reset timer
        setState(() {
          _remainingSeconds = 90;
          _canResend = false;
        });
        _startTimer();
        _clearOTP();
      } else {
        Get.snackbar(
          'Resend Failed',
          data['error'] ?? 'Failed to resend OTP',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('❌ OTP: Error during resend: $e');
      Get.snackbar(
        'Resend Error',
        'Failed to resend OTP. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _clearOTP() {
    for (var controller in _otpControllers) {
      controller.clear();
    }
    _focusNodes[0].requestFocus();
  }

  void _onOTPChanged(String value, int index) {
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    
    // Auto-verify when all 6 digits are entered
    String otp = _otpControllers.map((controller) => controller.text).join();
    if (otp.length == 6) {
      _verifyOTP();
    }
  }

  Widget _buildOTPField(int index) {
    return Container(
      width: 50,
      height: 60,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: TextFormField(
        controller: _otpControllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        decoration: InputDecoration(
          counterText: '',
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
            borderSide: const BorderSide(color: Color(0xFF4CAF50), width: 2),
          ),
        ),
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        onChanged: (value) => _onOTPChanged(value, index),
      ),
    );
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
                    Text('Loading verification form...'),
                  ],
                ),
              )
            : _buildOTPForm(),
      ),
    );
  }

  Widget _buildOTPForm() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          
          // Title
          const Text(
            'Verifying your number',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 16),
          
          // Subtitle
          Text(
            'Enter the 6-digit code sent to\n$_phoneNumber',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 40),
          
          // OTP input fields
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(6, (index) => _buildOTPField(index)),
          ),
          
          const SizedBox(height: 40),
          
          // Verify button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isVerifying ? null : _verifyOTP,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 2,
              ),
              child: _isVerifying
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Verify',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Resend link
          Center(
            child: _canResend
                ? GestureDetector(
                    onTap: _resendOTP,
                    child: const Text(
                      'Resend code',
                      style: TextStyle(
                        color: Color(0xFF4CAF50),
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  )
                : Text(
                    'Resend code in ${_remainingSeconds}s',
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
