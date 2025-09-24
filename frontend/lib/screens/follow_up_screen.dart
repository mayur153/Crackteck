import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../widgets/cracktech_bottom_navigation.dart';
import 'new_follow_up_screen.dart';
import 'new_lead_screen.dart';

class FollowUpScreen extends StatefulWidget {
  const FollowUpScreen({super.key});

  @override
  State<FollowUpScreen> createState() => _FollowUpScreenState();
}

class _FollowUpScreenState extends State<FollowUpScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _schemaData;
  String? _error;
  int _selectedTabIndex = 0;

  // Search and filter state
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<String> _selectedStatuses = [];
  List<String> _selectedPriorities = [];
  List<Map<String, dynamic>> _filteredFollowUps = [];
  List<Map<String, dynamic>> _allFollowUps = [];

  @override
  void initState() {
    super.initState();
    _loadUISchema();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUISchema() async {
    try {
      debugPrint('🔄 FOLLOW_UP: Loading UI schema from backend...');

      final response = await http
          .get(
            Uri.parse('http://10.0.2.2:8000/api/ui/follow-up-screen'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('✅ FOLLOW_UP: Successfully loaded schema from backend');

        setState(() {
          _schemaData = data;
          _isLoading = false;
          _error = null;
        });

        // Extract follow-ups data for filtering
        if (data['body'] != null && data['body']['children'] != null) {
          for (var child in data['body']['children']) {
            if (child['type'] == 'follow_up_list' &&
                child['followUps'] != null) {
              _allFollowUps = List<Map<String, dynamic>>.from(
                child['followUps'],
              );
              _filteredFollowUps = List.from(_allFollowUps);
              break;
            }
          }
        }
      } else {
        throw Exception('Failed to load schema: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('! FOLLOW_UP: Backend unavailable, using fallback: $e');
      setState(() {
        _isLoading = false;
        _error = e.toString();
        _schemaData = _getFallbackSchema();
      });
    }
  }

  Map<String, dynamic> _getFallbackSchema() {
    debugPrint('🔄 FOLLOW_UP: Using fallback schema');
    return {
      'type': 'screen',
      'title': 'Follow-Up',
      'appbar': {
        'title': 'Follow-Up',
        'backgroundColor': '#007C2F',
        'foregroundColor': '#FFFFFF',
        'showBackButton': true,
      },
      'body': {
        'type': 'scroll_view',
        'padding': {'all': 16},
        'children': [
          {
            'type': 'search_filter_section',
            'searchHint': 'Search follow-ups...',
          },
          {
            'type': 'follow_up_list',
            'followUps': [
              {
                'id': 'F-001',
                'contactName': 'Khushi Yadav',
                'company': 'ABCD Ltd',
                'phone': '+91 **** ** ****',
                'scheduledDate': '02 Apr 2025',
                'scheduledTime': '11:00 AM',
                'status': 'Scheduled',
                'priority': 'High',
                'type': 'Sales Call',
                'objective': 'Discuss CCTV requirements',
              },
            ],
          },
        ],
      },
    };
  }

  void _handleAction(String action, Map<String, dynamic>? data) {
    debugPrint('🎯 FOLLOW_UP: Handling action: $action');

    switch (action) {
      case 'onSearchChanged':
        // Handle search - implemented in _handleSearch method
        break;
      case 'onFilterTap':
        debugPrint('🔍 FOLLOW_UP: Filter tapped');
        _showFilterDialog();
        break;
      case 'onFollowUpView':
        debugPrint('👁️ FOLLOW_UP: View follow-up tapped');
        if (data != null) {
          _showFollowUpDetails(data);
        }
        break;
      case 'onFollowUpEdit':
        debugPrint('✏️ FOLLOW_UP: Edit follow-up tapped');
        if (data != null) {
          Get.to(() => NewFollowUpScreen(followUpData: data));
        }
        break;
      case 'onFollowUpMore':
        debugPrint('⋮ FOLLOW_UP: More actions tapped');
        if (data != null) {
          _showMoreActionsDialog(data);
        }
        break;
      case 'onAddFollowUp':
        debugPrint('➕ FOLLOW_UP: Add new follow-up tapped');
        Get.to(() => const NewFollowUpScreen());
        break;
      case 'onNotificationTap':
        debugPrint('📱 FOLLOW_UP: Notification tapped');
        // TODO: Navigate to notification screen
        Get.snackbar(
          'Notifications',
          'Opening notifications...',
          backgroundColor: const Color(0xFF007C2F),
          colorText: Colors.white,
        );
        break;
      default:
        debugPrint('❓ FOLLOW_UP: Unknown action: $action');
    }
  }

  void _handleSearch(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
      _applyFilters();
    });
  }

  void _applyFilters() {
    setState(() {
      _filteredFollowUps = _allFollowUps.where((followUp) {
        // Search filter
        bool matchesSearch =
            _searchQuery.isEmpty ||
            followUp['contactName']?.toLowerCase().contains(_searchQuery) ==
                true ||
            followUp['company']?.toLowerCase().contains(_searchQuery) == true ||
            followUp['objective']?.toLowerCase().contains(_searchQuery) == true;

        // Status filter
        bool matchesStatus =
            _selectedStatuses.isEmpty ||
            _selectedStatuses.contains(followUp['status']);

        // Priority filter
        bool matchesPriority =
            _selectedPriorities.isEmpty ||
            _selectedPriorities.contains(followUp['priority']);

        return matchesSearch && matchesStatus && matchesPriority;
      }).toList();
    });
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Filter Follow-Ups'),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Status:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children:
                          [
                                'Scheduled',
                                'In Progress',
                                'Completed',
                                'Overdue',
                                'Cancelled',
                              ]
                              .map(
                                (status) => FilterChip(
                                  label: Text(status),
                                  selected: _selectedStatuses.contains(status),
                                  onSelected: (selected) {
                                    setDialogState(() {
                                      if (selected) {
                                        _selectedStatuses.add(status);
                                      } else {
                                        _selectedStatuses.remove(status);
                                      }
                                    });
                                  },
                                ),
                              )
                              .toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Priority:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['High', 'Medium', 'Low']
                          .map(
                            (priority) => FilterChip(
                              label: Text(priority),
                              selected: _selectedPriorities.contains(priority),
                              onSelected: (selected) {
                                setDialogState(() {
                                  if (selected) {
                                    _selectedPriorities.add(priority);
                                  } else {
                                    _selectedPriorities.remove(priority);
                                  }
                                });
                              },
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setDialogState(() {
                      _selectedStatuses.clear();
                      _selectedPriorities.clear();
                    });
                  },
                  child: const Text('Clear All'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _applyFilters();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007C2F),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showFollowUpDetails(Map<String, dynamic> followUpData) {
    debugPrint(
      '📋 FOLLOW_UP: Showing details for: ${followUpData['contactName']}',
    );

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Follow-Up Details',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Follow-up information
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow(
                        'Lead ID',
                        followUpData['leadId'] ?? 'N/A',
                      ),
                      _buildDetailRow(
                        'Contact Name',
                        followUpData['contactName'] ?? 'N/A',
                      ),
                      _buildDetailRow(
                        'Company',
                        followUpData['company'] ?? 'N/A',
                      ),
                      _buildDetailRow('Phone', followUpData['phone'] ?? 'N/A'),
                      _buildDetailRow('Email', followUpData['email'] ?? 'N/A'),
                      _buildDetailRow(
                        'Scheduled Date',
                        followUpData['scheduledDate'] ?? 'N/A',
                      ),
                      _buildDetailRow(
                        'Scheduled Time',
                        followUpData['scheduledTime'] ?? 'N/A',
                      ),
                      _buildDetailRow(
                        'Status',
                        followUpData['status'] ?? 'N/A',
                      ),
                      _buildDetailRow(
                        'Priority',
                        followUpData['priority'] ?? 'N/A',
                      ),
                      _buildDetailRow('Type', followUpData['type'] ?? 'N/A'),
                      _buildDetailRow(
                        'Objective',
                        followUpData['objective'] ?? 'N/A',
                      ),
                      _buildDetailRow('Notes', followUpData['notes'] ?? 'N/A'),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _callFollowUp(followUpData['phone']);
                      },
                      icon: const Icon(Icons.phone, size: 18),
                      label: const Text('Call'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF007C2F),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _messageFollowUp(followUpData);
                      },
                      icon: const Icon(Icons.message, size: 18),
                      label: const Text('Message'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF007C2F),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Get.to(
                          () => NewFollowUpScreen(followUpData: followUpData),
                        );
                      },
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('Edit'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF9800),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _showConvertToLeadDialog(followUpData);
                      },
                      icon: const Icon(Icons.transform, size: 18),
                      label: const Text('Convert'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2196F3),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }

  void _showMoreActionsDialog(Map<String, dynamic> followUpData) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'More Actions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(
                  Icons.check_circle,
                  color: Color(0xFF4CAF50),
                ),
                title: const Text('Mark Complete'),
                onTap: () {
                  Navigator.of(context).pop();
                  _markComplete(followUpData);
                },
              ),
              ListTile(
                leading: const Icon(Icons.schedule, color: Color(0xFFFF9800)),
                title: const Text('Reschedule'),
                onTap: () {
                  Navigator.of(context).pop();
                  _rescheduleFollowUp(followUpData);
                },
              ),
              ListTile(
                leading: const Icon(Icons.transform, color: Color(0xFF2196F3)),
                title: const Text('Convert to Lead'),
                onTap: () {
                  Navigator.of(context).pop();
                  _showConvertToLeadDialog(followUpData);
                },
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _callFollowUp(String? phoneNumber) {
    debugPrint('📞 FOLLOW_UP: Calling follow-up: $phoneNumber');
    Get.snackbar(
      'Call Follow-Up',
      'Calling $phoneNumber...',
      backgroundColor: const Color(0xFF007C2F),
      colorText: Colors.white,
    );
  }

  void _messageFollowUp(Map<String, dynamic> followUpData) {
    debugPrint(
      '💬 FOLLOW_UP: Message follow-up: ${followUpData['contactName']}',
    );
    Get.snackbar(
      'Message Follow-Up',
      'Opening message with ${followUpData['contactName']}...',
      backgroundColor: const Color(0xFF007C2F),
      colorText: Colors.white,
    );
  }

  void _markComplete(Map<String, dynamic> followUpData) {
    debugPrint('✅ FOLLOW_UP: Mark complete: ${followUpData['contactName']}');
    Get.snackbar(
      'Follow-Up Complete',
      'Marked ${followUpData['contactName']} follow-up as complete',
      backgroundColor: const Color(0xFF4CAF50),
      colorText: Colors.white,
    );
  }

  void _rescheduleFollowUp(Map<String, dynamic> followUpData) {
    debugPrint('📅 FOLLOW_UP: Reschedule: ${followUpData['contactName']}');
    Get.to(() => NewFollowUpScreen(followUpData: followUpData));
  }

  void _showConvertToLeadDialog(Map<String, dynamic> followUpData) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.transform, size: 48, color: Color(0xFF2196F3)),
              const SizedBox(height: 16),
              const Text(
                'Convert to Lead',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                'Convert follow-up for ${followUpData['contactName']} to a new lead?',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _convertToLead(followUpData);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2196F3),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Convert'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _convertToLead(Map<String, dynamic> followUpData) {
    debugPrint(
      '🔄 FOLLOW_UP: Converting to lead: ${followUpData['contactName']}',
    );

    // Map follow-up data to lead format
    Map<String, dynamic> convertedLeadData = {
      'name': followUpData['contactName'],
      'company': followUpData['company'],
      'phone': followUpData['phone'],
      'email': followUpData['email'],
      'notes': followUpData['notes'] ?? followUpData['objective'],
      'leadSource': followUpData['type'] ?? 'Follow-Up Conversion',
      'status': 'New',
      'priority': followUpData['priority'] ?? 'Medium',
    };

    // Navigate to NewLeadScreen with pre-populated data
    Get.to(() => NewLeadScreen(leadData: convertedLeadData));

    // Show success message
    Get.snackbar(
      'Conversion Successful',
      'Follow-up converted to lead successfully',
      backgroundColor: const Color(0xFF4CAF50),
      colorText: Colors.white,
    );
  }

  void _onBottomNavTapped(int index) {
    setState(() {
      _selectedTabIndex = index;
    });
    debugPrint('🔄 FOLLOW_UP: Bottom nav tab $index selected');

    switch (index) {
      case 0:
        debugPrint('🔄 FOLLOW_UP: Navigate to Dashboard');
        Get.back();
        break;
      case 1:
        debugPrint('🔄 FOLLOW_UP: Stay on current screen');
        break;
      case 2:
        debugPrint('🔄 FOLLOW_UP: Navigate to Profile');
        // TODO: Navigate to profile screen
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Follow-Up'),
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
          title: const Text('Follow-Up'),
          backgroundColor: const Color(0xFF007C2F),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Failed to load follow-ups'),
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

    return Scaffold(
      appBar: AppBar(
        title: Text(_schemaData?['title'] ?? 'Follow-Up'),
        backgroundColor: Color(
          int.parse(
            _schemaData?['appbar']?['backgroundColor']?.replaceFirst(
                  '#',
                  '0xFF',
                ) ??
                '0xFF007C2F',
          ),
        ),
        foregroundColor: Color(
          int.parse(
            _schemaData?['appbar']?['foregroundColor']?.replaceFirst(
                  '#',
                  '0xFF',
                ) ??
                '0xFFFFFFFF',
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _handleAction('onNotificationTap', null),
            icon: Stack(
              children: [
                const Icon(Icons.notifications),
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
      body: Column(
        children: [
          // Search and Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: _handleSearch,
                    decoration: InputDecoration(
                      hintText: 'Search follow-ups...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: () => _handleAction('onFilterTap', null),
                  icon: const Icon(Icons.filter_list),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFF007C2F),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Follow-ups List
          Expanded(
            child: _filteredFollowUps.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.follow_the_signs,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No follow-ups found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredFollowUps.length,
                    itemBuilder: (context, index) {
                      final followUp = _filteredFollowUps[index];
                      return _buildFollowUpCard(followUp);
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: CrackTechBottomNavigation(
        selectedIndex: _selectedTabIndex,
        onTabSelected: _onBottomNavTapped,
        showMoreExpansion: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _handleAction('onAddFollowUp', null),
        backgroundColor: const Color(0xFF007C2F),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildFollowUpCard(Map<String, dynamic> followUp) {
    Color statusColor = _getStatusColor(followUp['status'] ?? '');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row with ID and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Follow-Up ID: ${followUp['id'] ?? 'N/A'}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    followUp['status'] ?? 'N/A',
                    style: TextStyle(
                      fontSize: 12,
                      color: statusColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Contact name and company
            Text(
              followUp['contactName'] ?? 'N/A',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              followUp['company'] ?? 'N/A',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 8),

            // Contact details
            Row(
              children: [
                const Icon(Icons.phone, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  followUp['phone'] ?? 'N/A',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 4),

            // Schedule details
            Row(
              children: [
                const Icon(Icons.schedule, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '${followUp['scheduledDate'] ?? 'N/A'}, ${followUp['scheduledTime'] ?? 'N/A'}',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 4),

            // Type and priority
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    followUp['type'] ?? 'N/A',
                    style: const TextStyle(fontSize: 12, color: Colors.blue),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(
                      followUp['priority'] ?? '',
                    ).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    followUp['priority'] ?? 'N/A',
                    style: TextStyle(
                      fontSize: 12,
                      color: _getPriorityColor(followUp['priority'] ?? ''),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _handleAction('onFollowUpView', followUp),
                    icon: const Icon(Icons.visibility, size: 16),
                    label: const Text('View'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _handleAction('onFollowUpEdit', followUp),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF9800),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _handleAction('onFollowUpMore', followUp),
                    icon: const Icon(Icons.more_horiz, size: 16),
                    label: const Text('More'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF007C2F),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'scheduled':
        return Colors.blue;
      case 'in progress':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      case 'overdue':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
