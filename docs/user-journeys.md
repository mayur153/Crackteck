# CrackTech User Journey Documentation

## Overview
This document outlines the complete user journeys for all three roles in the CrackTech application, demonstrating the Hybrid SDUI architecture in action.

## Role Selection Journey

### Entry Point
- **Screen**: Role Selection (`/`)
- **UI Source**: Backend schema (`/api/ui/role_selection`) with local fallback
- **User Action**: Select from 3 available roles

### Flow Diagram
```
[App Launch] → [Role Selection Screen] → [Role-Specific Login]
     ↓                    ↓                       ↓
[Load Schema]    [Display 3 Roles]        [Navigate with Parameters]
     ↓                    ↓                       ↓
[Backend/Fallback]  [User Selection]      [Pass role_id & role_name]
```

### Available Roles
1. **Field Executive** (role_id: 1) → `/field_login`
2. **Delivery Person** (role_id: 2) → `/delivery_login`
3. **Sales Person** (role_id: 3) → `/sales_login`

## Authentication Journey

### 1. Login Flow

#### Step 1: Login Screen
- **Screen**: Role-specific login (e.g., `/field_login`)
- **UI Source**: Backend schema (`/api/ui/field_login`) with local fallback
- **User Input**: Country code (+91 default) + Phone number
- **Validation**: Real-time phone number validation

#### Step 2: Login Processing
```
[Submit Phone] → [API Call] → [User Check] → [Response Handling]
      ↓              ↓            ↓              ↓
[Validate Form] [POST /auth/login] [Database] [Navigate/Error]
```

**Scenario A: User Exists**
```
[User Found] → [Generate OTP] → [Navigate to OTP Screen]
     ↓              ↓                    ↓
[Send OTP]    [Return Token]    [Pass otp_token + role info]
```

**Scenario B: User Not Found**
```
[User Not Found] → [Show Message] → [Auto-Navigate to Signup]
       ↓               ↓                     ↓
[Return Error]   ["Sign up first"]    [Pass phone + role info]
```

#### Step 3: OTP Verification
- **Screen**: OTP Verification (`/otp_verification`)
- **UI Source**: Backend schema (`/api/ui/otp_verification`) with local fallback
- **User Input**: 6-digit OTP code
- **Features**: 
  - Auto-focus between fields
  - 90-second countdown timer
  - Resend functionality
  - Auto-verify on completion

#### Step 4: OTP Processing
```
[Enter OTP] → [Auto/Manual Verify] → [API Call] → [Success/Error]
     ↓              ↓                    ↓            ↓
[6 Digits]    [POST /auth/verify-otp] [Validate] [Navigate/Retry]
```

**Success Flow:**
```
[OTP Valid] → [User Authenticated] → [Navigate to Dashboard]
     ↓              ↓                       ↓
[Clear OTP]   [Store Token]         [/location (Coming Soon)]
```

**Error Flow:**
```
[OTP Invalid] → [Show Error] → [Clear Fields] → [Allow Retry]
      ↓             ↓             ↓              ↓
[Return Error] [Red Snackbar] [Reset Form] [Focus First Field]
```

### 2. Signup Flow

#### Step 1: Signup Screen
- **Screen**: Role-specific signup (e.g., `/field_signup`)
- **UI Source**: Backend schema (`/api/ui/field_signup`) with local fallback
- **Pre-filled**: Phone number from login attempt

#### Step 2: Form Fields by Role

**Common Fields (All Roles):**
1. Name (text validation)
2. Phone Number (pre-filled, country code picker)
3. Email (email validation)
4. Address (multiline text)
5. Aadhaar Card Number (12-digit validation)
6. PAN Card Number (10-character alphanumeric)

**Role-Specific Fields:**

**Field Executive Additional:**
- Expertise (dropdown: CCTV Expert, Laptop Expert, PC Expert)
- Add More (optional text field)

**Delivery Person Additional:**
- License Number (text validation)

**File Upload Sections:**

**All Roles:**
- Upload Aadhaar Card (placeholder)
- Upload PAN Card (placeholder)

**Delivery Person Additional:**
- Upload License Front (placeholder)
- Upload License Back (placeholder)

#### Step 3: Form Validation
```
[Real-time Validation] → [Submit Button State] → [Terms Checkbox]
         ↓                       ↓                     ↓
[Field-by-field]         [Enabled/Disabled]      [Required for Submit]
```

