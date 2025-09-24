import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../widgets/cracktech_bottom_navigation.dart';

class SalesOverviewScreen extends StatefulWidget {
  const SalesOverviewScreen({super.key});

  @override
  State<SalesOverviewScreen> createState() => _SalesOverviewScreenState();
}

class _SalesOverviewScreenState extends State<SalesOverviewScreen> {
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
      debugPrint('🔄 SALES_OVERVIEW: Loading UI schema from backend...');

      final response = await http
          .get(
            Uri.parse('http://10.0.2.2:8000/api/ui/sales-overview-screen'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('✅ SALES_OVERVIEW: Successfully loaded schema from backend');
        debugPrint('📋 SALES_OVERVIEW: Schema data: $data');
        setState(() {
          _schemaData = data;
          _isLoading = false;
        });
        return;
      }
    } catch (e) {
      debugPrint('! SALES_OVERVIEW: Backend unavailable, using fallback: $e');
    }

    // Fallback schema
    debugPrint('🔄 SALES_OVERVIEW: Using fallback schema');
    setState(() {
      _schemaData = _getFallbackSchema();
      _isLoading = false;
    });
  }

  Map<String, dynamic> _getFallbackSchema() {
    return {
      'type': 'screen',
      'title': 'Sales Overview',
      'appbar': {
        'title': 'Sales Overview',
        'backgroundColor': '#007C2F',
        'foregroundColor': '#FFFFFF',
        'showBackButton': true,
        'actions': [
          {'type': 'notification_bell', 'action': 'onNotificationTap'},
        ],
      },
      'body': {
        'type': 'scroll_view',
        'padding': {'all': 16},
        'children': [
          {
            'type': 'metrics_grid',
            'metrics': [
              {
                'title': 'Leads Generated',
                'value': '120',
                'change': '10.6%',
                'changeType': 'positive',
                'subtitle': 'From last week',
                'icon': 'trending_up',
              },
              {
                'title': 'Qualified Leads',
                'value': '180',
                'change': '10.6%',
                'changeType': 'positive',
                'subtitle': 'From last week',
                'icon': 'trending_up',
              },
              {
                'title': 'Deals Closed',
                'value': '55',
                'change': '10.6%',
                'changeType': 'positive',
                'subtitle': 'From last week',
                'icon': 'trending_up',
              },
              {
                'title': 'Total Revenue',
                'value': '₹ 78,570',
                'change': '10.6%',
                'changeType': 'positive',
                'subtitle': 'From last week',
                'icon': 'trending_up',
              },
              {
                'title': 'Conversation Rate',
                'value': '120',
                'change': '10.6%',
                'changeType': 'positive',
                'subtitle': 'From last week',
                'icon': 'trending_up',
              },
              {
                'title': 'Average Deal Time',
                'value': '120',
                'change': '10.6%',
                'changeType': 'positive',
                'subtitle': 'From last week',
                'icon': 'trending_up',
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
          title: const Text('Sales Overview'),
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
      case 'metrics_grid':
        return _buildMetricsGrid(componentData);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildMetricsGrid(Map<String, dynamic> gridData) {
    final metrics = gridData['metrics'] as List<dynamic>;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.2,
      ),
      itemCount: metrics.length,
      itemBuilder: (context, index) {
        final metric = metrics[index] as Map<String, dynamic>;
        return _buildMetricCard(metric);
      },
    );
  }

  Widget _buildMetricCard(Map<String, dynamic> metricData) {
    final title = metricData['title'] as String;
    final value = metricData['value'] as String;
    final change = metricData['change'] as String;
    final changeType = metricData['changeType'] as String;
    final subtitle = metricData['subtitle'] as String;

    final isPositive = changeType == 'positive';
    final changeColor = isPositive ? Colors.green : Colors.red;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF666666),
                  ),
                ),
              ),
              Icon(Icons.trending_up, size: 16, color: changeColor),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                isPositive ? Icons.trending_up : Icons.trending_down,
                size: 12,
                color: changeColor,
              ),
              const SizedBox(width: 4),
              Text(
                change,
                style: TextStyle(
                  fontSize: 10,
                  color: changeColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF666666),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _onBottomNavTapped(int index) {
    setState(() {
      _selectedTabIndex = index;
    });

    debugPrint('🔄 SALES_OVERVIEW: Bottom nav tab $index selected');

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
        debugPrint('🔄 SALES_OVERVIEW: Navigate to Profile');
        break;
    }
  }

  void _handleAction(String? action) {
    if (action == null) return;

    debugPrint('🎯 SALES_OVERVIEW: Handling action: $action');

    switch (action) {
      case 'onNotificationTap':
        debugPrint('📱 SALES_OVERVIEW: Notification tapped');
        Get.toNamed('/notification');
        break;
      case 'onHomeTap':
        debugPrint('🏠 SALES_OVERVIEW: Home tapped');
        Get.back();
        break;
      case 'onMoreTap':
        debugPrint('➕ SALES_OVERVIEW: More tapped');
        // TODO: Handle more action
        break;
      case 'onProfileTap':
        debugPrint('👤 SALES_OVERVIEW: Profile tapped');
        // TODO: Navigate to profile
        break;
      default:
        debugPrint('⚠️ SALES_OVERVIEW: Unknown action: $action');
    }
  }
}
