# Role-Based Activity Screens Implementation Guide

**Version**: 1.0  
**Date**: December 22, 2024  
**Target**: Phase 2 Development Team

---

## 🎯 OVERVIEW

This guide establishes comprehensive rules and standards for implementing role-based activity screens in the CrackTech application, building upon the successfully audited authentication system.

---

## 🏗️ ARCHITECTURE STANDARDS

### 1. Hybrid SDUI Implementation Rules

#### **Mandatory Requirements**
Every activity screen MUST implement the following Hybrid SDUI pattern:

```dart
class {Role}{Activity}Screen extends StatefulWidget {
  // 1. Schema Loading with Fallback
  Future<void> _loadUISchema() async {
    try {
      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/ui/{role}_{activity}'),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 3));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _uiSchema = data;
          _isLoading = false;
        });
        return;
      }
    } catch (e) {
      debugPrint('Backend unavailable, using fallback: $e');
    }
    
    // 2. Mandatory Fallback
    setState(() {
      _uiSchema = _getFallbackSchema();
      _isLoading = false;
    });
  }
}
```

#### **Performance Requirements**
- Schema loading: <100ms
- Data fetching: <500ms
- Screen transitions: <300ms
- Offline functionality: Core features available

### 2. File Structure Standards

#### **Frontend Organization**
```
frontend/lib/screens/
├── auth/                          # Authentication screens (existing)
│   ├── role_selection_screen.dart
│   ├── login_screen.dart
│   ├── signup_screen.dart
│   └── otp_verification_screen.dart
├── field_executive/               # Field Executive screens
│   ├── field_executive_dashboard_screen.dart
│   ├── field_executive_tasks_screen.dart
│   ├── field_executive_reports_screen.dart
│   └── field_executive_profile_screen.dart
├── delivery_person/               # Delivery Person screens
│   ├── delivery_person_dashboard_screen.dart
│   ├── delivery_person_orders_screen.dart
│   ├── delivery_person_navigation_screen.dart
│   └── delivery_person_profile_screen.dart
└── sales_person/                  # Sales Person screens
    ├── sales_person_dashboard_screen.dart
    ├── sales_person_leads_screen.dart
    ├── sales_person_analytics_screen.dart
    └── sales_person_profile_screen.dart
```

#### **Backend Endpoint Structure**
```
backend/routes/api.php:
// UI Schema Endpoints
Route::get('/ui/{role}_dashboard', 'UIController@{role}Dashboard');
Route::get('/ui/{role}_tasks', 'UIController@{role}Tasks');
Route::get('/ui/{role}_profile', 'UIController@{role}Profile');

// Data API Endpoints  
Route::middleware('auth:api')->group(function () {
    Route::get('/data/{role}/dashboard', '{Role}Controller@dashboard');
    Route::get('/data/{role}/activities', '{Role}Controller@activities');
    Route::post('/data/{role}/update', '{Role}Controller@update');
});
```

---

## 👥 ROLE-SPECIFIC IMPLEMENTATION RULES

### 1. Field Executive (Role ID: 1)

#### **Core Activities**
```dart
// Required Screens
- field_executive_dashboard_screen.dart    // Task overview, daily summary
- field_executive_tasks_screen.dart        // Task management, customer visits
- field_executive_reports_screen.dart      // Daily reports, photo uploads
- field_executive_profile_screen.dart      // Expertise, availability status

// Navigation Routes
'/field_executive/dashboard'
'/field_executive/tasks'
'/field_executive/reports'  
'/field_executive/profile'
```

#### **Data Requirements**
```json
{
  "dashboard": {
    "today_tasks": 5,
    "completed_tasks": 3,
    "pending_visits": 2,
    "travel_distance": "45 km"
  },
  "tasks": [
    {
      "id": 1,
      "customer_name": "ABC Company",
      "task_type": "CCTV Installation",
      "priority": "high",
      "scheduled_time": "2024-12-22 10:00:00",
      "location": {...},
      "status": "pending"
    }
  ]
}
```

