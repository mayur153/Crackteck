import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'screens/role_selection_screen.dart';
import 'screens/login_screen.dart';
import 'screens/otp_verification_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/location_screen.dart';
import 'screens/field_executive/field_executive_dashboard_screen.dart';
import 'screens/delivery_person/delivery_person_dashboard_screen.dart';
import 'screens/sales_person/sales_person_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  debugPrint('🔧 Starting CrackTech - Role-Based Authentication System...');

  runApp(const CrackTechApp());
}

class CrackTechApp extends StatelessWidget {
  const CrackTechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'CrackTech - Role-Based Authentication',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF218221)),
        useMaterial3: true,
      ),
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => const RoleSelectionScreen()),

        // Login screens
        GetPage(
          name: '/field_login',
          page: () => const LoginScreen(roleName: 'Field Executive', roleId: 1),
        ),
        GetPage(
          name: '/delivery_login',
          page: () => const LoginScreen(roleName: 'Delivery Person', roleId: 2),
        ),
        GetPage(
          name: '/sales_login',
          page: () => const LoginScreen(roleName: 'Sales Person', roleId: 3),
        ),

        // Signup screens
        GetPage(
          name: '/field_signup',
          page: () =>
              const SignupScreen(roleName: 'Field Executive', roleId: 1),
        ),
        GetPage(
          name: '/delivery_signup',
          page: () =>
              const SignupScreen(roleName: 'Delivery Person', roleId: 2),
        ),
        GetPage(
          name: '/sales_signup',
          page: () => const SignupScreen(roleName: 'Sales Person', roleId: 3),
        ),

        // OTP verification
        GetPage(
          name: '/otp_verification',
          page: () => const OTPVerificationScreen(),
        ),

        // Location screen
        GetPage(name: '/location', page: () => const LocationScreen()),

        // Dashboard screens
        GetPage(
          name: '/field_executive/dashboard',
          page: () => const FieldExecutiveDashboardScreen(),
        ),
        GetPage(
          name: '/delivery_person/dashboard',
          page: () => const DeliveryPersonDashboardScreen(),
        ),
        GetPage(
          name: '/sales_person/dashboard',
          page: () => const SalesPersonDashboardScreen(),
        ),
      ],
    );
  }
}
