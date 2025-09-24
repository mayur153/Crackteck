import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../widgets/cracktech_bottom_navigation.dart';
import 'new_lead_screen.dart';

class LeadsScreen extends StatefulWidget {
  const LeadsScreen({super.key});

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _schemaData;
  String? _error;
  int _selectedTabIndex = 0;

  // Search and filter state
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<String> _selectedIndustries = [];
  List<String> _selectedStatuses = [];
  List<Map<String, dynamic>> _filteredLeads = [];
  List<Map<String, dynamic>> _allLeads = [];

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
      debugPrint('🔄 LEADS: Loading UI schema from backend...');

      final response = await http
          .get(
            Uri.parse('http://10.0.2.2:8000/api/ui/leads-screen'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('✅ LEADS: Successfully loaded schema from backend');

        setState(() {
          _schemaData = data;
          _isLoading = false;
          _error = null;

          // Extract leads data
          final bodyData = data['body'] as List<dynamic>;
          final leadsSection = bodyData.firstWhere(
            (section) => section['type'] == 'leads_list',
            orElse: () => {'leads': []},
          );
          _allLeads = List<Map<String, dynamic>>.from(
            leadsSection['leads'] ?? [],
          );
          _filteredLeads = List.from(_allLeads);
        });
      } else {
        throw Exception('Failed to load schema: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('! LEADS: Backend unavailable, using fallback: $e');
      _loadFallbackSchema();
    }
  }

  void _loadFallbackSchema() {
    debugPrint('🔄 LEADS: Using fallback schema');

    final fallbackSchema = {
      'type': 'screen',
      'title': 'Leads',
      'appbar': {
        'title': 'Leads',
        'backgroundColor': '#007C2F',
        'foregroundColor': '#FFFFFF',
        'showBackButton': true,
        'actions': [
          {
            'type': 'notification_bell',
            'hasUnread': true,
            'count': 2,
            'action': 'onNotificationTap',
          },
        ],
      },
      'body': [
        {
          'type': 'search_filter_section',
          'searchPlaceholder': 'Search',
          'searchAction': 'onSearchChanged',
          'filterAction': 'onFilterTap',
        },
        {
          'type': 'leads_list',
          'leads': [
            {
              'id': 'L-001',
              'name': 'Khushi Yadav',
              'phone': '+91 **** ** ****',
              'company': 'ABCD Ltd',
              'industry': 'Pharma',
              'email': 'khushi@abcdltd.com',
              'urgency': 'High',
              'status': 'New',
              'actions': [
                {'type': 'view', 'label': 'View', 'action': 'onLeadView'},
                {'type': 'edit', 'label': 'Edit', 'action': 'onLeadEdit'},
                {
                  'type': 'confirm',
                  'label': 'Confirmed',
                  'action': 'onLeadConfirm',
                },
              ],
            },
          ],
        },
      ],
    };

    setState(() {
      _schemaData = fallbackSchema;
      _isLoading = false;
      _error = null;

      // Extract leads data
      final bodyData = fallbackSchema['body'] as List<dynamic>;
      final leadsSection = bodyData.firstWhere(
        (section) => section['type'] == 'leads_list',
        orElse: () => {'leads': []},
      );
      _allLeads = List<Map<String, dynamic>>.from(leadsSection['leads'] ?? []);
      _filteredLeads = List.from(_allLeads);
    });
  }

  void _handleAction(String action, [Map<String, dynamic>? data]) {
    debugPrint('🎯 LEADS: Handling action: $action');

    switch (action) {
      case 'onNotificationTap':
        debugPrint('📱 LEADS: Notification tapped');
        // Navigate to notification screen
        break;

      case 'onSearchChanged':
        _handleSearch(_searchController.text);
        break;

      case 'onFilterTap':
        debugPrint('🔍 LEADS: Filter tapped');
        _showFilterDialog();
        break;

      case 'onLeadView':
        debugPrint('👁️ LEADS: View lead tapped');
        if (data != null) {
          _showLeadDetailsModal(data);
        }
        break;

      case 'onLeadEdit':
        debugPrint('✏️ LEADS: Edit lead tapped');
        if (data != null) {
          Get.to(() => NewLeadScreen(leadData: data));
        }
        break;

      case 'onLeadConfirm':
        debugPrint('✅ LEADS: Confirm lead tapped');
        if (data != null) {
          _confirmLead(data);
        }
        break;

      default:
        debugPrint('❓ LEADS: Unknown action: $action');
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
      _filteredLeads = _allLeads.where((lead) {
        // Search filter
        final matchesSearch =
            _searchQuery.isEmpty ||
            lead['name'].toString().toLowerCase().contains(_searchQuery) ||
            lead['company'].toString().toLowerCase().contains(_searchQuery);

        // Industry filter
        final matchesIndustry =
            _selectedIndustries.isEmpty ||
            _selectedIndustries.contains(lead['industry']);

        // Status filter
        final matchesStatus =
            _selectedStatuses.isEmpty ||
            _selectedStatuses.contains(lead['status']);

        return matchesSearch && matchesIndustry && matchesStatus;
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
              title: const Text('Filter Leads'),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Industry Type',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      children:
                          [
                            'Pharma',
                            'Retail',
                            'Manufacturer',
                            'Healthcare',
                          ].map((industry) {
                            return FilterChip(
                              label: Text(industry),
                              selected: _selectedIndustries.contains(industry),
                              onSelected: (selected) {
                                setDialogState(() {
                                  if (selected) {
                                    _selectedIndustries.add(industry);
                                  } else {
                                    _selectedIndustries.remove(industry);
                                  }
                                });
                              },
                            );
                          }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Status',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      children: ['New', 'Lost', 'Qualified', 'Unqualified'].map(
                        (status) {
                          return FilterChip(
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
                          );
                        },
                      ).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text(
                    'Close',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    _applyFilters();
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007C2F),
                  ),
                  child: const Text(
                    'Save',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showLeadDetailsModal(Map<String, dynamic> leadData) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lead Details',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildDetailRow('Lead ID', leadData['id'] ?? ''),
                _buildDetailRow('Name', leadData['name'] ?? ''),
                _buildDetailRow('Number', leadData['phone'] ?? ''),
                _buildDetailRow('Company Name', leadData['company'] ?? ''),
                _buildDetailRow('Industry', leadData['industry'] ?? ''),
                _buildDetailRow('Email', leadData['email'] ?? ''),
                _buildDetailRow('Budget range', leadData['budget'] ?? ''),
                _buildDetailRow('Source', leadData['source'] ?? ''),
                _buildDetailRow('Requirement', leadData['requirement'] ?? ''),
                _buildDetailRow('Lead Status', leadData['status'] ?? ''),
                _buildDetailRow('Type', leadData['type'] ?? ''),
                _buildDetailRow('Urgency', leadData['urgency'] ?? ''),
                if (leadData['address'] != null) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Address',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    leadData['address'],
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _callLead(leadData['phone']),
                        icon: const Icon(Icons.phone, color: Colors.white),
                        label: const Text(
                          'Call',
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF007C2F),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _chatLead(leadData),
                        icon: const Icon(Icons.chat, color: Colors.white),
                        label: const Text(
                          'Chat',
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF007C2F),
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
                          Get.to(() => NewLeadScreen(leadData: leadData));
                        },
                        icon: const Icon(Icons.edit, color: Colors.white),
                        label: const Text(
                          'Edit',
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF9800),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _deleteLead(leadData),
                        icon: const Icon(Icons.delete, color: Colors.white),
                        label: const Text(
                          'Delete',
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF44336),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  void _callLead(String? phoneNumber) {
    debugPrint('📞 LEADS: Calling lead: $phoneNumber');
    // TODO: Implement phone call functionality
    Get.snackbar(
      'Call Lead',
      'Calling $phoneNumber...',
      backgroundColor: const Color(0xFF007C2F),
      colorText: Colors.white,
    );
  }

  void _chatLead(Map<String, dynamic> leadData) {
    debugPrint('💬 LEADS: Chat with lead: ${leadData['name']}');
    // TODO: Navigate to chat screen
    Get.snackbar(
      'Chat Lead',
      'Opening chat with ${leadData['name']}...',
      backgroundColor: const Color(0xFF007C2F),
      colorText: Colors.white,
    );
  }

  void _confirmLead(Map<String, dynamic> leadData) {
    debugPrint('✅ LEADS: Confirming lead: ${leadData['name']}');
    Get.snackbar(
      'Lead Confirmed',
      '${leadData['name']} has been confirmed as a lead',
      backgroundColor: const Color(0xFF007C2F),
      colorText: Colors.white,
    );
  }

  void _deleteLead(Map<String, dynamic> leadData) {
    debugPrint('🗑️ LEADS: Deleting lead: ${leadData['name']}');
    Navigator.of(context).pop(); // Close modal first

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Lead'),
          content: Text('Are you sure you want to delete ${leadData['name']}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Get.snackbar(
                  'Lead Deleted',
                  '${leadData['name']} has been deleted',
                  backgroundColor: const Color(0xFFF44336),
                  colorText: Colors.white,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF44336),
              ),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _onBottomNavTapped(int index) {
    debugPrint('🔄 LEADS: Bottom nav tab $index selected');
    setState(() {
      _selectedTabIndex = index;
    });

    switch (index) {
      case 0:
        debugPrint('🔄 LEADS: Navigate to Home');
        Get.back(); // Go back to dashboard
        break;
      case 1:
        debugPrint('🔄 LEADS: More tab selected');
        // Handle more tab expansion
        break;
      case 2:
        debugPrint('🔄 LEADS: Navigate to Profile');
        // TODO: Navigate to profile screen
        break;
    }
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
          title: const Text('Leads'),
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
                onPressed: _loadUISchema,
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
    final bodyData = _schemaData!['body'] as List<dynamic>;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: _buildAppBar(appbarData),
      body: _buildBody(bodyData),
      bottomNavigationBar: CrackTechBottomNavigation(
        selectedIndex: _selectedTabIndex,
        onTabSelected: _onBottomNavTapped,
        showMoreExpansion: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          debugPrint('➕ LEADS: Add new lead tapped');
          Get.to(() => const NewLeadScreen());
        },
        backgroundColor: const Color(0xFF007C2F),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(Map<String, dynamic> appbarData) {
    final title = appbarData['title'] as String;
    final backgroundColor = Color(
      int.parse(appbarData['backgroundColor'].substring(1), radix: 16) +
          0xFF000000,
    );
    final foregroundColor = Color(
      int.parse(appbarData['foregroundColor'].substring(1), radix: 16) +
          0xFF000000,
    );
    final showBackButton = appbarData['showBackButton'] as bool? ?? false;
    final actions = appbarData['actions'] as List<dynamic>? ?? [];

    return AppBar(
      title: Text(title),
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      automaticallyImplyLeading: showBackButton,
      actions: actions.map<Widget>((actionData) {
        final actionType = actionData['type'] as String;
        if (actionType == 'notification_bell') {
          final hasUnread = actionData['hasUnread'] as bool? ?? false;
          return IconButton(
            onPressed: () => _handleAction('onNotificationTap'),
            icon: Stack(
              children: [
                const Icon(Icons.notifications),
                if (hasUnread)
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
                        minWidth: 12,
                        minHeight: 12,
                      ),
                      child: Text(
                        '${actionData['count'] ?? ''}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      }).toList(),
    );
  }

  Widget _buildBody(List<dynamic> bodyData) {
    return Column(
      children: [
        // Search and Filter Section
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: _handleSearch,
                  decoration: InputDecoration(
                    hintText: 'Search',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF666666),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF007C2F)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => _handleAction('onFilterTap'),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.filter_list,
                    color: Color(0xFF666666),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Leads List
        Expanded(
          child: _filteredLeads.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 64,
                        color: Color(0xFF666666),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No leads found',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF666666),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _filteredLeads.length,
                  itemBuilder: (context, index) {
                    final lead = _filteredLeads[index];
                    return _buildLeadCard(lead);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildLeadCard(Map<String, dynamic> lead) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Lead ID',
                style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
              ),
              Text(
                lead['id'] ?? '',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Name',
                style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
              ),
              Text(
                lead['name'] ?? '',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Number',
                style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
              ),
              Text(
                lead['phone'] ?? '',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Company Name',
                style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
              ),
              Text(
                lead['company'] ?? '',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Industry',
                style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
              ),
              Text(
                lead['industry'] ?? '',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Urgency',
                style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _getUrgencyColor(lead['urgency']),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  lead['urgency'] ?? '',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _handleAction('onLeadView', lead),
                  icon: const Icon(
                    Icons.visibility,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'View',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007C2F),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _handleAction('onLeadEdit', lead),
                  icon: const Icon(Icons.edit, size: 16, color: Colors.white),
                  label: const Text(
                    'Edit',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF9800),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _handleAction('onLeadConfirm', lead),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007C2F),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Confirmed',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getUrgencyColor(String? urgency) {
    switch (urgency?.toLowerCase()) {
      case 'high':
        return const Color(0xFFF44336);
      case 'medium':
        return const Color(0xFFFF9800);
      case 'low':
        return const Color(0xFF4CAF50);
      default:
        return const Color(0xFF666666);
    }
  }
}
