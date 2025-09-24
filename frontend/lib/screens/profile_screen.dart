import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../widgets/cracktech_bottom_navigation.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _schemaData;
  String? _error;
  int _selectedTabIndex = 2; // Profile tab is index 2

  @override
  void initState() {
    super.initState();
    _loadUISchema();
  }

  Future<void> _loadUISchema() async {
    try {
      debugPrint('🔄 PROFILE: Loading UI schema from backend...');

      final response = await http
          .get(
            Uri.parse('http://10.0.2.2:8000/api/ui/profile-screen'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('✅ PROFILE: Successfully loaded schema from backend');

        setState(() {
          _schemaData = data;
          _isLoading = false;
          _error = null;
        });
      } else {
        throw Exception('Failed to load schema: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('! PROFILE: Backend unavailable, using fallback: $e');
      setState(() {
        _isLoading = false;
        _error = e.toString();
        _schemaData = _getFallbackSchema();
      });
    }
  }

  Map<String, dynamic> _getFallbackSchema() {
    debugPrint('🔄 PROFILE: Using fallback schema');
    return {
      'type': 'screen',
      'title': 'Profile',
      'appbar': {
        'title': 'Profile',
        'backgroundColor': '#007C2F',
        'foregroundColor': '#FFFFFF',
        'showBackButton': false,
        'greeting': {
          'text': 'Hi, Jenny Doe',
          'style': {'fontSize': 18, 'fontWeight': 'bold', 'color': '#FFFFFF'},
        },
      },
      'body': [],
      'userData': {
        'name': 'Jenny Doe',
        'role': 'Sales Person',
        'email': 'jenny.doe@cracktech.com',
      },
    };
  }

  void _handleAction(String action, Map<String, dynamic>? data) {
    debugPrint('🎯 PROFILE: Handling action: $action');

    switch (action) {
      case 'onPersonalInfo':
        debugPrint('👤 PROFILE: Personal info tapped');
        Get.snackbar(
          'Personal Info',
          'Opening personal information...',
          backgroundColor: const Color(0xFF007C2F),
          colorText: Colors.white,
        );
        break;
      case 'onAttendance':
        debugPrint('📊 PROFILE: Attendance tapped');
        Get.snackbar(
          'Attendance',
          'Opening attendance records...',
          backgroundColor: const Color(0xFF007C2F),
          colorText: Colors.white,
        );
        break;
      case 'onKYCLog':
        debugPrint('🛡️ PROFILE: KYC Log tapped');
        Get.snackbar(
          'KYC Log',
          'Opening KYC verification log...',
          backgroundColor: const Color(0xFF007C2F),
          colorText: Colors.white,
        );
        break;
      case 'onHelpSupport':
        debugPrint('🆘 PROFILE: Help & Support tapped');
        Get.snackbar(
          'Help & Support',
          'Opening help and support...',
          backgroundColor: const Color(0xFF007C2F),
          colorText: Colors.white,
        );
        break;
      case 'onPrivacyPolicy':
        debugPrint('📄 PROFILE: Privacy policy tapped');
        Get.snackbar(
          'Privacy Policy',
          'Opening privacy policy...',
          backgroundColor: const Color(0xFF007C2F),
          colorText: Colors.white,
        );
        break;
      case 'onNotificationTap':
        debugPrint('📱 PROFILE: Notification tapped');
        Get.snackbar(
          'Notifications',
          'Opening notifications...',
          backgroundColor: const Color(0xFF007C2F),
          colorText: Colors.white,
        );
        break;
      default:
        debugPrint('❓ PROFILE: Unknown action: $action');
    }
  }

  void _onBottomNavTapped(int index) {
    setState(() {
      _selectedTabIndex = index;
    });
    debugPrint('🔄 PROFILE: Bottom nav tab $index selected');

    switch (index) {
      case 0:
        debugPrint('🔄 PROFILE: Navigate to Dashboard');
        Get.back();
        break;
      case 1:
        debugPrint('🔄 PROFILE: Navigate to More');
        // Stay on current screen or navigate to more
        break;
      case 2:
        debugPrint('🔄 PROFILE: Stay on Profile screen');
        break;
    }
  }

  Widget _buildStatusCard({
    required String backgroundColor,
    required String borderColor,
    required String icon,
    required String iconColor,
    required String title,
    required String titleColor,
    required String time,
    required String timeColor,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Color(int.parse(backgroundColor.replaceFirst('#', '0xFF'))),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Color(int.parse(borderColor.replaceFirst('#', '0xFF'))),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon == 'login' ? Icons.login : Icons.logout,
                  color: Color(int.parse(iconColor.replaceFirst('#', '0xFF'))),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    color: Color(
                      int.parse(titleColor.replaceFirst('#', '0xFF')),
                    ),
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              time,
              style: TextStyle(
                color: Color(int.parse(timeColor.replaceFirst('#', '0xFF'))),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required String icon,
    required String iconColor,
    required String title,
    required String action,
    required bool showArrow,
  }) {
    IconData iconData;
    switch (icon) {
      case 'info':
        iconData = Icons.info_outline;
        break;
      case 'assignment':
        iconData = Icons.assignment_outlined;
        break;
      case 'verified_user':
        iconData = Icons.verified_user_outlined;
        break;
      case 'support_agent':
        iconData = Icons.support_agent_outlined;
        break;
      case 'description':
        iconData = Icons.description_outlined;
        break;
      default:
        iconData = Icons.help_outline;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        elevation: 1,
        child: InkWell(
          onTap: () => _handleAction(action, null),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Icon(
                  iconData,
                  color: Color(int.parse(iconColor.replaceFirst('#', '0xFF'))),
                  size: 24,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.black87,
                    ),
                  ),
                ),
                if (showArrow)
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.grey[400],
                    size: 16,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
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
          title: const Text('Profile'),
          backgroundColor: const Color(0xFF007C2F),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Failed to load profile'),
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

    final appbarData = _schemaData?['appbar'] ?? {};
    final bodyData = _schemaData?['body'] ?? [];
    final greeting = appbarData['greeting'] ?? {};

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              greeting['text'] ?? 'Hi, User',
              style: TextStyle(
                fontSize: (greeting['style']?['fontSize'] ?? 18).toDouble(),
                fontWeight: FontWeight.bold,
                color: Color(
                  int.parse(
                    greeting['style']?['color']?.replaceFirst('#', '0xFF') ??
                        '0xFFFFFFFF',
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: () => _handleAction('onNotificationTap', null),
              icon: Stack(
                children: [
                  const Icon(Icons.notifications_outlined, color: Colors.white),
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
        backgroundColor: Color(
          int.parse(
            appbarData['backgroundColor']?.replaceFirst('#', '0xFF') ??
                '0xFF007C2F',
          ),
        ),
        foregroundColor: Color(
          int.parse(
            appbarData['foregroundColor']?.replaceFirst('#', '0xFF') ??
                '0xFFFFFFFF',
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Status Section
            if (bodyData.isNotEmpty && bodyData[0]['type'] == 'status_section')
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    if (bodyData[0]['children']?[0]?['children'] != null)
                      for (var statusCard
                          in bodyData[0]['children'][0]['children'])
                        _buildStatusCard(
                          backgroundColor:
                              statusCard['backgroundColor'] ?? '#E8F5E8',
                          borderColor: statusCard['borderColor'] ?? '#4CAF50',
                          icon: statusCard['icon'] ?? 'login',
                          iconColor: statusCard['iconColor'] ?? '#4CAF50',
                          title: statusCard['title'] ?? 'Status',
                          titleColor: statusCard['titleColor'] ?? '#4CAF50',
                          time: statusCard['time'] ?? '00:00',
                          timeColor: statusCard['timeColor'] ?? '#A5D6A7',
                        ),
                  ],
                ),
              ),

            // Menu Section
            if (bodyData.length > 1 && bodyData[1]['type'] == 'menu_section')
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  children: [
                    if (bodyData[1]['children'] != null)
                      for (var menuItem in bodyData[1]['children'])
                        _buildMenuItem(
                          icon: menuItem['icon'] ?? 'help_outline',
                          iconColor: menuItem['iconColor'] ?? '#007C2F',
                          title: menuItem['title'] ?? 'Menu Item',
                          action: menuItem['action'] ?? 'onDefault',
                          showArrow: menuItem['showArrow'] ?? true,
                        ),
                  ],
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: CrackTechBottomNavigation(
        selectedIndex: _selectedTabIndex,
        onTabSelected: _onBottomNavTapped,
        showMoreExpansion: false,
      ),
    );
  }
}
