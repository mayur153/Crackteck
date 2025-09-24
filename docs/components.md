# CrackTech Component Documentation

## Overview
This document provides detailed documentation for all components implemented in the CrackTech Hybrid SDUI architecture.

## Screen Components

### 1. RoleSelectionScreen

**File**: `frontend/lib/screens/role_selection_screen.dart`

**Purpose**: Entry point screen allowing users to select their role (Field Executive, Delivery Person, Sales Person).

**Features**:
- Hybrid SDUI implementation with backend schema loading
- Fallback to local schema when backend unavailable
- Smooth animations and transitions
- Role-based navigation with parameter passing

**Schema Structure**:
```json
{
  "type": "screen",
  "title": "Select your Service role",
  "subtitle": "Choose your role to continue with the app",
  "roles": [
    {
      "id": "field_executive",
      "role_id": 1,
      "name": "Field Executive",
      "description": "Manage field operations and customer visits",
      "icon": "work",
      "color": "#4CAF50"
    }
  ]
}
```

**Key Methods**:
- `_loadUISchema()`: Loads schema from backend with fallback
- `_handleRoleSelection()`: Handles role selection and navigation
- `_getFallbackSchema()`: Provides local schema when backend unavailable

**Navigation**:
- Field Executive → `/field_login`
- Delivery Person → `/delivery_login`
- Sales Person → `/sales_login`

### 2. LoginScreen

**File**: `frontend/lib/screens/login_screen.dart`

**Purpose**: Universal login screen handling authentication for all three roles.

**Features**:
- Role-specific UI customization
- Phone number validation with country code
- Backend integration for user existence checking
- Auto-redirect to signup for new users

**Constructor Parameters**:
```dart
const LoginScreen({
  super.key,
  required this.roleName,
  required this.roleId,
});
```

**Form Fields**:
- Country Code (dropdown, default: +91)
- Phone Number (10+ digits validation)

**API Integration**:
- Endpoint: `POST /api/auth/login`
- Success: Navigate to OTP verification
- User not found: Auto-redirect to signup

**Validation Rules**:
- Phone number: Minimum 10 digits, numbers only
- Real-time validation with visual feedback

### 3. OTPVerificationScreen

**File**: `frontend/lib/screens/otp_verification_screen.dart`

**Purpose**: Single OTP verification screen for all authentication flows.

**Features**:
- 6-digit OTP input with auto-focus
- 90-second countdown timer
- Resend functionality
- Auto-verification on completion

**Key Components**:
- `_buildOTPFields()`: Creates 6 individual input fields
- `_startTimer()`: Manages countdown timer
- `_verifyOTP()`: Handles OTP verification API call
- `_resendOTP()`: Resends OTP code

**Timer Management**:
```dart
Timer.periodic(const Duration(seconds: 1), (timer) {
  if (_secondsRemaining > 0) {
    setState(() => _secondsRemaining--);
  } else {
    timer.cancel();
    setState(() => _canResend = true);
  }
});
```

**Auto-Verification**:
- Triggers when 6th digit is entered
- Validates OTP format before API call
- Provides immediate feedback

### 4. SignupScreen

**File**: `frontend/lib/screens/signup_screen.dart`

**Purpose**: Role-specific signup screen with dynamic form fields.

**Features**:
- Role-based form field generation
- Comprehensive form validation
- File upload placeholders
- Terms and conditions requirement

**Role-Specific Fields**:

**Common Fields (All Roles)**:
- Name (text validation)
- Phone Number (pre-filled from login)
- Email (email format validation)
- Address (multiline text)
- Aadhaar Card Number (12-digit validation)
- PAN Card Number (10-character alphanumeric)

**Field Executive Additional**:
- Expertise (dropdown: CCTV Expert, Laptop Expert, PC Expert)
- Add More (optional text field)

**Delivery Person Additional**:
- License Number (text validation)

**File Upload Sections**:
- Upload Aadhaar Card (placeholder)
- Upload PAN Card (placeholder)
- Upload License Front/Back (Delivery Person only)

