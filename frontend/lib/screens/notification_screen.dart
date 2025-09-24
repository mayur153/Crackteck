import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _schemaData;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUISchema();
  }

  Future<void> _loadUISchema() async {
    try {
      debugPrint('🔄 NOTIFICATION: Loading UI schema from backend...');

      final response = await http
          .get(
            Uri.parse('http://10.0.2.2:8000/api/ui/notification-screen'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('✅ NOTIFICATION: Successfully loaded schema from backend');
        debugPrint('📋 NOTIFICATION: Schema data: $data');
        setState(() {
          _schemaData = data;
          _isLoading = false;
        });
        return;
      }
    } catch (e) {
      debugPrint('! NOTIFICATION: Backend unavailable, using fallback: $e');
    }

    // Fallback schema
    debugPrint('🔄 NOTIFICATION: Using fallback schema');
    setState(() {
      _schemaData = _getFallbackSchema();
      _isLoading = false;
    });
  }

  Map<String, dynamic> _getFallbackSchema() {
    return {
      'type': 'screen',
      'title': 'Notification',
      'appbar': {
        'title': 'Notification',
        'backgroundColor': '#007C2F',
        'foregroundColor': '#FFFFFF',
        'showBackButton': true,
        'actions': [
          {
            'type': 'notification_bell',
            'action': 'onNotificationSettings'
          }
        ]
      },
      'body': {
        'type': 'scroll_view',
        'padding': {'all': 16},
        'children': [
          {
            'type': 'notification_list',
            'notifications': [
              {
                'id': 'N001',
                'title': 'New Call',
                'message': 'How did we do? Let us know by rating your recent order and sharing your feedback.',
                'timestamp': '15 minutes ago',
                'isUnread': true,
                'action': 'onNotificationTap'
              },
              {
                'id': 'N002',
                'title': 'Service Rating',
                'message': 'How did we do? Let us know by rating your recent order and sharing your feedback.',
                'timestamp': '1 day ago',
                'isUnread': false,
                'action': 'onNotificationTap'
              },
              {
                'id': 'N003',
                'title': 'Hungry? Try Our New Pizza Specials!',
                'message': 'Check out the latest additions to our menu and satisfy your cravings!',
                'timestamp': '2 days ago',
                'isUnread': false,
                'action': 'onNotificationTap'
              },
              {
                'id': 'N004',
                'title': 'Don\'t Miss Out: Special Offer Just for You!',
                'message': 'Get 10% off your next order with code SAVE10. Limited time only!',
                'timestamp': '2hours ago',
                'isUnread': false,
                'action': 'onNotificationTap'
              }
            ]
          }
        ]
      }
    };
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
          title: const Text('Notification'),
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
        ),
      );
    }

    return _buildScreen();
  }

  Widget _buildScreen() {
    final appbarData = _schemaData!['appbar'] as Map<String, dynamic>;
    final bodyData = _schemaData!['body'] as Map<String, dynamic>;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: _buildAppBar(appbarData),
      body: _buildBody(bodyData),
    );
  }

  PreferredSizeWidget _buildAppBar(Map<String, dynamic> appbarData) {
    final title = appbarData['title'] as String;
    final backgroundColor = Color(
      int.parse(appbarData['backgroundColor'].toString().replaceAll('#', '0xFF')),
    );
    final foregroundColor = Color(
      int.parse(appbarData['foregroundColor'].toString().replaceAll('#', '0xFF')),
    );
    final showBackButton = appbarData['showBackButton'] as bool? ?? true;

    return AppBar(
      title: Text(title),
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      leading: showBackButton
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Get.back(),
            )
          : null,
      actions: _buildAppBarActions(appbarData['actions'] as List<dynamic>? ?? []),
    );
  }

  List<Widget> _buildAppBarActions(List<dynamic> actions) {
    return actions.map<Widget>((actionData) {
      final actionMap = actionData as Map<String, dynamic>;
      final type = actionMap['type'] as String;

      switch (type) {
        case 'notification_bell':
          return IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => _handleAction(actionMap['action'] as String?),
          );
        default:
          return const SizedBox.shrink();
      }
    }).toList();
  }

  Widget _buildBody(Map<String, dynamic> bodyData) {
    final type = bodyData['type'] as String;
    final padding = bodyData['padding'] as Map<String, dynamic>?;
    final children = bodyData['children'] as List<dynamic>;

    Widget content = Column(
      children: children.map<Widget>((childData) {
        return _buildComponent(childData as Map<String, dynamic>);
      }).toList(),
    );

    if (type == 'scroll_view') {
      content = SingleChildScrollView(child: content);
    }

    if (padding != null) {
      final allPadding = padding['all'] as int? ?? 0;
      content = Padding(
        padding: EdgeInsets.all(allPadding.toDouble()),
        child: content,
      );
    }

    return content;
  }

  Widget _buildComponent(Map<String, dynamic> componentData) {
    final type = componentData['type'] as String;

    switch (type) {
      case 'notification_list':
        return _buildNotificationList(componentData);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildNotificationList(Map<String, dynamic> listData) {
    final notifications = listData['notifications'] as List<dynamic>;

    return Column(
      children: notifications.map<Widget>((notificationData) {
        return _buildNotificationCard(notificationData as Map<String, dynamic>);
      }).toList(),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notificationData) {
    final title = notificationData['title'] as String;
    final message = notificationData['message'] as String;
    final timestamp = notificationData['timestamp'] as String;
    final isUnread = notificationData['isUnread'] as bool;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                    if (isUnread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF666666),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  timestamp,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF999999),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleAction(String? action) {
    if (action == null) return;

    debugPrint('🎯 NOTIFICATION: Handling action: $action');

    switch (action) {
      case 'onNotificationSettings':
        debugPrint('⚙️ NOTIFICATION: Settings tapped');
        // TODO: Navigate to notification settings
        break;
      case 'onNotificationTap':
        debugPrint('📱 NOTIFICATION: Notification item tapped');
        // TODO: Handle notification item tap
        break;
      default:
        debugPrint('⚠️ NOTIFICATION: Unknown action: $action');
    }
  }
}
