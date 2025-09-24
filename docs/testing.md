# CrackTech Testing Guide

## Overview
This document provides comprehensive testing procedures for the CrackTech role-based authentication system with Hybrid SDUI architecture.

## Testing Environment Setup

### Prerequisites
- Backend server running on `http://localhost:8000`
- Flutter app running on Android emulator
- Network connectivity for backend communication
- Test data loaded in mock database

### Test Data
```
Field Executive (role_id: 1):
- +919876543210 (John Doe, john@example.com)
- +919876543211 (Jane Smith, jane@example.com)

Delivery Person (role_id: 2):
- +919876543220 (Mike Wilson, mike@example.com)
- +919876543221 (Sarah Johnson, sarah@example.com)

Sales Person (role_id: 3):
- +919876543230 (David Brown, david@example.com)
- +919876543231 (Lisa Davis, lisa@example.com)

Mock OTP: 123456 (for all verifications)
```

## Manual Testing Procedures

### 1. Role Selection Screen Testing

#### Test Case 1.1: Screen Loading
**Objective**: Verify role selection screen loads correctly
**Steps**:
1. Launch the CrackTech app
2. Observe the loading state
3. Verify screen displays after loading

**Expected Results**:
- Loading indicator appears briefly
- Screen displays "Select your Service role" title
- Three role buttons are visible and clickable
- UI matches design specifications

**Pass Criteria**:
- ✅ Screen loads within 3 seconds
- ✅ All UI elements are properly positioned
- ✅ No console errors in debug logs

#### Test Case 1.2: Backend Schema Loading
**Objective**: Verify dynamic schema loading from backend
**Steps**:
1. Ensure backend server is running
2. Launch app and observe console logs
3. Check for successful schema loading message

**Expected Results**:
- Console shows: "✅ ROLE_SELECTION: Successfully loaded schema from backend"
- UI displays dynamic content from backend
- Role list includes all configured roles

#### Test Case 1.3: Fallback Schema Loading
**Objective**: Verify fallback mechanism when backend unavailable
**Steps**:
1. Stop backend server
2. Launch app or hot restart
3. Observe fallback behavior

**Expected Results**:
- Console shows: "⚠️ ROLE_SELECTION: Backend unavailable, using fallback"
- App continues to function with local schema
- All role buttons remain functional

#### Test Case 1.4: Role Navigation
**Objective**: Verify navigation to role-specific login screens
**Steps**:
1. Tap "Field Executive" button
2. Verify navigation to field login screen
3. Repeat for "Delivery Person" and "Sales Person"

**Expected Results**:
- Navigation occurs immediately
- Correct login screen loads for each role
- Role name is displayed correctly on login screen

### 2. Login Screen Testing

#### Test Case 2.1: UI Rendering
**Objective**: Verify login screen displays correctly
**Steps**:
1. Navigate to any role login screen
2. Verify all UI elements are present
3. Check form field functionality

**Expected Results**:
- "Welcome Back!" title displayed
- Role name shown in green color
- Country code field shows "+91"
- Phone number field accepts input
- Login button is enabled when form is valid

#### Test Case 2.2: Form Validation
**Objective**: Verify phone number validation
**Steps**:
1. Enter invalid phone numbers:
   - Empty field
   - Less than 10 digits
   - Non-numeric characters
2. Attempt to submit form
3. Verify validation messages

**Expected Results**:
- Validation errors displayed for invalid inputs
- Login button disabled for invalid forms
- Error messages are user-friendly

#### Test Case 2.3: Existing User Login
**Objective**: Verify login flow for existing users
**Steps**:
1. Enter existing user phone: +919876543210
2. Select Field Executive role
3. Tap Login button
4. Observe navigation to OTP screen

**Expected Results**:
- Loading indicator appears during API call
- Success navigation to OTP verification
- OTP token passed correctly
- Console shows successful API response

#### Test Case 2.4: New User Redirect
**Objective**: Verify redirect to signup for new users
**Steps**:
1. Enter non-existing phone: +919999999999
2. Tap Login button
3. Observe error message and auto-redirect