**Validation Implementation**:
```dart
String? _validateField(String? value, String fieldType) {
  switch (fieldType) {
    case 'name':
      return value?.length < 2 ? 'Name must be at least 2 characters' : null;
    case 'email':
      return !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value ?? '') 
        ? 'Please enter a valid email' : null;
    case 'aadhaar':
      return value?.length != 12 ? 'Aadhaar must be exactly 12 digits' : null;
    case 'pan':
      return !RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$').hasMatch(value ?? '')
        ? 'Invalid PAN format' : null;
  }
}
```

### 5. LocationScreen

**File**: `frontend/lib/screens/location_screen.dart`

**Purpose**: Success screen displayed after successful authentication.

**Features**:
- Welcome message with role name
- Success confirmation
- "Coming Soon" placeholder for future features
- Navigation back to role selection

**UI Elements**:
- Success icon (green checkmark)
- Personalized welcome message
- Coming soon notification
- Back to role selection button
- Debug information (in development mode)

## Utility Components

### 1. Form Validation

**Implementation**: Integrated within each screen component

**Validation Types**:
- **Name**: Minimum 2 characters, alphabetic with spaces
- **Email**: Standard email format validation
- **Phone**: 10+ digits, numeric only
- **Aadhaar**: Exactly 12 digits
- **PAN**: Format ABCDE1234F (5 letters, 4 digits, 1 letter)
- **Address**: Minimum 10 characters

**Real-time Validation**:
```dart
TextFormField(
  validator: (value) => _validateField(value, 'email'),
  onChanged: (value) => _validateForm(),
  decoration: InputDecoration(
    errorText: _getFieldError('email'),
    border: OutlineInputBorder(),
  ),
)
```

### 2. Network Service

**Implementation**: HTTP client with error handling

**Base Configuration**:
```dart
static const String baseUrl = 'http://10.0.2.2:8000/api';
static const Duration timeout = Duration(seconds: 10);

static Future<http.Response> post(String endpoint, Map<String, dynamic> data) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    ).timeout(timeout);
    return response;
  } catch (e) {
    throw NetworkException('Network error: $e');
  }
}
```

### 3. Schema Loading Service

**Implementation**: Hybrid SDUI schema management

**Schema Loading Pattern**:
```dart
Future<Map<String, dynamic>> loadSchema(String schemaName) async {
  try {
    // Try backend first
    final response = await http.get(
      Uri.parse('$baseUrl/ui/$schemaName'),
      headers: {'Accept': 'application/json'},
    ).timeout(const Duration(seconds: 3));

    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
  } catch (e) {
    debugPrint('Backend unavailable: $e');
  }
  
  // Fallback to local schema
  return _getLocalSchema(schemaName);
}
```

## Navigation Components

### 1. Route Configuration

**File**: `frontend/lib/main.dart`

**Route Structure**:
```dart
getPages: [
  GetPage(name: '/', page: () => const RoleSelectionScreen()),
  
  // Login screens
  GetPage(name: '/field_login', page: () => const LoginScreen(roleName: 'Field Executive', roleId: 1)),
  GetPage(name: '/delivery_login', page: () => const LoginScreen(roleName: 'Delivery Person', roleId: 2)),
  GetPage(name: '/sales_login', page: () => const LoginScreen(roleName: 'Sales Person', roleId: 3)),
  
  // Signup screens
  GetPage(name: '/field_signup', page: () => const SignupScreen(roleName: 'Field Executive', roleId: 1)),
  GetPage(name: '/delivery_signup', page: () => const SignupScreen(roleName: 'Delivery Person', roleId: 2)),
  GetPage(name: '/sales_signup', page: () => const SignupScreen(roleName: 'Sales Person', roleId: 3)),
  
  // Common screens
  GetPage(name: '/otp_verification', page: () => const OTPVerificationScreen()),
  GetPage(name: '/location', page: () => const LocationScreen()),
],
```

### 2. Parameter Passing

**Implementation**: GetX parameter system

**Example Usage**:
```dart
// Navigation with parameters
Get.toNamed('/field_login', parameters: {
  'role_id': '1',
  'role_name': 'Field Executive'
});

// Parameter retrieval
final roleName = Get.parameters['role_name'] ?? 'User';
final roleId = int.tryParse(Get.parameters['role_id'] ?? '1') ?? 1;
```

