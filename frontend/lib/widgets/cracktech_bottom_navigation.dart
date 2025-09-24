import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../screens/leads_screen.dart';
import '../screens/follow_up_screen.dart';
import '../screens/meeting_screen.dart';
import '../screens/profile_screen.dart';

class CrackTechBottomNavigation extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onTabSelected;
  final bool showMoreExpansion;

  const CrackTechBottomNavigation({
    super.key,
    this.selectedIndex = 0,
    required this.onTabSelected,
    this.showMoreExpansion = true,
  });

  @override
  State<CrackTechBottomNavigation> createState() =>
      _CrackTechBottomNavigationState();
}

class _CrackTechBottomNavigationState extends State<CrackTechBottomNavigation> {
  bool _isMoreExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE0E0E0))),
      ),
      child: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _isMoreExpanded && widget.showMoreExpansion
              ? _buildExpandedMoreSection()
              : _buildMainNavigation(),
        ),
      ),
    );
  }

  Widget _buildMainNavigation() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildNavItem(
          icon: Icons.home,
          label: 'Home',
          index: 0,
          isSelected: widget.selectedIndex == 0,
        ),
        _buildNavItem(
          icon: Icons.more_horiz,
          label: 'More',
          index: 1,
          isSelected: widget.selectedIndex == 1,
        ),
        _buildNavItem(
          icon: Icons.person,
          label: 'Profile',
          index: 2,
          isSelected: widget.selectedIndex == 2,
        ),
      ],
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => _onNavItemTapped(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected
                ? const Color(0xFF007C2F)
                : const Color(0xFF666666),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isSelected
                  ? const Color(0xFF007C2F)
                  : const Color(0xFF666666),
              fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedMoreSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildMoreItem(Icons.people, 'Leads'),
        _buildMoreItem(Icons.calendar_today, 'Follow-Up'),
        _buildMoreItem(Icons.trending_down, 'Less'),
        _buildMoreItem(Icons.handshake, 'Meeting'),
        _buildMoreItem(Icons.description, 'Quotation'),
      ],
    );
  }

  Widget _buildMoreItem(IconData icon, String label) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          debugPrint('🔄 BOTTOM_NAV: $label tapped');

          // Handle "Less" tap to contract the navigation
          if (label == 'Less') {
            setState(() {
              _isMoreExpanded = false;
            });
            debugPrint('🔄 BOTTOM_NAV: Navigation contracted');
          } else {
            // Handle navigation for other more items
            debugPrint('🔄 BOTTOM_NAV: Navigate to $label');
            _handleMoreItemNavigation(label);
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF007C2F), size: 20),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Color(0xFF666666)),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _handleMoreItemNavigation(String label) {
    switch (label) {
      case 'Leads':
        Get.to(() => const LeadsScreen());
        break;
      case 'Follow-Up':
        debugPrint('🔄 BOTTOM_NAV: Navigating to Follow-Up screen');
        Get.to(() => const FollowUpScreen());
        break;
      case 'Meeting':
        debugPrint('🔄 BOTTOM_NAV: Navigating to Meeting screen');
        Get.to(() => const MeetingScreen());
        break;
      case 'Quotation':
        // TODO: Navigate to Quotation screen
        debugPrint('🔄 BOTTOM_NAV: Quotation navigation not implemented yet');
        break;
      default:
        debugPrint('🔄 BOTTOM_NAV: Unknown navigation item: $label');
    }
  }

  void _onNavItemTapped(int index) {
    setState(() {
      // Toggle More expansion when More tab is tapped and expansion is enabled
      if (index == 1 && widget.showMoreExpansion) {
        _isMoreExpanded = !_isMoreExpanded;
      } else {
        _isMoreExpanded = false;
      }
    });

    debugPrint('🔄 BOTTOM_NAV: Tab $index selected');

    // Handle direct navigation for specific tabs
    if (index == 2) {
      debugPrint('🔄 BOTTOM_NAV: Navigating to Profile screen');
      Get.to(() => const ProfileScreen());
    }

    // Call the parent callback
    widget.onTabSelected(index);
  }
}