**Expected Results**:
- "You have to sign up first" message appears
- Auto-navigation to signup screen after 2 seconds
- Phone number pre-filled in signup form

### 3. OTP Verification Testing

#### Test Case 3.1: OTP Input Functionality
**Objective**: Verify OTP input fields work correctly
**Steps**:
1. Navigate to OTP verification screen
2. Enter digits in OTP fields
3. Verify auto-focus behavior

**Expected Results**:
- Auto-focus moves to next field after entering digit
- Backspace moves to previous field
- All 6 fields accept only numeric input

#### Test Case 3.2: Successful OTP Verification
**Objective**: Verify successful OTP verification flow
**Steps**:
1. Enter correct OTP: 123456
2. Observe auto-verification
3. Verify navigation to location screen

**Expected Results**:
- Auto-verification triggers when 6th digit entered
- Success message appears
- Navigation to location/dashboard screen
- User data passed correctly

#### Test Case 3.3: Invalid OTP Handling
**Objective**: Verify error handling for invalid OTP
**Steps**:
1. Enter incorrect OTP: 111111
2. Observe error handling
3. Verify retry functionality

**Expected Results**:
- Error message: "Invalid OTP. Please try again."
- OTP fields cleared automatically
- Focus returns to first field
- User can retry immediately

#### Test Case 3.4: OTP Timer and Resend
**Objective**: Verify timer countdown and resend functionality
**Steps**:
1. Observe 90-second countdown timer
2. Wait for timer to reach 0
3. Tap "Resend code" link
4. Verify new OTP generation

**Expected Results**:
- Timer counts down from 90 seconds
- Resend link appears when timer reaches 0
- New OTP generated successfully
- Timer resets to 90 seconds

### 4. Signup Screen Testing

#### Test Case 4.1: Form Field Validation
**Objective**: Verify all form fields validate correctly
**Steps**:
1. Test each field with invalid data:
   - Name: Single character
   - Email: Invalid format
   - Phone: Less than 10 digits
   - Aadhaar: Not 12 digits
   - PAN: Invalid format
2. Verify validation messages

**Expected Results**:
- Real-time validation for each field
- Appropriate error messages
- Submit button disabled until all fields valid

#### Test Case 4.2: Role-Specific Fields
**Objective**: Verify role-specific fields appear correctly
**Steps**:
1. Test Field Executive signup:
   - Verify expertise dropdown
   - Verify "Add More" field
2. Test Delivery Person signup:
   - Verify license number field
   - Verify additional file upload buttons
3. Test Sales Person signup:
   - Verify standard fields only

**Expected Results**:
- Correct fields displayed for each role
- Dropdown options populated correctly
- File upload placeholders functional

#### Test Case 4.3: File Upload Placeholders
**Objective**: Verify file upload placeholder functionality
**Steps**:
1. Tap each file upload button
2. Verify "Coming Soon" message appears
3. Test all upload buttons for each role

**Expected Results**:
- "Coming Soon" snackbar appears
- No app crashes or errors
- Buttons remain functional

#### Test Case 4.4: Terms and Conditions
**Objective**: Verify terms checkbox functionality
**Steps**:
1. Fill form completely but leave terms unchecked
2. Attempt to submit
3. Check terms and retry submission

**Expected Results**:
- Submit blocked when terms unchecked
- Error message about accepting terms
- Submission proceeds when terms accepted

#### Test Case 4.5: Successful Signup
**Objective**: Verify complete signup flow
**Steps**:
1. Fill all required fields with valid data
2. Accept terms and conditions
3. Submit form
4. Verify OTP navigation

**Expected Results**:
- Success message appears
- Navigation to OTP verification
- Account created in backend
- OTP token generated

### 5. Network and Error Testing

#### Test Case 5.1: Network Disconnection
**Objective**: Verify app behavior during network issues
**Steps**:
1. Disconnect network during various operations
2. Observe fallback behavior
3. Reconnect and verify recovery

**Expected Results**:
- Graceful fallback to local schemas
- User-friendly error messages
- Automatic recovery when network restored

#### Test Case 5.2: Backend Timeout
**Objective**: Verify timeout handling
**Steps**:
1. Simulate slow backend responses
2. Observe timeout behavior
3. Verify retry mechanisms