**Validation Rules:**
- Name: Minimum 2 characters
- Phone: 10+ digits, numbers only
- Email: Valid email format
- Address: Minimum 10 characters
- Aadhaar: Exactly 12 digits
- PAN: 10 characters, format ABCDE1234F
- License: Minimum 5 characters (Delivery only)

#### Step 4: Signup Processing
```
[Submit Form] → [Validate All] → [API Call] → [Create Account]
      ↓             ↓              ↓             ↓
[Check Terms] [Client Validation] [POST /auth/signup] [Generate OTP]
```

**Success Flow:**
```
[Account Created] → [Generate OTP] → [Navigate to OTP]
       ↓               ↓                   ↓
[Store User]    [Send OTP Token]    [Verify Phone]
```

## Complete User Journey Examples

### Example 1: New Field Executive User

1. **Role Selection**: Select "Field Executive"
2. **Login Attempt**: Enter phone +919999999999
3. **User Not Found**: See "Sign up first" message
4. **Auto-Navigate**: Redirect to Field Executive signup
5. **Fill Form**: Complete all required fields + expertise
6. **File Uploads**: Click placeholder buttons (coming soon message)
7. **Accept Terms**: Check terms and conditions
8. **Submit**: Create account successfully
9. **OTP Verification**: Enter 123456 (mock OTP)
10. **Success**: Navigate to location screen (coming soon)

### Example 2: Existing Sales Person User

1. **Role Selection**: Select "Sales Person"
2. **Login**: Enter existing phone +919876543230
3. **User Found**: OTP sent automatically
4. **OTP Screen**: Enter 123456
5. **Verification**: Success message
6. **Dashboard**: Navigate to location screen (coming soon)

### Example 3: Delivery Person with Error Recovery

1. **Role Selection**: Select "Delivery Person"
2. **Login**: Enter phone +919876543220
3. **OTP Screen**: Enter wrong OTP 111111
4. **Error**: "Invalid OTP" message, fields cleared
5. **Retry**: Enter correct OTP 123456
6. **Success**: Navigate to location screen

## Error Handling Scenarios

### Network Connectivity Issues
```
[Network Error] → [Show Fallback UI] → [Retry Mechanism]
      ↓               ↓                    ↓
[Offline Mode]  [Local Schemas]      [Background Retry]
```

### Backend Unavailable
```
[Backend Down] → [Fallback Schemas] → [Local Business Logic]
      ↓              ↓                      ↓
[Timeout]      [Static UI]           [Form Validation Only]
```

### Invalid Schema Response
```
[Malformed JSON] → [Default UI] → [Error Logging]
       ↓             ↓              ↓
[Parse Error]   [Fallback Schema] [Debug Info]
```

## Performance Metrics

### Target Performance
- Schema Load Time: < 100ms
- API Response Time: < 200ms
- Screen Transition: < 300ms
- Form Validation: < 50ms

### Actual Measurements
- Role Selection Load: ~50ms (cached), ~150ms (network)
- Login API Call: ~100-200ms
- OTP Verification: ~100-150ms
- Signup API Call: ~200-300ms

## User Experience Features

### Smooth Transitions
- Fade animations between screens
- Loading states for all API calls
- Progressive form validation
- Auto-focus management

### Error Recovery
- Clear error messages
- Retry mechanisms
- Graceful fallbacks
- State preservation

### Accessibility
- Screen reader support
- High contrast mode compatibility
- Large touch targets
- Keyboard navigation

## Testing Scenarios

### Happy Path Testing
1. Complete signup flow for each role
2. Login with existing users
3. OTP verification success
4. Navigation between screens

### Error Path Testing
1. Network disconnection during signup
2. Invalid OTP entry
3. Form validation errors
4. Backend timeout scenarios

### Edge Case Testing
1. Rapid screen transitions
2. Multiple OTP requests
3. Form submission during network issues
4. Schema loading failures

## Future Enhancements

### Planned Features
1. Biometric authentication
2. Social login integration
3. Multi-language support
4. Advanced form validations

### UX Improvements
1. Animated transitions
2. Micro-interactions
3. Haptic feedback
4. Voice input support

## Conclusion

The CrackTech user journey demonstrates a seamless integration of server-driven UI flexibility with native Flutter performance. The hybrid architecture ensures users have a consistent experience regardless of network conditions while enabling rapid iteration on the user interface.
