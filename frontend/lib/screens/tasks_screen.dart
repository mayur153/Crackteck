import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../widgets/cracktech_bottom_navigation.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _schemaData;
  String? _error;
  int _selectedTabIndex = 0; // For bottom navigation

  @override
  void initState() {
    super.initState();
    _loadUISchema();
  }

  Future<void> _loadUISchema() async {
    try {
      debugPrint('🔄 TASKS: Loading UI schema from backend...');

      final response = await http
          .get(
            Uri.parse('http://10.0.2.2:8000/api/ui/tasks-screen'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('✅ TASKS: Successfully loaded schema from backend');
        debugPrint('📋 TASKS: Schema data: $data');
        setState(() {
          _schemaData = data;
          _isLoading = false;
        });
        return;
      }
    } catch (e) {
      debugPrint('! TASKS: Backend unavailable, using fallback: $e');
    }

    // Fallback schema
    debugPrint('🔄 TASKS: Using fallback schema');
    setState(() {
      _schemaData = _getFallbackSchema();
      _isLoading = false;
    });
  }

  Map<String, dynamic> _getFallbackSchema() {
    return {
      'type': 'screen',
      'title': 'Task',
      'appbar': {
        'title': 'Task',
        'backgroundColor': '#007C2F',
        'foregroundColor': '#FFFFFF',
        'showBackButton': true,
        'actions': [
          {'type': 'calendar', 'action': 'onCalendarTap'},
          {'type': 'notification_bell', 'action': 'onNotificationTap'},
        ],
      },
      'body': {
        'type': 'scroll_view',
        'padding': {'all': 16},
        'children': [
          {
            'type': 'calendar_header',
            'month': 'January',
            'weekDays': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
            'dates': [1, 2, 3, 4, 5, 6, 7],
            'selectedDate': 2,
          },
          {
            'type': 'task_list',
            'tasks': [
              {
                'id': 'T001',
                'time': '9:30 Am',
                'type': 'Meeting',
                'leadId': 'L-001',
                'meetingId': 'M-001',
                'number': '+91 **** ** ****',
                'location': 'ABC Corp HQ',
                'status': 'pending',
                'action': 'onTaskTap',
              },
              {
                'id': 'T002',
                'time': '10:00 Am',
                'type': 'Follow Up',
                'leadId': 'L-001',
                'meetingId': 'M-001',
                'number': '+91 **** ** ****',
                'location': 'ABC Corp HQ',
                'status': 'pending',
                'action': 'onTaskTap',
              },
              {
                'id': 'T003',
                'time': '10:30 Am',
                'type': 'Follow Up',
                'leadId': 'L-001',
                'meetingId': 'M-001',
                'number': '+91 **** ** ****',
                'location': 'ABC Corp HQ',
                'status': 'pending',
                'action': 'onTaskTap',
              },
              {
                'id': 'T004',
                'time': '10:30 Am',
                'type': 'Meeting',
                'leadId': 'L-001',
                'meetingId': 'M-001',
                'number': '+91 **** ** ****',
                'location': 'ABC Corp HQ',
                'status': 'pending',
                'action': 'onTaskTap',
              },
              {
                'id': 'T005',
                'time': '12:30 Pm',
                'type': 'Follow Up',
                'leadId': 'L-001',
                'meetingId': 'M-001',
                'number': '+91 **** ** ****',
                'location': 'ABC Corp HQ',
                'status': 'pending',
                'action': 'onTaskTap',
              },
              {
                'id': 'T006',
                'time': '3:30 Pm',
                'type': 'Meeting',
                'leadId': 'L-001',
                'meetingId': 'M-001',
                'number': '+91 **** ** ****',
                'location': 'ABC Corp HQ',
                'status': 'pending',
                'action': 'onTaskTap',
              },
              {
                'id': 'T007',
                'time': '4:30 Pm',
                'type': 'Follow Up',
                'leadId': 'L-001',
                'meetingId': 'M-001',
                'number': '+91 **** ** ****',
                'location': 'ABC Corp HQ',
                'status': 'pending',
                'action': 'onTaskTap',
              },
              {
                'id': 'T008',
                'time': '6:00 Pm',
                'type': 'Meeting',
                'leadId': 'L-001',
                'meetingId': 'M-001',
                'number': '+91 **** ** ****',
                'location': 'ABC Corp HQ',
                'status': 'pending',
                'action': 'onTaskTap',
              },
            ],
          },
        ],
      },
      'bottomNavigation': {
        'items': [
          {'icon': 'home', 'label': 'Home', 'action': 'onHomeTap'},
          {'icon': 'more', 'label': 'More', 'action': 'onMoreTap'},
          {'icon': 'profile', 'label': 'Profile', 'action': 'onProfileTap'},
        ],
      },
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
          title: const Text('Task'),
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
      bottomNavigationBar: CrackTechBottomNavigation(
        selectedIndex: _selectedTabIndex,
        onTabSelected: _onBottomNavTapped,
        showMoreExpansion: true, // Enable expansion for consistent behavior
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(Map<String, dynamic> appbarData) {
    final title = appbarData['title'] as String;
    final backgroundColor = Color(
      int.parse(
        appbarData['backgroundColor'].toString().replaceAll('#', '0xFF'),
      ),
    );
    final foregroundColor = Color(
      int.parse(
        appbarData['foregroundColor'].toString().replaceAll('#', '0xFF'),
      ),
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
      actions: _buildAppBarActions(
        appbarData['actions'] as List<dynamic>? ?? [],
      ),
    );
  }

  List<Widget> _buildAppBarActions(List<dynamic> actions) {
    return actions.map<Widget>((actionData) {
      final actionMap = actionData as Map<String, dynamic>;
      final type = actionMap['type'] as String;

      switch (type) {
        case 'calendar':
          return IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _handleAction(actionMap['action'] as String?),
          );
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
      case 'calendar_header':
        return _buildCalendarHeader(componentData);
      case 'task_list':
        return _buildTaskList(componentData);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildCalendarHeader(Map<String, dynamic> calendarData) {
    final month = calendarData['month'] as String;
    final weekDays = calendarData['weekDays'] as List<dynamic>;
    final dates = calendarData['dates'] as List<dynamic>;
    final selectedDate = calendarData['selectedDate'] as int;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          // Month header
          Row(
            children: [
              Text(
                month,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.help_outline),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Week days
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekDays.map<Widget>((day) {
              return Text(
                day.toString(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF666666),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          // Dates
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: dates.map<Widget>((date) {
              final isSelected = date == selectedDate;
              return Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF007C2F)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    date.toString(),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF1A1A1A),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList(Map<String, dynamic> listData) {
    final tasks = listData['tasks'] as List<dynamic>;

    return Column(
      children: tasks.map<Widget>((taskData) {
        return _buildTaskCard(taskData as Map<String, dynamic>);
      }).toList(),
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> taskData) {
    final time = taskData['time'] as String;
    final type = taskData['type'] as String;
    final leadId = taskData['leadId'] as String;
    final meetingId = taskData['meetingId'] as String;
    final number = taskData['number'] as String;
    final location = taskData['location'] as String;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        children: [
          // Time
          Container(
            width: 60,
            child: Text(
              time,
              style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
            ),
          ),
          const SizedBox(width: 16),
          // Task details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF007C2F),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        type,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF007C2F),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'View',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildTaskDetailRow('Lead ID', leadId),
                _buildTaskDetailRow('Meeting ID', meetingId),
                _buildTaskDetailRow('Number', number),
                _buildTaskDetailRow('Location', location),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 9, color: Color(0xFF666666)),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 9,
                color: Color(0xFF1A1A1A),
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _onBottomNavTapped(int index) {
    setState(() {
      _selectedTabIndex = index;
    });

    debugPrint('🔄 TASKS: Bottom nav tab $index selected');

    // Handle navigation based on selected tab
    switch (index) {
      case 0:
        // Home - navigate back to dashboard
        Get.back();
        break;
      case 1:
        // More - handled by expansion in shared widget
        break;
      case 2:
        // Profile - navigate to profile screen
        debugPrint('🔄 TASKS: Navigate to Profile');
        break;
    }
  }

  void _handleAction(String? action) {
    if (action == null) return;

    debugPrint('🎯 TASKS: Handling action: $action');

    switch (action) {
      case 'onCalendarTap':
        debugPrint('📅 TASKS: Calendar tapped');
        // TODO: Handle calendar action
        break;
      case 'onNotificationTap':
        debugPrint('📱 TASKS: Notification tapped');
        Get.toNamed('/notification');
        break;
      case 'onTaskTap':
        debugPrint('📝 TASKS: Task tapped');
        // TODO: Show task detail modal
        break;
      case 'onHomeTap':
        debugPrint('🏠 TASKS: Home tapped');
        Get.back();
        break;
      case 'onMoreTap':
        debugPrint('➕ TASKS: More tapped');
        // TODO: Handle more action
        break;
      case 'onProfileTap':
        debugPrint('👤 TASKS: Profile tapped');
        // TODO: Navigate to profile
        break;
      default:
        debugPrint('⚠️ TASKS: Unknown action: $action');
    }
  }
}
