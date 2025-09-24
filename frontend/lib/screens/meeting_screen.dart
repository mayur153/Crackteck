import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../widgets/cracktech_bottom_navigation.dart';
import 'new_meeting_screen.dart';

class MeetingScreen extends StatefulWidget {
  const MeetingScreen({super.key});

  @override
  State<MeetingScreen> createState() => _MeetingScreenState();
}

class _MeetingScreenState extends State<MeetingScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _schemaData;
  String? _error;
  int _selectedTabIndex = 0;

  // Search and filter state
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<String> _selectedStatuses = [];
  List<String> _selectedTypes = [];
  List<Map<String, dynamic>> _filteredMeetings = [];
  List<Map<String, dynamic>> _allMeetings = [];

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
      debugPrint('🔄 MEETING: Loading UI schema from backend...');

      final response = await http
          .get(
            Uri.parse('http://10.0.2.2:8000/api/ui/meeting-screen'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('✅ MEETING: Successfully loaded schema from backend');

        setState(() {
          _schemaData = data;
          _isLoading = false;
          _error = null;

          // Extract meetings data
          final meetingsData =
              data['body']?[1]?['meetings'] as List<dynamic>? ?? [];
          _allMeetings = meetingsData.cast<Map<String, dynamic>>();
          _filteredMeetings = List.from(_allMeetings);
        });
      } else {
        throw Exception('Failed to load schema: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('! MEETING: Backend unavailable, using fallback: $e');
      setState(() {
        _isLoading = false;
        _error = e.toString();
        _schemaData = _getFallbackSchema();
        _allMeetings = [];
        _filteredMeetings = [];
      });
    }
  }

  Map<String, dynamic> _getFallbackSchema() {
    debugPrint('🔄 MEETING: Using fallback schema');
    return {
      'type': 'screen',
      'title': 'Meeting',
      'appbar': {
        'title': 'Meeting',
        'backgroundColor': '#007C2F',
        'foregroundColor': '#FFFFFF',
        'showBackButton': true,
        'actions': [
          {
            'type': 'notification_bell',
            'hasUnread': true,
            'count': 3,
            'action': 'onNotificationTap',
          },
        ],
      },
      'body': [
        {
          'type': 'search_filter_section',
          'searchHint': 'Search meetings...',
          'searchAction': 'onSearchChanged',
          'filterAction': 'onFilterTap',
        },
        {'type': 'meeting_list', 'meetings': []},
      ],
      'floatingActionButton': {
        'type': 'add_meeting',
        'action': 'onAddMeeting',
        'icon': 'add',
        'backgroundColor': '#007C2F',
      },
    };
  }

  void _handleAction(String action, Map<String, dynamic>? data) {
    debugPrint('🎯 MEETING: Handling action: $action');

    switch (action) {
      case 'onMeetingView':
        debugPrint('👁️ MEETING: View meeting tapped');
        if (data != null) {
          debugPrint('📋 MEETING: Showing details for: ${data['clientName']}');
          _showMeetingDetailsModal(data);
        }
        break;
      case 'onMeetingEdit':
        debugPrint('✏️ MEETING: Edit meeting tapped');
        if (data != null) {
          Get.to(() => NewMeetingScreen(meetingData: data));
        }
        break;
      case 'onMeetingStatus':
        debugPrint('📊 MEETING: Status action tapped');
        if (data != null) {
          _showMeetingStatusOptions(data);
        }
        break;
      case 'onAddMeeting':
        debugPrint('➕ MEETING: Add new meeting tapped');
        Get.to(() => const NewMeetingScreen());
        break;
      case 'onNotificationTap':
        debugPrint('📱 MEETING: Notification tapped');
        Get.snackbar(
          'Notifications',
          'Opening notifications...',
          backgroundColor: const Color(0xFF007C2F),
          colorText: Colors.white,
        );
        break;
      case 'onFilterTap':
        debugPrint('🔍 MEETING: Filter tapped');
        _showFilterModal();
        break;
      default:
        debugPrint('❓ MEETING: Unknown action: $action');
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
      _filteredMeetings = _allMeetings.where((meeting) {
        // Search filter
        bool matchesSearch =
            _searchQuery.isEmpty ||
            meeting['title']?.toLowerCase().contains(_searchQuery) == true ||
            meeting['clientName']?.toLowerCase().contains(_searchQuery) ==
                true ||
            meeting['company']?.toLowerCase().contains(_searchQuery) == true;

        // Status filter
        bool matchesStatus =
            _selectedStatuses.isEmpty ||
            _selectedStatuses.contains(meeting['status']);

        // Type filter
        bool matchesType =
            _selectedTypes.isEmpty || _selectedTypes.contains(meeting['type']);

        return matchesSearch && matchesStatus && matchesType;
      }).toList();
    });
  }

  void _showFilterModal() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter Meetings',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Status Filter
              const Text(
                'Status',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['Scheduled', 'Pending', 'Confirmed', 'Cancelled']
                    .map((status) {
                      return FilterChip(
                        label: Text(status),
                        selected: _selectedStatuses.contains(status),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedStatuses.add(status);
                            } else {
                              _selectedStatuses.remove(status);
                            }
                            _applyFilters();
                          });
                        },
                      );
                    })
                    .toList(),
              ),
              const SizedBox(height: 16),

              // Type Filter
              const Text(
                'Meeting Type',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children:
                    [
                      'Sales Meeting',
                      'Product Demo',
                      'Technical Meeting',
                      'Client Presentation',
                    ].map((type) {
                      return FilterChip(
                        label: Text(type),
                        selected: _selectedTypes.contains(type),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedTypes.add(type);
                            } else {
                              _selectedTypes.remove(type);
                            }
                            _applyFilters();
                          });
                        },
                      );
                    }).toList(),
              ),
              const SizedBox(height: 20),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedStatuses.clear();
                          _selectedTypes.clear();
                          _applyFilters();
                        });
                        Navigator.of(context).pop();
                      },
                      child: const Text('Clear All'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF007C2F),
                      ),
                      child: const Text(
                        'Apply',
                        style: TextStyle(color: Colors.white),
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

  void _showMeetingDetailsModal(Map<String, dynamic> meetingData) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          constraints: const BoxConstraints(maxHeight: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Meeting Details',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Meeting details
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow(
                        'Lead ID',
                        meetingData['leadId'] ?? 'N/A',
                      ),
                      _buildDetailRow('Meeting ID', meetingData['id'] ?? 'N/A'),
                      _buildDetailRow(
                        'Name',
                        meetingData['clientName'] ?? 'N/A',
                      ),
                      _buildDetailRow('Title', meetingData['title'] ?? 'N/A'),
                      _buildDetailRow(
                        'Company',
                        meetingData['company'] ?? 'N/A',
                      ),
                      _buildDetailRow('Date', meetingData['date'] ?? 'N/A'),
                      _buildDetailRow('Time', meetingData['time'] ?? 'N/A'),
                      _buildDetailRow('Status', meetingData['status'] ?? 'N/A'),
                      _buildDetailRow('Type', meetingData['type'] ?? 'N/A'),
                      _buildDetailRow(
                        'Location / Meeting Link',
                        meetingData['location'] ?? 'N/A',
                      ),
                      _buildDetailRow(
                        'Meeting Agenda / Notes',
                        meetingData['agenda'] ?? 'N/A',
                      ),
                      _buildDetailRow(
                        'Follow-up Task',
                        meetingData['followUpTask'] ?? 'N/A',
                      ),
                      _buildDetailRow(
                        'Participants',
                        (meetingData['participants'] as List?)?.join(', ') ??
                            'N/A',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _handleAction('onCallMeeting', meetingData);
                      },
                      icon: const Icon(Icons.phone, size: 18),
                      label: const Text('Call'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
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
                        _handleAction('onChatMeeting', meetingData);
                      },
                      icon: const Icon(Icons.chat, size: 18),
                      label: const Text('Chat'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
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
                          () => NewMeetingScreen(meetingData: meetingData),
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
                        _showDeleteConfirmation(meetingData);
                      },
                      icon: const Icon(Icons.delete, size: 18),
                      label: const Text('Delete'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF44336),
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
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _showMeetingStatusOptions(Map<String, dynamic> meetingData) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Meeting Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.schedule, color: Color(0xFF2196F3)),
              title: const Text('Reschedule Meeting'),
              onTap: () {
                Navigator.of(context).pop();
                _rescheduleMeeting(meetingData);
              },
            ),
            ListTile(
              leading: const Icon(Icons.check_circle, color: Color(0xFF4CAF50)),
              title: const Text('Mark as Completed'),
              onTap: () {
                Navigator.of(context).pop();
                _markMeetingCompleted(meetingData);
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel, color: Color(0xFFF44336)),
              title: const Text('Cancel Meeting'),
              onTap: () {
                Navigator.of(context).pop();
                _cancelMeeting(meetingData);
              },
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  void _rescheduleMeeting(Map<String, dynamic> meetingData) {
    debugPrint('📅 MEETING: Reschedule: ${meetingData['clientName']}');
    Get.to(() => NewMeetingScreen(meetingData: meetingData));
  }

  void _markMeetingCompleted(Map<String, dynamic> meetingData) {
    debugPrint('✅ MEETING: Mark completed: ${meetingData['clientName']}');
    Get.snackbar(
      'Meeting Completed',
      'Meeting marked as completed successfully',
      backgroundColor: const Color(0xFF4CAF50),
      colorText: Colors.white,
    );
  }

  void _cancelMeeting(Map<String, dynamic> meetingData) {
    debugPrint('❌ MEETING: Cancel: ${meetingData['clientName']}');
    Get.snackbar(
      'Meeting Cancelled',
      'Meeting cancelled successfully',
      backgroundColor: const Color(0xFFF44336),
      colorText: Colors.white,
    );
  }

  void _showDeleteConfirmation(Map<String, dynamic> meetingData) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Meeting'),
        content: Text(
          'Are you sure you want to delete this meeting with ${meetingData['clientName']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteMeeting(meetingData);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF44336),
            ),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _deleteMeeting(Map<String, dynamic> meetingData) {
    debugPrint('🗑️ MEETING: Delete: ${meetingData['clientName']}');
    Get.snackbar(
      'Meeting Deleted',
      'Meeting deleted successfully',
      backgroundColor: const Color(0xFFF44336),
      colorText: Colors.white,
    );
  }

  void _onBottomNavTapped(int index) {
    setState(() {
      _selectedTabIndex = index;
    });
    debugPrint('🔄 MEETING: Bottom nav tab $index selected');

    switch (index) {
      case 0:
        debugPrint('🔄 MEETING: Navigate to Dashboard');
        Get.back();
        break;
      case 1:
        debugPrint('🔄 MEETING: Stay on current screen');
        break;
      case 2:
        debugPrint('🔄 MEETING: Navigate to Profile');
        // TODO: Navigate to profile screen
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Meeting'),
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
          title: const Text('Meeting'),
          backgroundColor: const Color(0xFF007C2F),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Failed to load meetings'),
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
        title: Text(_schemaData?['title'] ?? 'Meeting'),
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
                      hintText: 'Search meetings...',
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

          // Meetings List
          Expanded(
            child: _filteredMeetings.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No meetings found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredMeetings.length,
                    itemBuilder: (context, index) {
                      final meeting = _filteredMeetings[index];
                      return _buildMeetingCard(meeting);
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
        onPressed: () => _handleAction('onAddMeeting', null),
        backgroundColor: const Color(0xFF007C2F),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildMeetingCard(Map<String, dynamic> meeting) {
    Color statusColor = _getStatusColor(meeting['status'] ?? '');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row with Lead ID and Meeting ID
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lead ID: ${meeting['leadId'] ?? 'N/A'}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      'Meeting ID: ${meeting['id'] ?? 'N/A'}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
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
                    meeting['status'] ?? 'N/A',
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

            // Client name and title
            Text(
              meeting['clientName'] ?? 'N/A',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              meeting['title'] ?? 'N/A',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 8),

            // Date and time
            Row(
              children: [
                const Icon(Icons.schedule, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '${meeting['date'] ?? 'N/A'} - ${meeting['time'] ?? 'N/A'}',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 4),

            // Location
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    meeting['location'] ?? 'N/A',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),

            // Meeting type and priority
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
                    meeting['type'] ?? 'N/A',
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
                      meeting['priority'] ?? '',
                    ).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    meeting['priority'] ?? 'N/A',
                    style: TextStyle(
                      fontSize: 12,
                      color: _getPriorityColor(meeting['priority'] ?? ''),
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
                    onPressed: () => _handleAction('onMeetingView', meeting),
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
                    onPressed: () => _handleAction('onMeetingEdit', meeting),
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
                    onPressed: () => _handleAction('onMeetingStatus', meeting),
                    icon: const Icon(Icons.more_horiz, size: 16),
                    label: Text(_getStatusButtonLabel(meeting['status'] ?? '')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: statusColor,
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
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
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

  String _getStatusButtonLabel(String status) {
    switch (status.toLowerCase()) {
      case 'scheduled':
        return 'Scheduled';
      case 'pending':
        return 'Pending';
      case 'confirmed':
        return 'Confirmed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Status';
    }
  }
}
