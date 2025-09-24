# CrackTech API Documentation

## Base URL
```
Development: http://localhost:8000/api
Production: https://api.cracktech.com/api
```

## Authentication
All authentication endpoints use JSON request/response format with proper CORS headers.

## UI Schema Endpoints

### Role Selection Schema
```http
GET /ui/role_selection
```

**Response:**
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
    },
    {
      "id": "delivery_man",
      "role_id": 2,
      "name": "Delivery Man",
      "description": "Handle product deliveries and logistics",
      "icon": "local_shipping",
      "color": "#4CAF50"
    },
    {
      "id": "sales_person",
      "role_id": 3,
      "name": "Sales Person",
      "description": "Drive sales and customer relationships",
      "icon": "trending_up",
      "color": "#4CAF50"
    }
  ]
}
```

### Login Screen Schemas
```http
GET /ui/field_login
GET /ui/delivery_login
GET /ui/sales_login
```

**Response:**
```json
{
  "type": "screen",
  "title": "Welcome Back!",
  "role_name": "Field Executive",
  "role_id": 1,
  "body": {
    "type": "column",
    "children": [
      {
        "type": "container",
        "padding": {"all": 20},
        "child": {
          "type": "text",
          "data": "Welcome Back!",
          "style": {
            "fontSize": 28,
            "fontWeight": "bold",
            "textAlign": "center",
            "color": "#000000"
          }
        }
      },
      {
        "type": "container",
        "padding": {"horizontal": 20, "vertical": 10},
        "child": {
          "type": "text",
          "data": "Field Executive",
          "style": {
            "fontSize": 18,
            "fontWeight": "500",
            "textAlign": "center",
            "color": "#4CAF50"
          }
        }
      },
      {
        "type": "container",
        "padding": {"all": 20},
        "child": {
          "type": "login_form",
          "country_code": "+91",
          "phone_placeholder": "Enter your phone number",
          "login_button_text": "Login",
          "signup_text": "Don't have account? Sign Up"
        }
      }
    ]
  }
}
```

### OTP Verification Schema
```http
GET /ui/otp_verification
```

**Response:**
```json
{
  "type": "screen",
  "title": "Verifying your number",
  "body": {
    "type": "column",
    "children": [
      {
        "type": "container",
        "padding": {"all": 20},
        "child": {
          "type": "text",
          "data": "Verifying your number",
          "style": {
            "fontSize": 24,
            "fontWeight": "bold",
            "textAlign": "center"
          }
        }
      },
      {
        "type": "container",
        "padding": {"horizontal": 20, "vertical": 10},
        "child": {
          "type": "text",
          "data": "Enter the 6-digit code sent to your phone",
          "style": {
            "fontSize": 16,
            "textAlign": "center",
            "color": "#666666"
          }
        }
      },
      {
        "type": "container",
        "padding": {"all": 20},
        "child": {
          "type": "otp_form",
          "otp_length": 6,
          "verify_button_text": "Verify",
          "resend_text": "Resend code",
          "timer_duration": 90
        }
      }
    ]
  }
}
```

### Signup Screen Schemas
```http
GET /ui/field_signup
GET /ui/delivery_signup
GET /ui/sales_signup
```

**Response Example (Field Executive):**
```json
{
  "type": "screen",
  "title": "Hi, Welcome Field Executive",
  "role_name": "Field Executive",
  "role_id": 1,
  "body": {
    "type": "signup_form",
    "fields": [
      {
        "type": "text_field",
        "key": "name",
        "label": "Name",
        "placeholder": "Enter your full name",
        "required": true,
        "validation": "name"
      },
      {
        "type": "phone_field",
        "key": "phone",
        "label": "Phone Number",
        "placeholder": "Enter your phone number",
        "country_code": "+91",
        "required": true,
        "validation": "phone"
      },
      {
        "type": "text_field",
        "key": "email",
        "label": "Email",
        "placeholder": "Enter your email address",
        "required": true,
        "validation": "email"
      },
      {
        "type": "text_field",
        "key": "address",
        "label": "Address",
        "placeholder": "Enter your address",
        "required": true,
        "multiline": true,
        "validation": "address"
      },
      {
        "type": "text_field",
        "key": "aadhaar",
        "label": "Aadhaar Card Number",
        "placeholder": "Enter 12-digit Aadhaar number",
        "required": true,
        "validation": "aadhaar"
      },
      {
        "type": "text_field",
        "key": "pan",
        "label": "PAN Card Number",
        "placeholder": "Enter 10-character PAN number",
        "required": true,
        "validation": "pan"
      },
      {
        "type": "dropdown_field",
        "key": "expertise",
        "label": "Expertise",
        "placeholder": "Select your expertise",
        "required": true,
        "options": ["CCTV Expert", "Laptop Expert", "PC Expert"]
      },
      {
        "type": "text_field",
        "key": "additional_expertise",
        "label": "Add More",
        "placeholder": "Additional expertise (optional)",
        "required": false
      }
    ],
    "file_uploads": [
      {
        "type": "file_upload",
        "key": "aadhaar_file",
        "label": "Upload Aadhaar Card",
        "placeholder": "Upload Aadhaar Card",
        "required": true
      },
      {
        "type": "file_upload",
        "key": "pan_file",
        "label": "Upload PAN Card",
        "placeholder": "Upload PAN Card",
        "required": true
      }
    ],
    "terms_text": "I agree to Terms and Conditions",
    "submit_button_text": "Sign Up"
  }
}
```

## Authentication API Endpoints

### Login
```http
POST /auth/login
Content-Type: application/json
```

**Request:**
```json
{
  "country_code": "+91",
  "phone_number": "9876543210",
  "role_id": 1
}
```

**Response (User Exists):**
```json
{
  "success": true,
  "message": "OTP sent successfully",
  "otp_token": "base64_encoded_phone_number",
  "user_exists": true
}
```

**Response (User Not Found):**
```json
{
  "success": false,
  "message": "You have to sign up first",
  "user_exists": false,
  "redirect_to_signup": true
}
```

### Signup
```http
POST /auth/signup
Content-Type: application/json
```

**Request:**
```json
{
  "name": "John Doe",
  "country_code": "+91",
  "phone_number": "9876543210",
  "email": "john@example.com",
  "address": "123 Main Street, City",
  "aadhaar": "123456789012",
  "pan": "ABCDE1234F",
  "role_id": 1,
  "expertise": "CCTV Expert",
  "additional_expertise": "Network Security"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Account created successfully. OTP sent.",
  "otp_token": "base64_encoded_phone_number"
}
```

**Error Response:**
```json
{
  "success": false,
  "error": "User already exists"
}
```

### Verify OTP
```http
POST /auth/verify-otp
Content-Type: application/json
```

**Request:**
```json
{
  "otp_token": "base64_encoded_phone_number",
  "otp": "123456"
}
```

**Response:**
```json
{
  "success": true,
  "message": "OTP verified successfully",
  "user": {
    "name": "John Doe",
    "email": "john@example.com",
    "role_id": 1
  },
  "access_token": "mock_token_1234567890"
}
```

**Error Response:**
```json
{
  "success": false,
  "error": "Invalid OTP"
}
```

### Resend OTP
```http
POST /auth/resend-otp
Content-Type: application/json
```

**Request:**
```json
{
  "otp_token": "base64_encoded_phone_number"
}
```

**Response:**
```json
{
  "success": true,
  "message": "New OTP sent successfully"
}
```

## Mock Data

### Test Users (for login testing)
```
Field Executive (role_id: 1):
- +919876543210 (John Doe)
- +919876543211 (Jane Smith)

Delivery Person (role_id: 2):
- +919876543220 (Mike Wilson)
- +919876543221 (Sarah Johnson)

Sales Person (role_id: 3):
- +919876543230 (David Brown)
- +919876543231 (Lisa Davis)
```

### Mock OTP
All OTP verifications use the hardcoded OTP: `123456`

## Error Codes

| Code | Message | Description |
|------|---------|-------------|
| 400 | Bad Request | Missing required parameters |
| 404 | Not Found | Endpoint not found |
| 405 | Method Not Allowed | Invalid HTTP method |
| 409 | Conflict | User already exists |
| 500 | Internal Server Error | Server error |

## Rate Limiting
- OTP requests: 5 per minute per phone number
- Login attempts: 10 per minute per IP
- Signup requests: 3 per minute per IP

## CORS Configuration
```
Access-Control-Allow-Origin: *
Access-Control-Allow-Methods: GET, POST, OPTIONS
Access-Control-Allow-Headers: Content-Type, Accept
```