#### **UI Schema Example**
```json
{
  "type": "screen",
  "title": "Field Executive Dashboard",
  "role_id": 1,
  "body": {
    "type": "column",
    "children": [
      {
        "type": "stats_cards",
        "data": "dashboard.stats"
      },
      {
        "type": "task_list",
        "data": "dashboard.recent_tasks",
        "actions": ["view", "update_status", "navigate"]
      }
    ]
  }
}
```

### 2. Delivery Person (Role ID: 2)

#### **Core Activities**
```dart
// Required Screens
- delivery_person_dashboard_screen.dart    // Order queue, route overview
- delivery_person_orders_screen.dart       // Order management, status updates
- delivery_person_navigation_screen.dart   // GPS tracking, route optimization
- delivery_person_profile_screen.dart      // License info, vehicle details

// Navigation Routes
'/delivery_person/dashboard'
'/delivery_person/orders'
'/delivery_person/navigation'
'/delivery_person/profile'
```

#### **Data Requirements**
```json
{
  "dashboard": {
    "pending_deliveries": 8,
    "completed_today": 12,
    "total_distance": "120 km",
    "estimated_completion": "18:30"
  },
  "orders": [
    {
      "id": 101,
      "order_number": "ORD-2024-001",
      "pickup_address": {...},
      "delivery_address": {...},
      "customer_phone": "+919876543210",
      "priority": "urgent",
      "status": "in_transit"
    }
  ]
}
```

### 3. Sales Person (Role ID: 3)

#### **Core Activities**
```dart
// Required Screens
- sales_person_dashboard_screen.dart       // Sales pipeline, targets
- sales_person_leads_screen.dart           // Lead management, follow-ups
- sales_person_analytics_screen.dart       // Performance metrics, reports
- sales_person_profile_screen.dart         // Targets, territories

// Navigation Routes
'/sales_person/dashboard'
'/sales_person/leads'
'/sales_person/analytics'
'/sales_person/profile'
```

#### **Data Requirements**
```json
{
  "dashboard": {
    "monthly_target": 500000,
    "achieved_sales": 350000,
    "active_leads": 25,
    "conversion_rate": "68%"
  },
  "leads": [
    {
      "id": 201,
      "company_name": "Tech Solutions Ltd",
      "contact_person": "John Manager",
      "phone": "+919876543210",
      "lead_value": 150000,
      "status": "qualified",
      "next_follow_up": "2024-12-23 14:00:00"
    }
  ]
}
```

---

## 🔐 PERMISSION & SECURITY RULES

### 1. Role-Based Access Control

#### **Permission Matrix**
```dart
class RolePermissions {
  static const Map<int, List<String>> permissions = {
    1: [ // Field Executive
      'view_own_tasks',
      'update_task_status', 
      'upload_reports',
      'view_customer_details'
    ],
    2: [ // Delivery Person
      'view_assigned_orders',
      'update_delivery_status',
      'access_navigation',
      'contact_customers'
    ],
    3: [ // Sales Person
      'view_leads',
      'create_leads',
      'update_lead_status',
      'view_sales_analytics'
    ]
  };
}
```

#### **Route Protection**
```dart
class RoleGuard {
  static bool canAccess(int userRoleId, String route) {
    final rolePrefix = _getRolePrefix(userRoleId);
    return route.startsWith('/$rolePrefix/');
  }
  
  static String _getRolePrefix(int roleId) {
    switch (roleId) {
      case 1: return 'field_executive';
      case 2: return 'delivery_person'; 
      case 3: return 'sales_person';
      default: throw UnauthorizedException('Invalid role');
    }
  }
}
```

### 2. Data Isolation Rules

#### **User Data Filtering**
```sql
-- Field Executive: Only own tasks
SELECT * FROM tasks WHERE assigned_user_id = ? AND user_role_id = 1;

-- Delivery Person: Only assigned orders
SELECT * FROM orders WHERE delivery_person_id = ? AND status IN ('assigned', 'in_transit');

-- Sales Person: Only own territory leads
SELECT * FROM leads WHERE sales_person_id = ? OR territory_id IN (SELECT territory_id FROM user_territories WHERE user_id = ?);
```

---

## 📱 UI/UX IMPLEMENTATION STANDARDS

### 1. Design System Compliance

