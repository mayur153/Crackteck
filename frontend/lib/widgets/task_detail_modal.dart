import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TaskDetailModal extends StatelessWidget {
  final Map<String, dynamic> taskData;

  const TaskDetailModal({
    super.key,
    required this.taskData,
  });

  static void show(Map<String, dynamic> taskData) {
    Get.dialog(
      TaskDetailModal(taskData: taskData),
      barrierDismissible: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildDetailRows(),
            const SizedBox(height: 24),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final leadId = taskData['leadId'] as String? ?? 'L-001';
    final name = taskData['name'] as String? ?? 'Khushi Yadav';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Lead ID',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF666666),
              ),
            ),
            const Spacer(),
            Text(
              leadId,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              'Name',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF666666),
              ),
            ),
            const Spacer(),
            Text(
              name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailRows() {
    final details = [
      {'label': 'Number', 'value': taskData['contactNumber'] as String? ?? '+91 **** ** ****'},
      {'label': 'Company Name', 'value': taskData['companyName'] as String? ?? 'ABCD Ltd'},
      {'label': 'Industry', 'value': taskData['industry'] as String? ?? 'Pharma'},
      {'label': 'Email', 'value': taskData['email'] as String? ?? 'example@.com'},
      {'label': 'Budget range', 'value': taskData['budgetRange'] as String? ?? '50k'},
      {'label': 'Source', 'value': taskData['source'] as String? ?? 'Website'},
      {'label': 'Requirement', 'value': taskData['requirement'] as String? ?? 'CCTV'},
      {'label': 'Lead Status', 'value': taskData['leadStatus'] as String? ?? 'Hot'},
      {'label': 'Type', 'value': taskData['type'] as String? ?? 'Non-AMC'},
      {'label': 'Urgency', 'value': taskData['urgency'] as String? ?? 'High'},
    ];

    return Column(
      children: details.map<Widget>((detail) {
        return _buildDetailRow(
          detail['label']!,
          detail['value']!,
          isUrgent: detail['label'] == 'Urgency' && detail['value'] == 'High',
        );
      }).toList(),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isUrgent = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF666666),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isUrgent ? Colors.red : const Color(0xFF1A1A1A),
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Address section
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Address',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF666666),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                taskData['address'] as String? ?? 
                'Office No 501, 5th Floor, Ghanshyam Enclave, New Link Rd, Kandivali, Kandivali West, Mumbai, Maharashtra 400067',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF1A1A1A),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Action buttons
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  debugPrint('📞 TASK_MODAL: Call button tapped');
                  // TODO: Handle call action
                },
                icon: const Icon(Icons.phone, size: 18),
                label: const Text('Call'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007C2F),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  debugPrint('💬 TASK_MODAL: Chat button tapped');
                  // TODO: Handle chat action
                },
                icon: const Icon(Icons.chat, size: 18),
                label: const Text('Chat'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007C2F),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  debugPrint('✏️ TASK_MODAL: Edit button tapped');
                  // TODO: Handle edit action
                },
                icon: const Icon(Icons.edit, size: 18),
                label: const Text('Edit'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFF9800),
                  side: const BorderSide(color: Color(0xFFFF9800)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  debugPrint('🗑️ TASK_MODAL: Delete button tapped');
                  // TODO: Handle delete action
                },
                icon: const Icon(Icons.delete, size: 18),
                label: const Text('Delete'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