## State Management

### 1. GetX Controllers

**Implementation**: Reactive state management

**Example Controller**:
```dart
class AuthController extends GetxController {
  final _isLoading = false.obs;
  final _currentUser = Rxn<User>();
  
  bool get isLoading => _isLoading.value;
  User? get currentUser => _currentUser.value;
  
  Future<void> login(String phone, int roleId) async {
    _isLoading.value = true;
    try {
      // API call
      final response = await AuthService.login(phone, roleId);
      // Handle response
    } finally {
      _isLoading.value = false;
    }
  }
}
```

### 2. Local State Management

**Implementation**: StatefulWidget with setState

**Pattern**:
```dart
class _ScreenState extends State<Screen> {
  bool _isLoading = true;
  Map<String, dynamic>? _uiSchema;
  final _formKey = GlobalKey<FormState>();
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  void _loadData() async {
    setState(() => _isLoading = true);
    // Load data
    setState(() {
      _uiSchema = data;
      _isLoading = false;
    });
  }
}
```

## Error Handling Components

### 1. Network Error Handling

**Implementation**: Try-catch with fallback mechanisms

**Pattern**:
```dart
try {
  final response = await apiCall();
  // Handle success
} on TimeoutException {
  _showError('Request timed out. Please try again.');
} on SocketException {
  _showError('No internet connection.');
} catch (e) {
  _showError('An unexpected error occurred.');
}
```

### 2. User Feedback

**Implementation**: GetX snackbars and dialogs

**Success Message**:
```dart
Get.snackbar(
  'Success',
  'Operation completed successfully',
  backgroundColor: Colors.green,
  colorText: Colors.white,
  duration: const Duration(seconds: 3),
);
```

**Error Message**:
```dart
Get.snackbar(
  'Error',
  errorMessage,
  backgroundColor: Colors.red,
  colorText: Colors.white,
  duration: const Duration(seconds: 5),
);
```

## Performance Optimizations

### 1. Widget Optimization

**Const Constructors**:
```dart
const Text(
  'Static text',
  style: TextStyle(fontSize: 16),
)
```

**Builder Patterns**:
```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => ItemWidget(items[index]),
)
```

### 2. Memory Management

**Dispose Controllers**:
```dart
@override
void dispose() {
  _controller.dispose();
  _timer?.cancel();
  super.dispose();
}
```

**Efficient Rebuilds**:
```dart
ValueListenableBuilder<bool>(
  valueListenable: _isLoadingNotifier,
  builder: (context, isLoading, child) {
    return isLoading ? CircularProgressIndicator() : child!;
  },
  child: const StaticWidget(),
)
```

## Testing Components

### 1. Widget Tests

**Example Test**:
```dart
testWidgets('Login screen displays correctly', (WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: LoginScreen(roleName: 'Field Executive', roleId: 1),
    ),
  );
  
  expect(find.text('Welcome Back!'), findsOneWidget);
  expect(find.text('Field Executive'), findsOneWidget);
  expect(find.byType(TextFormField), findsNWidgets(2));
});
```

### 2. Integration Tests

**Example Test**:
```dart
testWidgets('Complete signup flow', (WidgetTester tester) async {
  await tester.pumpWidget(MyApp());
  
  // Navigate to signup
  await tester.tap(find.text('Field Executive'));
  await tester.pumpAndSettle();
  
  // Fill form
  await tester.enterText(find.byKey(Key('name')), 'Test User');
  await tester.enterText(find.byKey(Key('email')), 'test@example.com');
  
  // Submit
  await tester.tap(find.text('Sign Up'));
  await tester.pumpAndSettle();
  
  // Verify navigation
  expect(find.text('Verifying your number'), findsOneWidget);
});
```

## Conclusion

The CrackTech component architecture provides a robust, scalable foundation for the Hybrid SDUI implementation. Each component is designed with reusability, maintainability, and performance in mind, ensuring a smooth user experience across all authentication flows.