#### **Color Scheme (Role-Based)**
```dart
class RoleColors {
  static const Map<int, Color> primaryColors = {
    1: Color(0xFF2196F3), // Field Executive - Blue
    2: Color(0xFF4CAF50), // Delivery Person - Green  
    3: Color(0xFFFF9800), // Sales Person - Orange
  };
}
```

#### **Component Library**
```dart
// Role-specific dashboard cards
class RoleDashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final int roleId;
  
  @override
  Widget build(BuildContext context) {
    return Card(
      color: RoleColors.primaryColors[roleId],
      child: // Implementation
    );
  }
}
```

### 2. Navigation Patterns

#### **Bottom Navigation (Role-Specific)**
```dart
class RoleBottomNavigation extends StatelessWidget {
  final int roleId;
  
  List<BottomNavigationBarItem> _getNavItems() {
    switch (roleId) {
      case 1: return [
        BottomNavigationBarItem(icon: Icons.dashboard, label: 'Dashboard'),
        BottomNavigationBarItem(icon: Icons.task, label: 'Tasks'),
        BottomNavigationBarItem(icon: Icons.report, label: 'Reports'),
        BottomNavigationBarItem(icon: Icons.person, label: 'Profile'),
      ];
      case 2: return [
        BottomNavigationBarItem(icon: Icons.dashboard, label: 'Dashboard'),
        BottomNavigationBarItem(icon: Icons.local_shipping, label: 'Orders'),
        BottomNavigationBarItem(icon: Icons.navigation, label: 'Navigate'),
        BottomNavigationBarItem(icon: Icons.person, label: 'Profile'),
      ];
      case 3: return [
        BottomNavigationBarItem(icon: Icons.dashboard, label: 'Dashboard'),
        BottomNavigationBarItem(icon: Icons.people, label: 'Leads'),
        BottomNavigationBarItem(icon: Icons.analytics, label: 'Analytics'),
        BottomNavigationBarItem(icon: Icons.person, label: 'Profile'),
      ];
    }
  }
}
```

---

## 🧪 TESTING REQUIREMENTS

### 1. Unit Testing Standards

#### **Required Test Coverage**
- Schema loading and fallback: 100%
- Role permission validation: 100%
- Data filtering and isolation: 100%
- Navigation and routing: 100%

#### **Test Structure**
```dart
// Example test file: test/screens/field_executive_dashboard_test.dart
group('Field Executive Dashboard', () {
  testWidgets('loads schema from backend', (tester) async {
    // Test implementation
  });
  
  testWidgets('falls back to local schema when backend unavailable', (tester) async {
    // Test implementation
  });
  
  testWidgets('displays role-specific data only', (tester) async {
    // Test implementation
  });
});
```

### 2. Integration Testing

#### **End-to-End User Journeys**
```dart
// Test complete user journey for each role
testWidgets('Field Executive complete workflow', (tester) async {
  // 1. Login as Field Executive
  // 2. Navigate to dashboard
  // 3. View tasks
  // 4. Update task status
  // 5. Submit report
  // 6. Verify data persistence
});
```

---

## 📋 IMPLEMENTATION CHECKLIST

### Phase 2A: Foundation (Week 1-2)
- [ ] Create role-specific screen directories
- [ ] Implement base classes for Hybrid SDUI screens
- [ ] Set up role-based navigation system
- [ ] Create permission management system
- [ ] Establish testing framework

### Phase 2B: Dashboard Implementation (Week 3-4)
- [ ] Field Executive dashboard screen
- [ ] Delivery Person dashboard screen  
- [ ] Sales Person dashboard screen
- [ ] Backend API endpoints for dashboard data
- [ ] UI schema endpoints for all dashboards

### Phase 2C: Activity Screens (Week 5-8)
- [ ] Task management screens (Field Executive)
- [ ] Order management screens (Delivery Person)
- [ ] Lead management screens (Sales Person)
- [ ] Profile management screens (All roles)
- [ ] Comprehensive testing and validation

### Phase 2D: Advanced Features (Week 9-10)
- [ ] Offline synchronization
- [ ] Push notifications
- [ ] Real-time updates
- [ ] Performance optimization
- [ ] Production deployment preparation

---

**Document Status**: Ready for Implementation  
**Next Review**: After Phase 2A Completion  
**Approval Required**: Technical Lead, Product Owner