**Expected Results**:
- Timeout after 3 seconds for schema loading
- Timeout after 10 seconds for API calls
- Retry options available to user

#### Test Case 5.3: Invalid API Responses
**Objective**: Verify handling of malformed responses
**Steps**:
1. Modify backend to return invalid JSON
2. Test app behavior
3. Verify error handling

**Expected Results**:
- App doesn't crash with invalid responses
- Fallback to local schemas
- Error logged for debugging

### 6. Performance Testing

#### Test Case 6.1: Load Time Measurement
**Objective**: Verify app meets performance benchmarks
**Steps**:
1. Measure app startup time
2. Measure screen transition times
3. Measure API response times

**Expected Results**:
- App startup: < 3 seconds
- Screen transitions: < 300ms
- Schema loading: < 100ms
- API responses: < 200ms

#### Test Case 6.2: Memory Usage
**Objective**: Verify app doesn't have memory leaks
**Steps**:
1. Navigate through all screens multiple times
2. Monitor memory usage
3. Check for memory leaks

**Expected Results**:
- Stable memory usage
- No significant memory growth
- Proper widget disposal

### 7. End-to-End Testing Scenarios

#### Scenario 1: Complete New User Journey
**Steps**:
1. Launch app
2. Select "Field Executive"
3. Enter new phone number
4. Get redirected to signup
5. Complete signup form
6. Verify OTP
7. Reach location screen

**Expected Results**: Seamless flow with no errors

#### Scenario 2: Existing User Login
**Steps**:
1. Launch app
2. Select "Sales Person"
3. Enter existing phone number
4. Verify OTP
5. Reach location screen

**Expected Results**: Quick login flow works correctly

#### Scenario 3: Error Recovery
**Steps**:
1. Start signup process
2. Disconnect network mid-process
3. Reconnect network
4. Complete signup
5. Verify recovery

**Expected Results**: App recovers gracefully from errors

## Automated Testing

### Unit Tests
```dart
// Example test structure
testWidgets('Role selection displays correctly', (WidgetTester tester) async {
  await tester.pumpWidget(MyApp());
  expect(find.text('Select your Service role'), findsOneWidget);
  expect(find.text('Field Executive'), findsOneWidget);
  expect(find.text('Delivery Person'), findsOneWidget);
  expect(find.text('Sales Person'), findsOneWidget);
});
```

### Integration Tests
```dart
// Example integration test
testWidgets('Complete login flow', (WidgetTester tester) async {
  // Test complete user journey
  await tester.pumpWidget(MyApp());
  
  // Select role
  await tester.tap(find.text('Field Executive'));
  await tester.pumpAndSettle();
  
  // Enter phone number
  await tester.enterText(find.byType(TextFormField), '9876543210');
  
  // Submit login
  await tester.tap(find.text('Login'));
  await tester.pumpAndSettle();
  
  // Verify OTP screen
  expect(find.text('Verifying your number'), findsOneWidget);
});
```

## Test Reporting

### Test Results Template
```
Test Case: [ID] - [Name]
Date: [Date]
Tester: [Name]
Environment: [Android Emulator/Device]
Status: [PASS/FAIL]
Notes: [Any observations]
Screenshots: [If applicable]
```

### Bug Report Template
```
Bug ID: [Unique ID]
Title: [Brief description]
Severity: [Critical/High/Medium/Low]
Steps to Reproduce:
1. [Step 1]
2. [Step 2]
3. [Step 3]

Expected Result: [What should happen]
Actual Result: [What actually happened]
Environment: [Device/OS/App version]
Screenshots: [Attach if applicable]
```

## Regression Testing

### Before Each Release
1. Run complete manual test suite
2. Verify all critical user journeys
3. Test on multiple device types
4. Validate performance benchmarks
5. Check error handling scenarios

### Continuous Testing
1. Daily smoke tests on main features
2. Weekly full regression testing
3. Performance monitoring
4. User feedback analysis

## Conclusion

This testing guide ensures the CrackTech application maintains high quality and reliability across all user scenarios. Regular execution of these tests helps identify issues early and maintains user satisfaction.
