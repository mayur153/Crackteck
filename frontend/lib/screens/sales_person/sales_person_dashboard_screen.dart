import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../notification_screen.dart';
import '../tasks_screen.dart';
import '../sales_overview_screen.dart';
import '../../widgets/task_detail_modal.dart';
import '../../widgets/cracktech_bottom_navigation.dart';

class SalesPersonDashboardScreen extends StatefulWidget {
  const SalesPersonDashboardScreen({super.key});

  @override
  State<SalesPersonDashboardScreen> createState() =>
      _SalesPersonDashboardScreenState();
}

class _SalesPersonDashboardScreenState
    extends State<SalesPersonDashboardScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _schemaData;
  String? _error;

  // Bottom Navigation State
  int _selectedTabIndex = 0; // 0: Home, 1: More, 2: Profile

  // Sales Overview State
  String _selectedFilter = 'Today';
  final List<String> _filterOptions = ['Today', 'Weekly', 'Monthly', 'Yearly'];

  @override
  void initState() {
    super.initState();
    _loadUISchema();
  }

  Future<void> _loadUISchema() async {
    try {
      debugPrint('🔄 SALES_DASHBOARD: Loading UI schema from backend...');

      // Try to load from backend first
      final response = await http
          .get(
            Uri.parse('http://10.0.2.2:8000/api/ui/sales-person-dashboard'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint(
          '✅ SALES_DASHBOARD: Successfully loaded schema from backend',
        );
        debugPrint('📋 SALES_DASHBOARD: Schema data: $data');
        setState(() {
          _schemaData = data;
          _isLoading = false;
          _error = null;
        });
        return;
      }
    } catch (e) {
      debugPrint('⚠️ SALES_DASHBOARD: Backend unavailable, using fallback: $e');
    }

    // Fallback schema for offline/error scenarios
    debugPrint('🔄 SALES_DASHBOARD: Using fallback schema');
    setState(() {
      _schemaData = _getFallbackSchema();
      _isLoading = false;
      _error = 'Backend unavailable - using offline mode';
    });
  }

  Map<String, dynamic> _getFallbackSchema() {
    return {
      'type': 'screen',
      'title': 'Sales Person Dashboard',
      'role_id': 3,
      'appbar': {
        'title': 'CRACKTECH',
        'backgroundColor': '#007C2F',
        'foregroundColor': '#FFFFFF',
        'actions': [
          {
            'type': 'notification_bell',
            'hasUnread': true,
            'count': 3,
            'action': 'onNotificationTap',
          },
          {'type': 'logout', 'icon': 'logout', 'action': 'onLogout'},
        ],
      },
      'body': {
        'type': 'scroll_view',
        'padding': {'all': 16},
        'children': [
          {
            'type': 'todays_tasks_section',
            'title': "Today's Task",
            'viewAllAction': 'navigate_all_tasks',
            'tasks': [
              {
                'id': 'T001',
                'type': 'Meeting',
                'leadId': 'L-001',
                'followUpId': 'M-001',
                'contactNumber': '+91 **** ** ****',
                'location': 'ABC Corp HQ',
                'status': 'pending',
                'action': 'onTaskTap',
              },
            ],
          },
          {
            'type': 'sales_overview_section',
            'title': 'Sales Overview',
            'filterOptions': ['Today', 'Weekly', 'Monthly', 'Custom'],
            'defaultFilter': "Today's Sales Report",
            'chartData': {
              'target': 10000,
              'achieved': 7500,
              'pending': 2500,
              'achievedPercentage': 75.0,
              'pendingPercentage': 25.0,
              'date': '28-06-25',
              'achievedColor': '#007C2F',
              'pendingColor': '#E0E0E0',
            },
            'detailsAction': 'onSalesDetailsTap',
          },
        ],
      },
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Loading...'),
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

    if (_schemaData == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Error'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'Failed to load dashboard',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _error ?? 'Unknown error occurred',
                style: const TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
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

    return _buildDynamicUI();
  }

  Widget _buildDynamicUI() {
    final appbarData = _schemaData!['appbar'] as Map<String, dynamic>;
    final bodyData = _schemaData!['body'] as Map<String, dynamic>;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(appbarData),
      body: _buildBody(bodyData),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  PreferredSizeWidget _buildAppBar(Map<String, dynamic> appbarData) {
    final title = appbarData['title'] as String;
    final backgroundColor = Color(
      int.parse(
        appbarData['backgroundColor'].toString().replaceFirst('#', '0xFF'),
      ),
    );
    final foregroundColor = Color(
      int.parse(
        appbarData['foregroundColor'].toString().replaceFirst('#', '0xFF'),
      ),
    );
    final actions = appbarData['actions'] as List<dynamic>? ?? [];

    return AppBar(
      title: Text(title),
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      elevation: 0,
      actions: actions.map<Widget>((actionData) {
        final actionMap = actionData as Map<String, dynamic>;
        final type = actionMap['type'] as String;

        switch (type) {
          case 'notification_bell':
            final hasUnread = actionMap['hasUnread'] as bool? ?? false;
            final count = actionMap['count'] as int? ?? 0;
            return Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () =>
                      _handleAction(actionMap['action'] as String?),
                ),
                if (hasUnread && count > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        count.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          case 'logout':
            return IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => _handleAction(actionMap['action'] as String?),
            );
          default:
            return const SizedBox.shrink();
        }
      }).toList(),
    );
  }

  Widget _buildBody(Map<String, dynamic> bodyData) {
    final children = bodyData['children'] as List<dynamic>? ?? [];
    final padding = bodyData['padding'] as Map<String, dynamic>? ?? {'all': 16};

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all((padding['all'] as num?)?.toDouble() ?? 16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children.map<Widget>((childData) {
              final childMap = childData as Map<String, dynamic>;
              return _buildComponent(childMap);
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildComponent(Map<String, dynamic> componentData) {
    final type = componentData['type'] as String;

    switch (type) {
      case 'todays_tasks_section':
        return _buildTodaysTasksSection(componentData);
      case 'sales_overview_section':
        return _buildSalesOverviewSection(componentData);
      case 'bottom_navigation_placeholder':
        return const SizedBox.shrink(); // Bottom nav now handled by Scaffold
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTodaysTasksSection(Map<String, dynamic> sectionData) {
    final title = sectionData['title'] as String;
    final tasks = sectionData['tasks'] as List<dynamic>? ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              GestureDetector(
                onTap: () {
                  final viewAllAction = sectionData['viewAllAction'] as String?;
                  if (viewAllAction != null) {
                    _handleAction(viewAllAction);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF007C2F),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'View All',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 140, // Increased height to accommodate task card content
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index] as Map<String, dynamic>;
                return _buildTaskCard(task);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> taskData) {
    final type = taskData['type'] as String;
    final leadId = taskData['leadId'] as String;
    final followUpId = taskData['followUpId'] as String;
    final contactNumber = taskData['contactNumber'] as String;
    final location = taskData['location'] as String;

    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12), // Reduced padding
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Use minimum space needed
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
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    final action = taskData['action'] as String?;
                    if (action != null) {
                      _handleAction(action);
                    }
                  },
                  child: Container(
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
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Column(
                children: [
                  _buildTaskDetailRow('Lead ID', leadId),
                  _buildTaskDetailRow('Follow up ID', followUpId),
                  _buildTaskDetailRow('Number', contactNumber),
                  _buildTaskDetailRow('Location', location),
                ],
              ),
            ),
          ],
        ),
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

  Widget _buildSalesOverviewSection(Map<String, dynamic> sectionData) {
    final title = sectionData['title'] as String;

    // Use mock data based on selected filter
    final mockData = _getMockSalesData(_selectedFilter);
    final target = mockData['target'] as int;
    final achieved = mockData['achieved'] as int;
    final pending = mockData['pending'] as int;
    final achievedPercentage = (mockData['achievedPercentage'] as num)
        .toDouble();
    final date = mockData['date'] as String;
    final reportTitle = mockData['reportTitle'] as String;

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE0E0E0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedFilter,
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: Color(0xFF666666),
                          ),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1A1A1A),
                          ),
                          items: _filterOptions.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text('$value\'s Sales Report'),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setState(() {
                                _selectedFilter = newValue;
                              });
                              debugPrint(
                                '🔄 SALES_OVERVIEW: Filter changed to $newValue',
                              );
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 200,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 160,
                        height: 160,
                        child: CircularProgressIndicator(
                          value: achievedPercentage / 100,
                          strokeWidth: 12,
                          backgroundColor: const Color(0xFFE0E0E0),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF007C2F),
                          ),
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Target',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF666666),
                            ),
                          ),
                          Text(
                            target.toString(),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    _buildLegendItem(
                      'Achievement',
                      achieved.toString(),
                      const Color(0xFF007C2F),
                    ),
                    const SizedBox(width: 24),
                    _buildLegendItem(
                      'Target Pending',
                      pending.toString(),
                      const Color(0xFFE0E0E0),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF666666),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      debugPrint('🎯 SALES_DASHBOARD: Detail button tapped');
                      _handleAction('onSalesDetailsTap');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF007C2F),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Detail',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomNavigation() {
    return CrackTechBottomNavigation(
      selectedIndex: _selectedTabIndex,
      onTabSelected: _onNavItemTapped,
      showMoreExpansion: true,
    );
  }

  Map<String, dynamic> _getMockSalesData(String filter) {
    switch (filter) {
      case 'Today':
        return {
          'target': 10000,
          'achieved': 9000,
          'pending': 1000,
          'achievedPercentage': 90,
          'date': '28-06-25',
          'reportTitle': "Today's Sales Report",
        };
      case 'Weekly':
        return {
          'target': 50000,
          'achieved': 42000,
          'pending': 8000,
          'achievedPercentage': 84,
          'date': '22-28 Jun 25',
          'reportTitle': "Weekly Sales Report",
        };
      case 'Monthly':
        return {
          'target': 200000,
          'achieved': 165000,
          'pending': 35000,
          'achievedPercentage': 82.5,
          'date': 'June 2025',
          'reportTitle': "Monthly Sales Report",
        };
      case 'Yearly':
        return {
          'target': 2400000,
          'achieved': 1950000,
          'pending': 450000,
          'achievedPercentage': 81.25,
          'date': '2025',
          'reportTitle': "Yearly Sales Report",
        };
      default:
        return _getMockSalesData('Today');
    }
  }

  void _onNavItemTapped(int index) {
    setState(() {
      _selectedTabIndex = index;
    });

    debugPrint('🔄 BOTTOM_NAV: Tab $index selected');

    // Handle navigation based on selected tab
    switch (index) {
      case 0:
        // Home - already on dashboard
        break;
      case 1:
        // More - handled by expansion in shared widget
        break;
      case 2:
        // Profile - navigate to profile screen
        debugPrint('🔄 BOTTOM_NAV: Navigate to Profile');
        break;
    }
  }

  void _handleAction(String? action) {
    if (action == null) return;

    debugPrint('🎯 SALES_DASHBOARD: Handling action: $action');

    switch (action) {
      case 'onLogout':
        Get.offAllNamed('/');
        break;
      case 'onNotificationTap':
        debugPrint('📱 SALES_DASHBOARD: Notification tapped');
        Get.to(() => const NotificationScreen());
        break;
      case 'navigate_all_tasks':
        debugPrint('📋 SALES_DASHBOARD: Navigate to all tasks');
        Get.to(() => const TasksScreen());
        break;
      case 'onTaskTap':
        debugPrint('📝 SALES_DASHBOARD: Task tapped');
        _showTaskDetailModal();
        break;
      case 'onSalesDetailsTap':
        debugPrint('📊 SALES_DASHBOARD: Sales details tapped');
        Get.to(() => const SalesOverviewScreen());
        break;
      default:
        debugPrint('⚠️ SALES_DASHBOARD: Unknown action: $action');
    }
  }

  void _showTaskDetailModal() {
    // Sample task data - in real implementation, this would come from the tapped task
    final taskData = {
      'leadId': 'L-001',
      'name': 'Khushi Yadav',
      'contactNumber': '+91 **** ** ****',
      'companyName': 'ABCD Ltd',
      'industry': 'Pharma',
      'email': 'example@.com',
      'budgetRange': '50k',
      'source': 'Website',
      'requirement': 'CCTV',
      'leadStatus': 'Hot',
      'type': 'Non-AMC',
      'urgency': 'High',
      'address':
          'Office No 501, 5th Floor, Ghanshyam Enclave, New Link Rd, Kandivali, Kandivali West, Mumbai, Maharashtra 400067',
    };

    TaskDetailModal.show(taskData);
  }
}
