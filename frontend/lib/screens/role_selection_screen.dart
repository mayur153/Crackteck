import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _uiSchema;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUISchema();
  }

  Future<void> _loadUISchema() async {
    try {
      debugPrint('🔄 ROLE_SELECTION: Loading UI schema from backend...');

      // Try to load from backend first
      final response = await http
          .get(
            Uri.parse('http://10.0.2.2:8000/api/ui/role_selection'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('✅ ROLE_SELECTION: Successfully loaded schema from backend');
        debugPrint('📋 ROLE_SELECTION: Schema data: $data');
        debugPrint(
          '📋 ROLE_SELECTION: Roles count: ${(data['roles'] as List?)?.length ?? 0}',
        );
        setState(() {
          _uiSchema = data;
          _isLoading = false;
        });
        return;
      }
    } catch (e) {
      debugPrint('⚠️ ROLE_SELECTION: Backend unavailable, using fallback: $e');
    }

    // Fallback to local schema
    debugPrint('🔄 ROLE_SELECTION: Using fallback schema');
    setState(() {
      _uiSchema = _getFallbackSchema();
      _isLoading = false;
    });
  }

  Map<String, dynamic> _getFallbackSchema() {
    return {
      "type": "screen",
      "title": "Select your Service role",
      "subtitle": "Choose your role to continue with the app",
      "roles": [
        {
          "id": "field_executive",
          "role_id": 1,
          "name": "Field Executive",
          "description": "Manage field operations and customer visits",
          "icon": "work",
          "color": "#4CAF50",
        },
        {
          "id": "delivery_man",
          "role_id": 2,
          "name": "Delivery Man",
          "description": "Handle product deliveries and logistics",
          "icon": "local_shipping",
          "color": "#4CAF50",
        },
        {
          "id": "sales_person",
          "role_id": 3,
          "name": "Sales Person",
          "description": "Drive sales and customer relationships",
          "icon": "trending_up",
          "color": "#4CAF50",
        },
      ],
    };
  }

  void _handleRoleSelection(String roleId, int roleIdNum, String roleName) {
    debugPrint('🎯 ROLE_SELECTION: Role selected: $roleId (ID: $roleIdNum)');

    // Navigate to appropriate login screen with role parameters
    switch (roleId) {
      case 'field_executive':
        Get.toNamed(
          '/field_login',
          parameters: {'role_id': roleIdNum.toString(), 'role_name': roleName},
        );
        break;
      case 'delivery_man':
        Get.toNamed(
          '/delivery_login',
          parameters: {'role_id': roleIdNum.toString(), 'role_name': roleName},
        );
        break;
      case 'sales_person':
        Get.toNamed(
          '/sales_login',
          parameters: {'role_id': roleIdNum.toString(), 'role_name': roleName},
        );
        break;
      default:
        Get.snackbar(
          'Error',
          'Unknown role selected',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
    }
  }

  Widget _buildRoleButton(Map<String, dynamic> role) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: ElevatedButton(
        onPressed: () => _handleRoleSelection(
          role['id'],
          role['role_id'] ?? 1,
          role['name'],
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4CAF50),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 2,
        ),
        child: Row(
          children: [
            Icon(_getIconData(role['icon']), size: 24, color: Colors.white),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                role['name'],
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white),
          ],
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'work':
        return Icons.work_outline;
      case 'local_shipping':
        return Icons.local_shipping_outlined;
      case 'trending_up':
        return Icons.trending_up;
      default:
        return Icons.person_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Color(0xFF4CAF50)),
                    SizedBox(height: 16),
                    Text('Loading roles...'),
                  ],
                ),
              )
            : _error != null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error: $_error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _isLoading = true;
                          _error = null;
                        });
                        _loadUISchema();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            : _buildRoleSelectionUI(),
      ),
    );
  }

  Widget _buildRoleSelectionUI() {
    final schema = _uiSchema!;
    final roles = schema['roles'] as List? ?? [];

    return Column(
      children: [
        // Header section
        Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                schema['title'] ?? 'Select your Service role',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                schema['subtitle'] ??
                    'Choose your role to continue with the app',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),

        // Roles section
        Expanded(
          child: Column(
            children: [
              const SizedBox(height: 20),
              ...roles.map((role) => _buildRoleButton(role)),
            ],
          ),
        ),
      ],
    );
  }
}
