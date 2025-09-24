<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Accept');

// Handle preflight requests
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Simple routing
$request_uri = $_SERVER['REQUEST_URI'];
$path = parse_url($request_uri, PHP_URL_PATH);

// Remove /api prefix if present
$path = preg_replace('#^/api#', '', $path);

switch ($path) {
    // UI Schema Endpoints
    case '/ui/role_selection':
        handleRoleSelectionSchema();
        break;
    case '/ui/field_login':
        handleLoginSchema('Field Executive', 1);
        break;
    case '/ui/delivery_login':
        handleLoginSchema('Delivery Person', 2);
        break;
    case '/ui/sales_login':
        handleLoginSchema('Sales Person', 3);
        break;
    case '/ui/otp_verification':
        handleOTPVerificationSchema();
        break;
    case '/ui/field_signup':
        handleSignupSchema('Field Executive', 1);
        break;
    case '/ui/delivery_signup':
        handleSignupSchema('Delivery Person', 2);
        break;
    case '/ui/sales_signup':
        handleSignupSchema('Sales Person', 3);
        break;

    // Authentication API Endpoints
    case '/auth/login':
        handleLogin();
        break;
    case '/auth/signup':
        handleSignup();
        break;
    case '/auth/verify-otp':
        handleVerifyOTP();
        break;
    case '/auth/resend-otp':
        handleResendOTP();
        break;

    // Location UI Schema
    case '/ui/location':
        handleLocationSchema();
        break;

    // Dashboard UI Schemas
    case '/ui/sales-person-dashboard':
        handleSalesPersonDashboardSchema();
        break;

    case '/ui/notification-screen':
        handleNotificationScreenSchema();
        break;

    case '/ui/tasks-screen':
        handleTasksScreenSchema();
        break;

    case '/ui/sales-overview-screen':
        handleSalesOverviewScreenSchema();
        break;

    // Lead Management UI Schemas
    case '/ui/leads-screen':
        handleLeadsScreenSchema();
        break;

    case '/ui/new-lead-screen':
        handleNewLeadScreenSchema();
        break;

    case '/ui/lead-details-modal':
        handleLeadDetailsModalSchema();
        break;

    // Follow-Up Management UI Schemas
    case '/ui/follow-up-screen':
        handleFollowUpScreenSchema();
        break;

    case '/ui/new-follow-up-screen':
        handleNewFollowUpScreenSchema();
        break;

    case '/ui/follow-up-details-modal':
        handleFollowUpDetailsModalSchema();
        break;

    // Meeting Management UI Schemas
    case '/ui/meeting-screen':
        handleMeetingScreenSchema();
        break;

    case '/ui/new-meeting-screen':
        handleNewMeetingScreenSchema();
        break;

    case '/ui/meeting-details-modal':
        handleMeetingDetailsModalSchema();
        break;

    // Profile Management UI Schema
    case '/ui/profile-screen':
        handleProfileScreenSchema();
        break;

    // Location Data Endpoints
    case '/data/user/location':
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            handleStoreLocation();
        } else {
            handleGetLocationHistory();
        }
        break;
    case '/data/user/location/current':
        handleGetCurrentLocation();
        break;

    default:
        http_response_code(404);
        echo json_encode(['error' => 'Endpoint not found', 'path' => $path]);
        break;
}

function handleRoleSelectionSchema() {
    $schema = [
        'type' => 'screen',
        'title' => 'Select Your Role',
        'subtitle' => 'Choose your role to continue with the app ',
        'roles' => [
            [
                'id' => 'field_executive',
                'role_id' => 1,
                'name' => 'Field Executive',
                'description' => 'Manage field operations and customer visits (Backend)',
                'icon' => 'work',
                'color' => '#4CAF50'
            ],
            [
                'id' => 'delivery_man',
                'role_id' => 2,
                'name' => 'Delivery Person',
                'description' => 'Handle product deliveries and logistics (Backend)',
                'icon' => 'local_shipping',
                'color' => '#4CAF50'
            ],
            [
                'id' => 'sales_person',
                'role_id' => 3,
                'name' => 'Sales Person',
                'description' => 'Drive sales and customer relationships (Backend)',
                'icon' => 'trending_up',
                'color' => '#4CAF50'
            ]
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

// Login Schema Handler
function handleLoginSchema($roleName, $roleId) {
    $schema = [
        'type' => 'screen',
        'title' => 'Welcome Back!',
        'role_name' => $roleName,
        'role_id' => $roleId,
        'body' => [
            'type' => 'column',
            'children' => [
                [
                    'type' => 'container',
                    'padding' => ['all' => 20],
                    'child' => [
                        'type' => 'text',
                        'data' => 'Welcome Back!',
                        'style' => [
                            'fontSize' => 28,
                            'fontWeight' => 'bold',
                            'textAlign' => 'center',
                            'color' => '#000000'
                        ]
                    ]
                ],
                [
                    'type' => 'container',
                    'padding' => ['horizontal' => 20, 'vertical' => 10],
                    'child' => [
                        'type' => 'text',
                        'data' => $roleName,
                        'style' => [
                            'fontSize' => 18,
                            'fontWeight' => '500',
                            'textAlign' => 'center',
                            'color' => '#4CAF50'
                        ]
                    ]
                ],
                [
                    'type' => 'container',
                    'padding' => ['all' => 20],
                    'child' => [
                        'type' => 'login_form',
                        'country_code' => '+91',
                        'phone_placeholder' => 'Enter your phone number',
                        'login_button_text' => 'Login',
                        'signup_text' => "Don't have account? Sign Up"
                    ]
                ]
            ]
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

// OTP Verification Schema Handler
function handleOTPVerificationSchema() {
    $schema = [
        'type' => 'screen',
        'title' => 'Verifying your number',
        'body' => [
            'type' => 'column',
            'children' => [
                [
                    'type' => 'container',
                    'padding' => ['all' => 20],
                    'child' => [
                        'type' => 'text',
                        'data' => 'Verifying your number',
                        'style' => [
                            'fontSize' => 24,
                            'fontWeight' => 'bold',
                            'textAlign' => 'center'
                        ]
                    ]
                ],
                [
                    'type' => 'container',
                    'padding' => ['horizontal' => 20, 'vertical' => 10],
                    'child' => [
                        'type' => 'text',
                        'data' => 'Enter the 6-digit code sent to your phone',
                        'style' => [
                            'fontSize' => 16,
                            'textAlign' => 'center',
                            'color' => '#666666'
                        ]
                    ]
                ],
                [
                    'type' => 'container',
                    'padding' => ['all' => 20],
                    'child' => [
                        'type' => 'otp_form',
                        'otp_length' => 6,
                        'verify_button_text' => 'Verify',
                        'resend_text' => 'Resend code',
                        'timer_duration' => 90
                    ]
                ]
            ]
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

// Signup Schema Handler
function handleSignupSchema($roleName, $roleId) {
    $baseFields = [
        [
            'type' => 'text_field',
            'key' => 'name',
            'label' => 'Name',
            'placeholder' => 'Enter your full name',
            'required' => true,
            'validation' => 'name'
        ],
        [
            'type' => 'phone_field',
            'key' => 'phone',
            'label' => 'Phone Number',
            'placeholder' => 'Enter your phone number',
            'country_code' => '+91',
            'required' => true,
            'validation' => 'phone'
        ],
        [
            'type' => 'text_field',
            'key' => 'email',
            'label' => 'Email',
            'placeholder' => 'Enter your email address',
            'required' => true,
            'validation' => 'email'
        ],
        [
            'type' => 'text_field',
            'key' => 'address',
            'label' => 'Address',
            'placeholder' => 'Enter your address',
            'required' => true,
            'multiline' => true,
            'validation' => 'address'
        ],
        [
            'type' => 'text_field',
            'key' => 'aadhaar',
            'label' => 'Aadhaar Card Number',
            'placeholder' => 'Enter 12-digit Aadhaar number',
            'required' => true,
            'validation' => 'aadhaar'
        ],
        [
            'type' => 'text_field',
            'key' => 'pan',
            'label' => 'PAN Card Number',
            'placeholder' => 'Enter 10-character PAN number',
            'required' => true,
            'validation' => 'pan'
        ]
    ];

    $fileUploads = [
        [
            'type' => 'file_upload',
            'key' => 'aadhaar_file',
            'label' => 'Upload Aadhaar Card',
            'placeholder' => 'Upload Aadhaar Card',
            'required' => true
        ],
        [
            'type' => 'file_upload',
            'key' => 'pan_file',
            'label' => 'Upload PAN Card',
            'placeholder' => 'Upload PAN Card',
            'required' => true
        ]
    ];

    // Role-specific modifications
    if ($roleId == 2) { // Delivery Person
        $baseFields[] = [
            'type' => 'text_field',
            'key' => 'license',
            'label' => 'License Number',
            'placeholder' => 'Enter your license number',
            'required' => true,
            'validation' => 'license'
        ];

        $fileUploads[] = [
            'type' => 'file_upload',
            'key' => 'license_front',
            'label' => 'Upload License Front',
            'placeholder' => 'Upload License Front',
            'required' => true
        ];

        $fileUploads[] = [
            'type' => 'file_upload',
            'key' => 'license_back',
            'label' => 'Upload License Back',
            'placeholder' => 'Upload License Back',
            'required' => true
        ];
    } elseif ($roleId == 1) { // Field Executive
        $baseFields[] = [
            'type' => 'dropdown_field',
            'key' => 'expertise',
            'label' => 'Expertise',
            'placeholder' => 'Select your expertise',
            'required' => true,
            'options' => ['CCTV Expert', 'Laptop Expert', 'PC Expert']
        ];

        $baseFields[] = [
            'type' => 'text_field',
            'key' => 'additional_expertise',
            'label' => 'Add More',
            'placeholder' => 'Additional expertise (optional)',
            'required' => false
        ];
    }

    $schema = [
        'type' => 'screen',
        'title' => "Hi, Welcome $roleName",
        'role_name' => $roleName,
        'role_id' => $roleId,
        'body' => [
            'type' => 'signup_form',
            'fields' => $baseFields,
            'file_uploads' => $fileUploads,
            'terms_text' => 'I agree to Terms and Conditions',
            'submit_button_text' => 'Sign Up'
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

// Mock Database
$mockUsers = [
    1 => [ // Field Executive
        '+919876543210' => ['name' => 'John Doe', 'email' => 'john@example.com', 'role_id' => 1],
        '+919876543211' => ['name' => 'Jane Smith', 'email' => 'jane@example.com', 'role_id' => 1]
    ],
    2 => [ // Delivery Person
        '+919876543220' => ['name' => 'Mike Wilson', 'email' => 'mike@example.com', 'role_id' => 2],
        '+919876543221' => ['name' => 'Sarah Johnson', 'email' => 'sarah@example.com', 'role_id' => 2]
    ],
    3 => [ // Sales Person
        '+919876543230' => ['name' => 'David Brown', 'email' => 'david@example.com', 'role_id' => 3],
        '+919876543231' => ['name' => 'Lisa Davis', 'email' => 'lisa@example.com', 'role_id' => 3]
    ]
];

$mockOTPs = []; // Store OTPs temporarily

// Authentication Handlers
function handleLogin() {
    global $mockUsers, $mockOTPs;

    // Initialize mockUsers if not set
    if (!isset($mockUsers) || empty($mockUsers)) {
        $mockUsers = [
            1 => [ // Field Executive
                '+919876543210' => ['name' => 'John Doe', 'email' => 'john@example.com', 'role_id' => 1],
                '+919876543211' => ['name' => 'Jane Smith', 'email' => 'jane@example.com', 'role_id' => 1]
            ],
            2 => [ // Delivery Person
                '+919876543220' => ['name' => 'Mike Wilson', 'email' => 'mike@example.com', 'role_id' => 2],
                '+919876543221' => ['name' => 'Sarah Johnson', 'email' => 'sarah@example.com', 'role_id' => 2]
            ],
            3 => [ // Sales Person
                '+919876543230' => ['name' => 'David Brown', 'email' => 'david@example.com', 'role_id' => 3],
                '+919876543231' => ['name' => 'Lisa Davis', 'email' => 'lisa@example.com', 'role_id' => 3]
            ]
        ];
    }

    // Initialize mockOTPs if not set
    if (!isset($mockOTPs)) {
        $mockOTPs = [];
    }

    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        http_response_code(405);
        echo json_encode(['error' => 'Method not allowed']);
        return;
    }

    $input = json_decode(file_get_contents('php://input'), true);
    $countryCode = $input['country_code'] ?? '+91';
    $phoneNumber = $input['phone_number'] ?? '';
    $roleId = (int)($input['role_id'] ?? 0);

    if (empty($phoneNumber) || $roleId === 0) {
        http_response_code(400);
        echo json_encode(['error' => 'Phone number and role_id are required']);
        return;
    }

    $fullPhone = $countryCode . $phoneNumber;

    // Check if user exists for this role
    if (isset($mockUsers[$roleId][$fullPhone])) {
        // User exists, generate OTP
        $otp = '123456'; // Mock OTP
        $mockOTPs[$fullPhone] = [
            'otp' => $otp,
            'expires' => time() + 300, // 5 minutes
            'role_id' => $roleId
        ];

        echo json_encode([
            'success' => true,
            'message' => 'OTP sent successfully',
            'otp_token' => base64_encode($fullPhone),
            'user_exists' => true
        ]);
    } else {
        // User doesn't exist
        echo json_encode([
            'success' => false,
            'message' => 'You have to sign up first',
            'user_exists' => false,
            'redirect_to_signup' => true
        ]);
    }
}

function handleSignup() {
    global $mockUsers, $mockOTPs;

    // Initialize mockUsers if not set
    if (!isset($mockUsers) || empty($mockUsers)) {
        $mockUsers = [
            1 => [ // Field Executive
                '+919876543210' => ['name' => 'John Doe', 'email' => 'john@example.com', 'role_id' => 1],
                '+919876543211' => ['name' => 'Jane Smith', 'email' => 'jane@example.com', 'role_id' => 1]
            ],
            2 => [ // Delivery Person
                '+919876543220' => ['name' => 'Mike Wilson', 'email' => 'mike@example.com', 'role_id' => 2],
                '+919876543221' => ['name' => 'Sarah Johnson', 'email' => 'sarah@example.com', 'role_id' => 2]
            ],
            3 => [ // Sales Person
                '+919876543230' => ['name' => 'David Brown', 'email' => 'david@example.com', 'role_id' => 3],
                '+919876543231' => ['name' => 'Lisa Davis', 'email' => 'lisa@example.com', 'role_id' => 3]
            ]
        ];
    }

    // Initialize mockOTPs if not set
    if (!isset($mockOTPs)) {
        $mockOTPs = [];
    }

    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        http_response_code(405);
        echo json_encode(['error' => 'Method not allowed']);
        return;
    }

    $input = json_decode(file_get_contents('php://input'), true);
    $countryCode = $input['country_code'] ?? '+91';
    $phoneNumber = $input['phone_number'] ?? '';
    $roleId = (int)($input['role_id'] ?? 0);
    $name = $input['name'] ?? '';
    $email = $input['email'] ?? '';

    if (empty($phoneNumber) || $roleId === 0 || empty($name) || empty($email)) {
        http_response_code(400);
        echo json_encode(['error' => 'Required fields missing']);
        return;
    }

    $fullPhone = $countryCode . $phoneNumber;

    // Check if user already exists
    if (isset($mockUsers[$roleId][$fullPhone])) {
        http_response_code(409);
        echo json_encode(['error' => 'User already exists']);
        return;
    }

    // Create new user
    $mockUsers[$roleId][$fullPhone] = [
        'name' => $name,
        'email' => $email,
        'role_id' => $roleId,
        'created_at' => date('Y-m-d H:i:s')
    ];

    // Generate OTP
    $otp = '123456'; // Mock OTP
    $mockOTPs[$fullPhone] = [
        'otp' => $otp,
        'expires' => time() + 300, // 5 minutes
        'role_id' => $roleId
    ];

    echo json_encode([
        'success' => true,
        'message' => 'Account created successfully. OTP sent.',
        'otp_token' => base64_encode($fullPhone)
    ]);
}

function handleVerifyOTP() {
    global $mockOTPs, $mockUsers;

    // Initialize mockUsers if not set
    if (!isset($mockUsers) || empty($mockUsers)) {
        $mockUsers = [
            1 => [ // Field Executive
                '+919876543210' => ['name' => 'John Doe', 'email' => 'john@example.com', 'role_id' => 1],
                '+919876543211' => ['name' => 'Jane Smith', 'email' => 'jane@example.com', 'role_id' => 1]
            ],
            2 => [ // Delivery Person
                '+919876543220' => ['name' => 'Mike Wilson', 'email' => 'mike@example.com', 'role_id' => 2],
                '+919876543221' => ['name' => 'Sarah Johnson', 'email' => 'sarah@example.com', 'role_id' => 2]
            ],
            3 => [ // Sales Person
                '+919876543230' => ['name' => 'David Brown', 'email' => 'david@example.com', 'role_id' => 3],
                '+919876543231' => ['name' => 'Lisa Davis', 'email' => 'lisa@example.com', 'role_id' => 3]
            ]
        ];
    }

    // Initialize mockOTPs if not set
    if (!isset($mockOTPs)) {
        $mockOTPs = [];
    }

    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        http_response_code(405);
        echo json_encode(['error' => 'Method not allowed']);
        return;
    }

    $input = json_decode(file_get_contents('php://input'), true);
    $otpToken = $input['otp_token'] ?? '';
    $otp = $input['otp'] ?? '';

    if (empty($otpToken) || empty($otp)) {
        http_response_code(400);
        echo json_encode(['error' => 'OTP token and OTP are required']);
        return;
    }

    $fullPhone = base64_decode($otpToken);

    // For testing purposes, accept mock OTP "123456" for any valid phone number
    if ($otp !== '123456') {
        http_response_code(400);
        echo json_encode(['error' => 'Invalid OTP']);
        return;
    }

    // Validate that the phone number exists in our mock users
    $roleId = null;
    foreach ($mockUsers as $rid => $users) {
        if (isset($users[$fullPhone])) {
            $roleId = $rid;
            break;
        }
    }

    if ($roleId === null) {
        http_response_code(400);
        echo json_encode(['error' => 'Invalid OTP token']);
        return;
    }

    // OTP verified successfully
    $user = $mockUsers[$roleId][$fullPhone] ?? null;

    echo json_encode([
        'success' => true,
        'message' => 'OTP verified successfully',
        'user' => $user,
        'access_token' => 'mock_token_' . time()
    ]);
}

function handleResendOTP() {
    global $mockOTPs;

    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        http_response_code(405);
        echo json_encode(['error' => 'Method not allowed']);
        return;
    }

    $input = json_decode(file_get_contents('php://input'), true);
    $otpToken = $input['otp_token'] ?? '';

    if (empty($otpToken)) {
        http_response_code(400);
        echo json_encode(['error' => 'OTP token is required']);
        return;
    }

    $fullPhone = base64_decode($otpToken);

    if (!isset($mockOTPs[$fullPhone])) {
        http_response_code(400);
        echo json_encode(['error' => 'Invalid OTP token']);
        return;
    }

    // Generate new OTP
    $otp = '123456'; // Mock OTP
    $mockOTPs[$fullPhone]['otp'] = $otp;
    $mockOTPs[$fullPhone]['expires'] = time() + 300; // 5 minutes

    echo json_encode([
        'success' => true,
        'message' => 'New OTP sent successfully'
    ]);
}

function handleLocationSchema() {
    $schema = [
        'type' => 'screen',
        'title' => 'Location Permission',
        'subtitle' => 'We need your location to provide better service',
        'welcome_text' => 'Hello, nice to\nmeet you!',
        'description' => 'We need your location to provide better service and connect you with nearby opportunities.',
        'consent_text' => 'I agree to share my location for service delivery',
        'privacy_text' => 'Your location data is used only for service delivery and will be kept secure.',
        'button_text' => 'Use Current Location',
        'components' => [
            'map' => [
                'type' => 'hybrid_location_map',
                'height' => 300.0,
                'action' => 'onLocationSelected'
            ],
            'info' => [
                'type' => 'hybrid_location_info',
                'action' => 'onLocationInfoUpdate'
            ],
            'consent' => [
                'type' => 'hybrid_location_consent',
                'action' => 'onConsentChanged'
            ],
            'button' => [
                'type' => 'hybrid_location_button',
                'action' => 'onUseCurrentLocation'
            ]
        ]
    ];

    echo json_encode($schema);
}

// Mock location storage
$mockLocations = [];

function handleStoreLocation() {
    global $mockLocations;

    // Initialize if null
    if ($mockLocations === null) {
        $mockLocations = [];
    }

    $input = json_decode(file_get_contents('php://input'), true);

    // Validate required fields
    $required = ['latitude', 'longitude'];
    foreach ($required as $field) {
        if (!isset($input[$field])) {
            http_response_code(400);
            echo json_encode(['error' => "Field '$field' is required"]);
            return;
        }
    }

    // Mock authentication - in real implementation, verify token
    $token = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
    if (empty($token)) {
        http_response_code(401);
        echo json_encode(['error' => 'Authentication token required']);
        return;
    }

    // Mock user ID from token
    $userId = 1; // In real implementation, extract from valid token

    $locationData = [
        'id' => count($mockLocations) + 1,
        'user_id' => $userId,
        'latitude' => floatval($input['latitude']),
        'longitude' => floatval($input['longitude']),
        'address' => $input['address'] ?? null,
        'accuracy' => $input['accuracy'] ?? null,
        'location_type' => $input['location_type'] ?? 'current',
        'is_active' => true,
        'created_at' => date('c'),
    ];

    $mockLocations[] = $locationData;

    echo json_encode([
        'success' => true,
        'message' => 'Location stored successfully',
        'location' => $locationData,
        'next_action' => 'dashboard_redirect'
    ]);
}

function handleGetLocationHistory() {
    global $mockLocations;

    // Initialize if null
    if ($mockLocations === null) {
        $mockLocations = [];
    }

    $token = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
    if (empty($token)) {
        http_response_code(401);
        echo json_encode(['error' => 'Authentication token required']);
        return;
    }

    echo json_encode([
        'success' => true,
        'locations' => $mockLocations
    ]);
}

function handleGetCurrentLocation() {
    global $mockLocations;

    // Initialize if null
    if ($mockLocations === null) {
        $mockLocations = [];
    }

    $token = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
    if (empty($token)) {
        http_response_code(401);
        echo json_encode(['error' => 'Authentication token required']);
        return;
    }

    // Get the most recent active location
    $currentLocation = null;
    foreach (array_reverse($mockLocations) as $location) {
        if ($location['is_active'] && $location['location_type'] === 'current') {
            $currentLocation = $location;
            break;
        }
    }

    if (!$currentLocation) {
        http_response_code(404);
        echo json_encode(['error' => 'No current location found']);
        return;
    }

    echo json_encode([
        'success' => true,
        'location' => $currentLocation
    ]);
}

function handleSalesPersonDashboardSchema() {
    $schema = [
        'type' => 'screen',
        'title' => 'Sales Person Dashboard',
        'role_id' => 3,
        'appbar' => [
            'title' => 'CRACKTECH',
            'backgroundColor' => '#007C2F',
            'foregroundColor' => '#FFFFFF',
            'actions' => [
                [
                    'type' => 'notification_bell',
                    'hasUnread' => true,
                    'count' => 3,
                    'action' => 'onNotificationTap'
                ],
                [
                    'type' => 'logout',
                    'icon' => 'logout',
                    'action' => 'onLogout'
                ]
            ]
        ],
        'body' => [
            'type' => 'scroll_view',
            'padding' => ['all' => 16],
            'children' => [
                [
                    'type' => 'todays_tasks_section',
                    'title' => "Today's Task",
                    'viewAllAction' => 'navigate_all_tasks',
                    'tasks' => [
                        [
                            'id' => 'T001',
                            'type' => 'Meeting',
                            'leadId' => 'L-001',
                            'followUpId' => 'M-001',
                            'contactNumber' => '+91 **** ** ****',
                            'location' => 'ABC Corp HQ',
                            'status' => 'pending',
                            'action' => 'onTaskTap'
                        ],
                        [
                            'id' => 'T002',
                            'type' => 'Meeting',
                            'leadId' => 'L-002',
                            'followUpId' => 'M-002',
                            'contactNumber' => '+91 **** ** ****',
                            'location' => 'ABC Corp HQ',
                            'status' => 'pending',
                            'action' => 'onTaskTap'
                        ]
                    ]
                ],
                [
                    'type' => 'sales_overview_section',
                    'title' => 'Sales Overview',
                    'filterOptions' => ['Today', 'Weekly', 'Monthly', 'Custom'],
                    'defaultFilter' => "Today's Sales Report",
                    'chartData' => [
                        'target' => 10000,
                        'achieved' => 9000,
                        'pending' => 1000,
                        'achievedPercentage' => 90.0,
                        'pendingPercentage' => 10.0,
                        'date' => '28-06-25',
                        'achievedColor' => '#007C2F',
                        'pendingColor' => '#E0E0E0'
                    ],
                    'detailsAction' => 'onSalesDetailsTap'
                ],
                [
                    'type' => 'bottom_navigation_placeholder',
                    'items' => [
                        [
                            'icon' => 'home',
                            'label' => 'Home',
                            'isSelected' => true
                        ],
                        [
                            'icon' => 'more_horiz',
                            'label' => 'More',
                            'isSelected' => false
                        ],
                        [
                            'icon' => 'person',
                            'label' => 'Profile',
                            'isSelected' => false
                        ]
                    ]
                ]
            ]
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

function handleNotificationScreenSchema() {
    $schema = [
        'type' => 'screen',
        'title' => 'Notification',
        'appbar' => [
            'title' => 'Notification',
            'backgroundColor' => '#007C2F',
            'foregroundColor' => '#FFFFFF',
            'showBackButton' => true,
            'actions' => [
                [
                    'type' => 'notification_bell',
                    'action' => 'onNotificationSettings'
                ]
            ]
        ],
        'body' => [
            'type' => 'scroll_view',
            'padding' => ['all' => 16],
            'children' => [
                [
                    'type' => 'notification_list',
                    'notifications' => [
                        [
                            'id' => 'N001',
                            'title' => 'New Call',
                            'message' => 'How did we do? Let us know by rating your recent order and sharing your feedback.',
                            'timestamp' => '15 minutes ago',
                            'isUnread' => true,
                            'action' => 'onNotificationTap'
                        ],
                        [
                            'id' => 'N002',
                            'title' => 'Service Rating',
                            'message' => 'How did we do? Let us know by rating your recent order and sharing your feedback.',
                            'timestamp' => '1 day ago',
                            'isUnread' => false,
                            'action' => 'onNotificationTap'
                        ],
                        [
                            'id' => 'N003',
                            'title' => 'Hungry? Try Our New Pizza Specials!',
                            'message' => 'Check out the latest additions to our menu and satisfy your cravings!',
                            'timestamp' => '2 days ago',
                            'isUnread' => false,
                            'action' => 'onNotificationTap'
                        ],
                        [
                            'id' => 'N004',
                            'title' => 'Don\'t Miss Out: Special Offer Just for You!',
                            'message' => 'Get 10% off your next order with code SAVE10. Limited time only!',
                            'timestamp' => '2hours ago',
                            'isUnread' => false,
                            'action' => 'onNotificationTap'
                        ]
                    ]
                ]
            ]
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

function handleTasksScreenSchema() {
    $schema = [
        'type' => 'screen',
        'title' => 'Task',
        'appbar' => [
            'title' => 'Task',
            'backgroundColor' => '#007C2F',
            'foregroundColor' => '#FFFFFF',
            'showBackButton' => true,
            'actions' => [
                [
                    'type' => 'calendar',
                    'action' => 'onCalendarTap'
                ],
                [
                    'type' => 'notification_bell',
                    'action' => 'onNotificationTap'
                ]
            ]
        ],
        'body' => [
            'type' => 'scroll_view',
            'padding' => ['all' => 16],
            'children' => [
                [
                    'type' => 'calendar_header',
                    'month' => 'January',
                    'weekDays' => ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
                    'dates' => [1, 2, 3, 4, 5, 6, 7],
                    'selectedDate' => 2
                ],
                [
                    'type' => 'task_list',
                    'tasks' => [
                        [
                            'id' => 'T001',
                            'time' => '9:30 Am',
                            'type' => 'Meeting',
                            'leadId' => 'L-001',
                            'meetingId' => 'M-001',
                            'number' => '+91 **** ** ****',
                            'location' => 'ABC Corp HQ',
                            'status' => 'pending',
                            'action' => 'onTaskTap'
                        ],
                        [
                            'id' => 'T002',
                            'time' => '10:00 Am',
                            'type' => 'Follow Up',
                            'leadId' => 'L-001',
                            'meetingId' => 'M-001',
                            'number' => '+91 **** ** ****',
                            'location' => 'ABC Corp HQ',
                            'status' => 'pending',
                            'action' => 'onTaskTap'
                        ],
                        [
                            'id' => 'T003',
                            'time' => '10:30 Am',
                            'type' => 'Follow Up',
                            'leadId' => 'L-001',
                            'meetingId' => 'M-001',
                            'number' => '+91 **** ** ****',
                            'location' => 'ABC Corp HQ',
                            'status' => 'pending',
                            'action' => 'onTaskTap'
                        ],
                        [
                            'id' => 'T004',
                            'time' => '10:30 Am',
                            'type' => 'Meeting',
                            'leadId' => 'L-001',
                            'meetingId' => 'M-001',
                            'number' => '+91 **** ** ****',
                            'location' => 'ABC Corp HQ',
                            'status' => 'pending',
                            'action' => 'onTaskTap'
                        ],
                        [
                            'id' => 'T005',
                            'time' => '12:30 Pm',
                            'type' => 'Follow Up',
                            'leadId' => 'L-001',
                            'meetingId' => 'M-001',
                            'number' => '+91 **** ** ****',
                            'location' => 'ABC Corp HQ',
                            'status' => 'pending',
                            'action' => 'onTaskTap'
                        ]
                    ]
                ]
            ]
        ],
        'bottomNavigation' => [
            'items' => [
                [
                    'icon' => 'home',
                    'label' => 'Home',
                    'action' => 'onHomeTap'
                ],
                [
                    'icon' => 'more',
                    'label' => 'More',
                    'action' => 'onMoreTap'
                ],
                [
                    'icon' => 'profile',
                    'label' => 'Profile',
                    'action' => 'onProfileTap'
                ]
            ]
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

function handleSalesOverviewScreenSchema() {
    $schema = [
        'type' => 'screen',
        'title' => 'Sales Overview',
        'appbar' => [
            'title' => 'Sales Overview',
            'backgroundColor' => '#007C2F',
            'foregroundColor' => '#FFFFFF',
            'showBackButton' => true,
            'actions' => [
                [
                    'type' => 'notification_bell',
                    'action' => 'onNotificationTap'
                ]
            ]
        ],
        'body' => [
            'type' => 'scroll_view',
            'padding' => ['all' => 16],
            'children' => [
                [
                    'type' => 'metrics_grid',
                    'metrics' => [
                        [
                            'title' => 'Leads Generated',
                            'value' => '120',
                            'change' => '10.6%',
                            'changeType' => 'positive',
                            'subtitle' => 'From last week',
                            'icon' => 'trending_up'
                        ],
                        [
                            'title' => 'Qualified Leads',
                            'value' => '180',
                            'change' => '10.6%',
                            'changeType' => 'positive',
                            'subtitle' => 'From last week',
                            'icon' => 'trending_up'
                        ],
                        [
                            'title' => 'Deals Closed',
                            'value' => '55',
                            'change' => '10.6%',
                            'changeType' => 'positive',
                            'subtitle' => 'From last week',
                            'icon' => 'trending_up'
                        ],
                        [
                            'title' => 'Total Revenue',
                            'value' => '₹ 78,570',
                            'change' => '10.6%',
                            'changeType' => 'positive',
                            'subtitle' => 'From last week',
                            'icon' => 'trending_up'
                        ],
                        [
                            'title' => 'Conversation Rate',
                            'value' => '120',
                            'change' => '10.6%',
                            'changeType' => 'positive',
                            'subtitle' => 'From last week',
                            'icon' => 'trending_up'
                        ],
                        [
                            'title' => 'Average Deal Time',
                            'value' => '120',
                            'change' => '10.6%',
                            'changeType' => 'positive',
                            'subtitle' => 'From last week',
                            'icon' => 'trending_up'
                        ]
                    ]
                ]
            ]
        ],
        'bottomNavigation' => [
            'items' => [
                [
                    'icon' => 'home',
                    'label' => 'Home',
                    'action' => 'onHomeTap'
                ],
                [
                    'icon' => 'more',
                    'label' => 'More',
                    'action' => 'onMoreTap'
                ],
                [
                    'icon' => 'profile',
                    'label' => 'Profile',
                    'action' => 'onProfileTap'
                ]
            ]
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

function handleLeadsScreenSchema() {
    $schema = [
        'type' => 'screen',
        'title' => 'Leads',
        'appbar' => [
            'title' => 'Leads',
            'backgroundColor' => '#007C2F',
            'foregroundColor' => '#FFFFFF',
            'showBackButton' => true,
            'actions' => [
                [
                    'type' => 'notification_bell',
                    'hasUnread' => true,
                    'count' => 2,
                    'action' => 'onNotificationTap'
                ]
            ]
        ],
        'body' => [
            'type' => 'scroll_view',
            'padding' => ['all' => 16],
            'children' => [
                [
                    'type' => 'search_filter_section',
                    'searchPlaceholder' => 'Search',
                    'searchAction' => 'onSearchChanged',
                    'filterAction' => 'onFilterTap'
                ],
                [
                    'type' => 'leads_list',
                    'leads' => [
                        [
                            'id' => 'L-001',
                            'name' => 'Khushi Yadav',
                            'phone' => '+91 **** ** ****',
                            'company' => 'ABCD Ltd',
                            'industry' => 'Pharma',
                            'email' => 'khushi@abcdltd.com',
                            'urgency' => 'High',
                            'status' => 'New',
                            'source' => 'Website',
                            'requirement' => 'CCTV',
                            'budget' => '50k',
                            'address' => 'Office No 501, 5th Floor, Ghanshyam Enclave, New Link Rd, Kandivali West, Mumbai, Maharashtra 400067',
                            'actions' => [
                                ['type' => 'view', 'label' => 'View', 'action' => 'onLeadView'],
                                ['type' => 'edit', 'label' => 'Edit', 'action' => 'onLeadEdit'],
                                ['type' => 'confirm', 'label' => 'Confirmed', 'action' => 'onLeadConfirm']
                            ]
                        ],
                        [
                            'id' => 'L-002',
                            'name' => 'Rajesh Kumar',
                            'phone' => '+91 **** ** ****',
                            'company' => 'Tech Solutions',
                            'industry' => 'Manufacturing',
                            'email' => 'rajesh@techsol.com',
                            'urgency' => 'Medium',
                            'status' => 'Qualified',
                            'source' => 'Referral',
                            'requirement' => 'Networking',
                            'budget' => '75k',
                            'address' => 'Plot 123, Industrial Area, Pune, Maharashtra 411001',
                            'actions' => [
                                ['type' => 'view', 'label' => 'View', 'action' => 'onLeadView'],
                                ['type' => 'edit', 'label' => 'Edit', 'action' => 'onLeadEdit'],
                                ['type' => 'confirm', 'label' => 'Confirmed', 'action' => 'onLeadConfirm']
                            ]
                        ],
                        [
                            'id' => 'L-003',
                            'name' => 'Priya Sharma',
                            'phone' => '+91 **** ** ****',
                            'company' => 'Healthcare Plus',
                            'industry' => 'Healthcare',
                            'email' => 'priya@healthcareplus.com',
                            'urgency' => 'Low',
                            'status' => 'New',
                            'source' => 'Walk-in',
                            'requirement' => 'Biometric',
                            'budget' => '30k',
                            'address' => 'Medical Center, Sector 15, Noida, Uttar Pradesh 201301',
                            'actions' => [
                                ['type' => 'view', 'label' => 'View', 'action' => 'onLeadView'],
                                ['type' => 'edit', 'label' => 'Edit', 'action' => 'onLeadEdit'],
                                ['type' => 'confirm', 'label' => 'Confirmed', 'action' => 'onLeadConfirm']
                            ]
                        ]
                    ]
                ]
            ]
        ],
        'bottomNavigation' => [
            'selectedIndex' => 0,
            'showMoreExpansion' => true,
            'tabs' => [
                [
                    'icon' => 'home',
                    'label' => 'Home',
                    'action' => 'onHomeTap'
                ],
                [
                    'icon' => 'more',
                    'label' => 'More',
                    'action' => 'onMoreTap'
                ],
                [
                    'icon' => 'person',
                    'label' => 'Profile',
                    'action' => 'onProfileTap'
                ]
            ]
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

function handleNewLeadScreenSchema() {
    $schema = [
        'type' => 'screen',
        'title' => 'New Leads',
        'appbar' => [
            'title' => 'New Leads',
            'backgroundColor' => '#007C2F',
            'foregroundColor' => '#FFFFFF',
            'showBackButton' => true,
            'actions' => [
                [
                    'type' => 'notification_bell',
                    'hasUnread' => true,
                    'count' => 2,
                    'action' => 'onNotificationTap'
                ]
            ]
        ],
        'body' => [
            'type' => 'scroll_view',
            'padding' => ['all' => 16],
            'children' => [
                [
                    'type' => 'new_lead_form',
                    'textFields' => [
                        [
                            'key' => 'full_name',
                            'label' => 'Full Name',
                            'placeholder' => 'Enter full name',
                            'required' => true,
                            'validation' => 'name'
                        ],
                        [
                            'key' => 'company_name',
                            'label' => 'Company Name ( Optional )',
                            'placeholder' => 'Enter company name',
                            'required' => false
                        ],
                        [
                            'key' => 'designation',
                            'label' => 'Designation ( Optional )',
                            'placeholder' => 'Enter designation',
                            'required' => false
                        ],
                        [
                            'key' => 'phone_number',
                            'label' => 'Number',
                            'placeholder' => 'Enter phone number',
                            'required' => true,
                            'validation' => 'phone',
                            'countryCode' => '+91'
                        ],
                        [
                            'key' => 'email',
                            'label' => 'Email',
                            'placeholder' => 'Enter email address',
                            'required' => true,
                            'validation' => 'email'
                        ],
                        [
                            'key' => 'address',
                            'label' => 'Address',
                            'placeholder' => 'Enter address',
                            'required' => true,
                            'validation' => 'address'
                        ],
                        [
                            'key' => 'budget_range',
                            'label' => 'Budget Range',
                            'placeholder' => 'Enter budget range',
                            'required' => false,
                            'validation' => 'currency'
                        ]
                    ],
                    'dropdownFields' => [
                        [
                            'key' => 'source',
                            'label' => 'Source',
                            'placeholder' => 'Select',
                            'required' => true,
                            'options' => ['Referral', 'Website', 'Walk-in', 'Social Media', 'Advertisement', 'Cold Call']
                        ],
                        [
                            'key' => 'urgency',
                            'label' => 'Urgency',
                            'placeholder' => 'Select',
                            'required' => true,
                            'options' => ['High', 'Medium', 'Low']
                        ],
                        [
                            'key' => 'requirement_type',
                            'label' => 'Requirement Type',
                            'placeholder' => 'Select',
                            'required' => true,
                            'options' => ['CCTV', 'Networking', 'Biometric', 'Access Control', 'Fire Safety', 'Other']
                        ],
                        [
                            'key' => 'industry_type',
                            'label' => 'Industry Type',
                            'placeholder' => 'Select',
                            'required' => true,
                            'options' => ['Pharma', 'School', 'Manufacturing', 'Retail', 'Healthcare', 'IT', 'Banking', 'Other']
                        ],
                        [
                            'key' => 'lead_status',
                            'label' => 'Lead Status',
                            'placeholder' => 'Select',
                            'required' => true,
                            'options' => ['Hold', 'Converted', 'Lost', 'New', 'Qualified', 'Unqualified']
                        ],
                        [
                            'key' => 'type',
                            'label' => 'Type',
                            'placeholder' => 'Select',
                            'required' => true,
                            'options' => ['AMC', 'Other']
                        ]
                    ],
                    'fileUpload' => [
                        'key' => 'document',
                        'label' => 'Upload photo',
                        'placeholder' => 'Click to upload',
                        'acceptedTypes' => ['image/png', 'image/jpg', 'image/jpeg', 'application/pdf'],
                        'maxSizeBytes' => 2097152,
                        'description' => 'Aadhar Card Image in PNG or JPG (max 2Mb)',
                        'required' => false
                    ],
                    'submitButton' => [
                        'text' => 'Submit',
                        'action' => 'onSubmitLead'
                    ]
                ]
            ]
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

function handleLeadDetailsModalSchema() {
    $leadId = $_GET['lead_id'] ?? 'L-001';

    // Mock lead data based on lead_id
    $leadData = [
        'L-001' => [
            'id' => 'L-001',
            'name' => 'Khushi Yadav',
            'phone' => '+91 **** ** ****',
            'company' => 'ABCD Ltd',
            'industry' => 'Pharma',
            'email' => 'example@.com',
            'urgency' => 'High',
            'status' => 'Hold',
            'source' => 'Website',
            'requirement' => 'CCTV',
            'budget' => '50k',
            'type' => 'Non-AMC',
            'address' => 'Office No 501, 5th Floor, Ghanshyam Enclave, New Link Rd, Kandivali West, Mumbai, Maharashtra 400067'
        ],
        'L-002' => [
            'id' => 'L-002',
            'name' => 'Rajesh Kumar',
            'phone' => '+91 **** ** ****',
            'company' => 'Tech Solutions',
            'industry' => 'Manufacturing',
            'email' => 'rajesh@techsol.com',
            'urgency' => 'Medium',
            'status' => 'Qualified',
            'source' => 'Referral',
            'requirement' => 'Networking',
            'budget' => '75k',
            'type' => 'AMC',
            'address' => 'Plot 123, Industrial Area, Pune, Maharashtra 411001'
        ],
        'L-003' => [
            'id' => 'L-003',
            'name' => 'Priya Sharma',
            'phone' => '+91 **** ** ****',
            'company' => 'Healthcare Plus',
            'industry' => 'Healthcare',
            'email' => 'priya@healthcareplus.com',
            'urgency' => 'Low',
            'status' => 'New',
            'source' => 'Walk-in',
            'requirement' => 'Biometric',
            'budget' => '30k',
            'type' => 'Other',
            'address' => 'Medical Center, Sector 15, Noida, Uttar Pradesh 201301'
        ]
    ];

    $lead = $leadData[$leadId] ?? $leadData['L-001'];

    $schema = [
        'type' => 'modal',
        'title' => 'Lead Details',
        'lead' => $lead,
        'actions' => [
            [
                'type' => 'call',
                'label' => 'Call',
                'icon' => 'phone',
                'action' => 'onCallLead',
                'backgroundColor' => '#007C2F',
                'textColor' => '#FFFFFF'
            ],
            [
                'type' => 'chat',
                'label' => 'Chat',
                'icon' => 'chat',
                'action' => 'onChatLead',
                'backgroundColor' => '#007C2F',
                'textColor' => '#FFFFFF'
            ],
            [
                'type' => 'edit',
                'label' => 'Edit',
                'icon' => 'edit',
                'action' => 'onEditLead',
                'backgroundColor' => '#FF9800',
                'textColor' => '#FFFFFF'
            ],
            [
                'type' => 'delete',
                'label' => 'Delete',
                'icon' => 'delete',
                'action' => 'onDeleteLead',
                'backgroundColor' => '#F44336',
                'textColor' => '#FFFFFF'
            ]
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

// Follow-Up Management Handler Functions
function handleFollowUpScreenSchema() {
    $schema = [
        'type' => 'screen',
        'title' => 'Follow-Up',
        'appbar' => [
            'title' => 'Follow-Up',
            'backgroundColor' => '#007C2F',
            'foregroundColor' => '#FFFFFF',
            'showBackButton' => true,
            'actions' => [
                [
                    'type' => 'notification_bell',
                    'hasUnread' => true,
                    'count' => 2,
                    'action' => 'onNotificationTap'
                ]
            ]
        ],
        'body' => [
            'type' => 'scroll_view',
            'padding' => ['all' => 16],
            'children' => [
                [
                    'type' => 'search_filter_section',
                    'searchHint' => 'Search follow-ups...',
                    'searchAction' => 'onSearchChanged',
                    'filterAction' => 'onFilterTap'
                ],
                [
                    'type' => 'follow_up_list',
                    'followUps' => [
                        [
                            'id' => 'F-001',
                            'leadId' => 'L-001',
                            'contactName' => 'Khushi Yadav',
                            'company' => 'ABCD Ltd',
                            'phone' => '+91 **** ** ****',
                            'email' => 'khushi@abcdltd.com',
                            'scheduledDate' => '02 Apr 2025',
                            'scheduledTime' => '11:00 AM',
                            'status' => 'Scheduled',
                            'priority' => 'High',
                            'type' => 'Sales Call',
                            'objective' => 'Discuss CCTV requirements',
                            'notes' => 'Interested in Mac support service',
                            'actions' => [
                                ['type' => 'view', 'action' => 'onFollowUpView'],
                                ['type' => 'edit', 'action' => 'onFollowUpEdit'],
                                ['type' => 'more', 'action' => 'onFollowUpMore']
                            ]
                        ],
                        [
                            'id' => 'F-002',
                            'leadId' => 'L-002',
                            'contactName' => 'Rajesh Kumar',
                            'company' => 'Tech Solutions Inc',
                            'phone' => '+91 **** ** ****',
                            'email' => 'rajesh@techsolutions.com',
                            'scheduledDate' => '03 Apr 2025',
                            'scheduledTime' => '02:30 PM',
                            'status' => 'In Progress',
                            'priority' => 'Medium',
                            'type' => 'Product Demo',
                            'objective' => 'Demonstrate security system features',
                            'notes' => 'Requires technical presentation',
                            'actions' => [
                                ['type' => 'view', 'action' => 'onFollowUpView'],
                                ['type' => 'edit', 'action' => 'onFollowUpEdit'],
                                ['type' => 'more', 'action' => 'onFollowUpMore']
                            ]
                        ],
                        [
                            'id' => 'F-003',
                            'leadId' => 'L-003',
                            'contactName' => 'Priya Sharma',
                            'company' => 'Healthcare Plus',
                            'phone' => '+91 **** ** ****',
                            'email' => 'priya@healthcareplus.com',
                            'scheduledDate' => '01 Apr 2025',
                            'scheduledTime' => '09:00 AM',
                            'status' => 'Overdue',
                            'priority' => 'High',
                            'type' => 'Proposal Review',
                            'objective' => 'Review security proposal',
                            'notes' => 'Budget approval pending',
                            'actions' => [
                                ['type' => 'view', 'action' => 'onFollowUpView'],
                                ['type' => 'edit', 'action' => 'onFollowUpEdit'],
                                ['type' => 'more', 'action' => 'onFollowUpMore']
                            ]
                        ],
                        [
                            'id' => 'F-004',
                            'leadId' => 'L-004',
                            'contactName' => 'Amit Patel',
                            'company' => 'Retail Chain Ltd',
                            'phone' => '+91 **** ** ****',
                            'email' => 'amit@retailchain.com',
                            'scheduledDate' => '05 Apr 2025',
                            'scheduledTime' => '04:00 PM',
                            'status' => 'Completed',
                            'priority' => 'Low',
                            'type' => 'Contract Discussion',
                            'objective' => 'Finalize contract terms',
                            'notes' => 'Ready to sign agreement',
                            'actions' => [
                                ['type' => 'view', 'action' => 'onFollowUpView'],
                                ['type' => 'edit', 'action' => 'onFollowUpEdit'],
                                ['type' => 'more', 'action' => 'onFollowUpMore']
                            ]
                        ],
                        [
                            'id' => 'F-005',
                            'leadId' => 'L-005',
                            'contactName' => 'Sneha Gupta',
                            'company' => 'Finance Corp',
                            'phone' => '+91 **** ** ****',
                            'email' => 'sneha@financecorp.com',
                            'scheduledDate' => '06 Apr 2025',
                            'scheduledTime' => '10:30 AM',
                            'status' => 'Cancelled',
                            'priority' => 'Medium',
                            'type' => 'Sales Call',
                            'objective' => 'Initial requirement discussion',
                            'notes' => 'Client postponed indefinitely',
                            'actions' => [
                                ['type' => 'view', 'action' => 'onFollowUpView'],
                                ['type' => 'edit', 'action' => 'onFollowUpEdit'],
                                ['type' => 'more', 'action' => 'onFollowUpMore']
                            ]
                        ]
                    ]
                ]
            ]
        ],
        'floatingActionButton' => [
            'type' => 'add_follow_up',
            'icon' => 'add',
            'label' => 'Add Follow-Up',
            'action' => 'onAddFollowUp'
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

function handleNewFollowUpScreenSchema() {
    $schema = [
        'type' => 'screen',
        'title' => 'New Follow-Up',
        'appbar' => [
            'title' => 'New Follow-Up',
            'backgroundColor' => '#007C2F',
            'foregroundColor' => '#FFFFFF',
            'showBackButton' => true,
            'actions' => [
                [
                    'type' => 'notification_bell',
                    'hasUnread' => true,
                    'count' => 2,
                    'action' => 'onNotificationTap'
                ]
            ]
        ],
        'body' => [
            'type' => 'scroll_view',
            'padding' => ['all' => 16],
            'children' => [
                [
                    'type' => 'form_section',
                    'title' => 'Follow-Up Information',
                    'fields' => [
                        [
                            'type' => 'text_field',
                            'key' => 'leadId',
                            'label' => 'Lead ID',
                            'hint' => 'Enter lead ID',
                            'required' => true,
                            'validation' => 'required'
                        ],
                        [
                            'type' => 'text_field',
                            'key' => 'contactName',
                            'label' => 'Contact Name',
                            'hint' => 'Enter contact name',
                            'required' => true,
                            'validation' => 'required'
                        ],
                        [
                            'type' => 'text_field',
                            'key' => 'phone',
                            'label' => 'Contact Number',
                            'hint' => '+91',
                            'required' => true,
                            'validation' => 'phone',
                            'keyboardType' => 'phone'
                        ],
                        [
                            'type' => 'text_field',
                            'key' => 'email',
                            'label' => 'Email',
                            'hint' => 'Enter email address',
                            'required' => true,
                            'validation' => 'email',
                            'keyboardType' => 'email'
                        ],
                        [
                            'type' => 'text_field',
                            'key' => 'company',
                            'label' => 'Company Name',
                            'hint' => 'Enter company name',
                            'required' => true,
                            'validation' => 'required'
                        ],
                        [
                            'type' => 'text_field',
                            'key' => 'objective',
                            'label' => 'Follow-up Objective',
                            'hint' => 'Enter follow-up objective',
                            'required' => true,
                            'validation' => 'required'
                        ],
                        [
                            'type' => 'dropdown_field',
                            'key' => 'priority',
                            'label' => 'Priority Level',
                            'hint' => 'Select priority',
                            'required' => true,
                            'options' => [
                                ['value' => 'High', 'label' => 'High'],
                                ['value' => 'Medium', 'label' => 'Medium'],
                                ['value' => 'Low', 'label' => 'Low']
                            ]
                        ],
                        [
                            'type' => 'dropdown_field',
                            'key' => 'type',
                            'label' => 'Follow-up Type',
                            'hint' => 'Select type',
                            'required' => true,
                            'options' => [
                                ['value' => 'Sales Call', 'label' => 'Sales Call'],
                                ['value' => 'Product Demo', 'label' => 'Product Demo'],
                                ['value' => 'Proposal Review', 'label' => 'Proposal Review'],
                                ['value' => 'Contract Discussion', 'label' => 'Contract Discussion'],
                                ['value' => 'Technical Meeting', 'label' => 'Technical Meeting'],
                                ['value' => 'Site Visit', 'label' => 'Site Visit']
                            ]
                        ],
                        [
                            'type' => 'dropdown_field',
                            'key' => 'status',
                            'label' => 'Status',
                            'hint' => 'Select status',
                            'required' => true,
                            'options' => [
                                ['value' => 'Scheduled', 'label' => 'Scheduled'],
                                ['value' => 'In Progress', 'label' => 'In Progress'],
                                ['value' => 'Completed', 'label' => 'Completed'],
                                ['value' => 'Overdue', 'label' => 'Overdue'],
                                ['value' => 'Cancelled', 'label' => 'Cancelled']
                            ]
                        ],
                        [
                            'type' => 'dropdown_field',
                            'key' => 'leadSource',
                            'label' => 'Lead Source',
                            'hint' => 'Select lead source',
                            'required' => false,
                            'options' => [
                                ['value' => 'Website', 'label' => 'Website'],
                                ['value' => 'Referral', 'label' => 'Referral'],
                                ['value' => 'Cold Call', 'label' => 'Cold Call'],
                                ['value' => 'Social Media', 'label' => 'Social Media'],
                                ['value' => 'Advertisement', 'label' => 'Advertisement'],
                                ['value' => 'Trade Show', 'label' => 'Trade Show']
                            ]
                        ],
                        [
                            'type' => 'date_picker',
                            'key' => 'scheduledDate',
                            'label' => 'Scheduled Date',
                            'hint' => 'Select date',
                            'required' => true,
                            'validation' => 'required'
                        ],
                        [
                            'type' => 'time_picker',
                            'key' => 'scheduledTime',
                            'label' => 'Scheduled Time',
                            'hint' => 'Select time',
                            'required' => true,
                            'validation' => 'required'
                        ],
                        [
                            'type' => 'text_field',
                            'key' => 'notes',
                            'label' => 'Notes/Remarks',
                            'hint' => 'Enter additional notes',
                            'required' => false,
                            'maxLines' => 3
                        ]
                    ]
                ]
            ]
        ],
        'submitButton' => [
            'type' => 'submit_button',
            'label' => 'Submit',
            'action' => 'onSubmitFollowUp',
            'backgroundColor' => '#007C2F',
            'textColor' => '#FFFFFF'
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

function handleFollowUpDetailsModalSchema() {
    $followUpId = $_GET['follow_up_id'] ?? 'F-001';

    // Mock follow-up data based on follow_up_id
    $followUpData = [
        'F-001' => [
            'id' => 'F-001',
            'leadId' => 'L-001',
            'contactName' => 'Khushi Yadav',
            'company' => 'ABCD Ltd',
            'phone' => '+91 **** ** ****',
            'email' => 'khushi@abcdltd.com',
            'scheduledDate' => '02 Apr 2025',
            'scheduledTime' => '11:00 AM',
            'status' => 'Scheduled',
            'priority' => 'High',
            'type' => 'Sales Call',
            'objective' => 'Discuss CCTV requirements',
            'notes' => 'Interested in Mac support service',
            'leadSource' => 'Website',
            'createdDate' => '28 Mar 2025',
            'lastUpdated' => '30 Mar 2025'
        ],
        'F-002' => [
            'id' => 'F-002',
            'leadId' => 'L-002',
            'contactName' => 'Rajesh Kumar',
            'company' => 'Tech Solutions Inc',
            'phone' => '+91 **** ** ****',
            'email' => 'rajesh@techsolutions.com',
            'scheduledDate' => '03 Apr 2025',
            'scheduledTime' => '02:30 PM',
            'status' => 'In Progress',
            'priority' => 'Medium',
            'type' => 'Product Demo',
            'objective' => 'Demonstrate security system features',
            'notes' => 'Requires technical presentation',
            'leadSource' => 'Referral',
            'createdDate' => '29 Mar 2025',
            'lastUpdated' => '01 Apr 2025'
        ]
    ];

    $followUp = $followUpData[$followUpId] ?? $followUpData['F-001'];

    $schema = [
        'type' => 'modal',
        'title' => 'Follow-Up Details',
        'followUpData' => $followUp,
        'content' => [
            'type' => 'follow_up_details',
            'sections' => [
                [
                    'title' => 'Contact Information',
                    'fields' => [
                        ['label' => 'Lead ID', 'value' => $followUp['leadId']],
                        ['label' => 'Contact Name', 'value' => $followUp['contactName']],
                        ['label' => 'Company', 'value' => $followUp['company']],
                        ['label' => 'Phone', 'value' => $followUp['phone']],
                        ['label' => 'Email', 'value' => $followUp['email']]
                    ]
                ],
                [
                    'title' => 'Follow-Up Details',
                    'fields' => [
                        ['label' => 'Scheduled Date', 'value' => $followUp['scheduledDate']],
                        ['label' => 'Scheduled Time', 'value' => $followUp['scheduledTime']],
                        ['label' => 'Status', 'value' => $followUp['status']],
                        ['label' => 'Priority', 'value' => $followUp['priority']],
                        ['label' => 'Type', 'value' => $followUp['type']],
                        ['label' => 'Objective', 'value' => $followUp['objective']]
                    ]
                ],
                [
                    'title' => 'Additional Information',
                    'fields' => [
                        ['label' => 'Notes', 'value' => $followUp['notes']],
                        ['label' => 'Lead Source', 'value' => $followUp['leadSource']],
                        ['label' => 'Created Date', 'value' => $followUp['createdDate']],
                        ['label' => 'Last Updated', 'value' => $followUp['lastUpdated']]
                    ]
                ]
            ]
        ],
        'actions' => [
            [
                'type' => 'call',
                'label' => 'Call',
                'icon' => 'phone',
                'action' => 'onCallFollowUp',
                'backgroundColor' => '#007C2F',
                'textColor' => '#FFFFFF'
            ],
            [
                'type' => 'message',
                'label' => 'Message',
                'icon' => 'message',
                'action' => 'onMessageFollowUp',
                'backgroundColor' => '#007C2F',
                'textColor' => '#FFFFFF'
            ],
            [
                'type' => 'edit',
                'label' => 'Edit',
                'icon' => 'edit',
                'action' => 'onEditFollowUp',
                'backgroundColor' => '#FF9800',
                'textColor' => '#FFFFFF'
            ],
            [
                'type' => 'convert',
                'label' => 'Convert to Lead',
                'icon' => 'transform',
                'action' => 'onConvertToLead',
                'backgroundColor' => '#2196F3',
                'textColor' => '#FFFFFF'
            ]
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

// Meeting Management Handler Functions
function handleMeetingScreenSchema() {
    $schema = [
        'type' => 'screen',
        'title' => 'Meeting',
        'appbar' => [
            'title' => 'Meeting',
            'backgroundColor' => '#007C2F',
            'foregroundColor' => '#FFFFFF',
            'showBackButton' => true,
            'actions' => [
                [
                    'type' => 'notification_bell',
                    'hasUnread' => true,
                    'count' => 3,
                    'action' => 'onNotificationTap'
                ]
            ]
        ],
        'body' => [
            'type' => 'scroll_view',
            'padding' => ['all' => 16],
            'children' => [
                [
                    'type' => 'search_filter_section',
                    'searchHint' => 'Search meetings...',
                    'searchAction' => 'onSearchChanged',
                    'filterAction' => 'onFilterTap'
                ],
                [
                    'type' => 'meeting_list',
                    'meetings' => [
                        [
                            'id' => 'M-001',
                            'leadId' => 'L-001',
                            'title' => '+91 **** ** ****',
                            'clientName' => 'Khushi Yadav',
                            'company' => 'ABCD Ltd',
                            'date' => 'May 30, 2025',
                            'time' => '11:00 AM',
                            'location' => 'ABC Corp HQ',
                            'status' => 'Scheduled',
                            'priority' => 'High',
                            'type' => 'Sales Meeting',
                            'agenda' => 'Discuss CCTV requirements and pricing',
                            'participants' => ['Khushi Yadav', 'John Smith', 'Sarah Wilson'],
                            'meetingLink' => 'https://meet.google.com/abc-defg-hij',
                            'notes' => 'Client interested in Mac support service',
                            'followUpTask' => 'Send proposal within 2 days',
                            'actions' => [
                                ['type' => 'view', 'action' => 'onMeetingView'],
                                ['type' => 'edit', 'action' => 'onMeetingEdit'],
                                ['type' => 'status', 'action' => 'onMeetingStatus', 'status' => 'Scheduled']
                            ]
                        ],
                        [
                            'id' => 'M-002',
                            'leadId' => 'L-002',
                            'title' => '+91 **** ** ****',
                            'clientName' => 'Rajesh Kumar',
                            'company' => 'Tech Solutions Pvt Ltd',
                            'date' => 'May 30, 2025',
                            'time' => '11:00 AM',
                            'location' => 'ABC Corp HQ',
                            'status' => 'Pending',
                            'priority' => 'Medium',
                            'type' => 'Product Demo',
                            'agenda' => 'Product demonstration and feature walkthrough',
                            'participants' => ['Rajesh Kumar', 'Mike Johnson'],
                            'meetingLink' => 'https://zoom.us/j/123456789',
                            'notes' => 'Interested in enterprise features',
                            'followUpTask' => 'Schedule technical discussion',
                            'actions' => [
                                ['type' => 'view', 'action' => 'onMeetingView'],
                                ['type' => 'edit', 'action' => 'onMeetingEdit'],
                                ['type' => 'status', 'action' => 'onMeetingStatus', 'status' => 'Pending']
                            ]
                        ],
                        [
                            'id' => 'M-003',
                            'leadId' => 'L-003',
                            'title' => '+91 **** ** ****',
                            'clientName' => 'Priya Sharma',
                            'company' => 'Digital Marketing Co',
                            'date' => 'May 30, 2025',
                            'time' => '11:00 AM',
                            'location' => 'ABC Corp HQ',
                            'status' => 'Confirmed',
                            'priority' => 'High',
                            'type' => 'Contract Discussion',
                            'agenda' => 'Contract terms and pricing negotiation',
                            'participants' => ['Priya Sharma', 'David Lee', 'Anna Brown'],
                            'meetingLink' => 'https://teams.microsoft.com/l/meetup-join/abc123',
                            'notes' => 'Ready to sign contract pending final terms',
                            'followUpTask' => 'Prepare final contract draft',
                            'actions' => [
                                ['type' => 'view', 'action' => 'onMeetingView'],
                                ['type' => 'edit', 'action' => 'onMeetingEdit'],
                                ['type' => 'status', 'action' => 'onMeetingStatus', 'status' => 'Confirmed']
                            ]
                        ],
                        [
                            'id' => 'M-004',
                            'leadId' => 'L-004',
                            'title' => '+91 **** ** ****',
                            'clientName' => 'Amit Patel',
                            'company' => 'Manufacturing Corp',
                            'date' => 'May 30, 2025',
                            'time' => '11:00 AM',
                            'location' => 'ABC Corp HQ',
                            'status' => 'Cancelled',
                            'priority' => 'Low',
                            'type' => 'Follow-up Meeting',
                            'agenda' => 'Follow-up on previous discussion',
                            'participants' => ['Amit Patel'],
                            'meetingLink' => '',
                            'notes' => 'Client requested to reschedule',
                            'followUpTask' => 'Reschedule for next week',
                            'actions' => [
                                ['type' => 'view', 'action' => 'onMeetingView'],
                                ['type' => 'edit', 'action' => 'onMeetingEdit'],
                                ['type' => 'status', 'action' => 'onMeetingStatus', 'status' => 'Cancelled']
                            ]
                        ],
                        [
                            'id' => 'M-005',
                            'leadId' => 'L-005',
                            'title' => '+91 **** ** ****',
                            'clientName' => 'Neha Gupta',
                            'company' => 'Retail Solutions Ltd',
                            'date' => 'May 31, 2025',
                            'time' => '2:00 PM',
                            'location' => 'Client Office',
                            'status' => 'Scheduled',
                            'priority' => 'Medium',
                            'type' => 'Technical Meeting',
                            'agenda' => 'Technical requirements discussion',
                            'participants' => ['Neha Gupta', 'Tech Team Lead'],
                            'meetingLink' => '',
                            'notes' => 'Needs custom integration solution',
                            'followUpTask' => 'Prepare technical proposal',
                            'actions' => [
                                ['type' => 'view', 'action' => 'onMeetingView'],
                                ['type' => 'edit', 'action' => 'onMeetingEdit'],
                                ['type' => 'status', 'action' => 'onMeetingStatus', 'status' => 'Scheduled']
                            ]
                        ],
                        [
                            'id' => 'M-006',
                            'leadId' => 'L-006',
                            'title' => '+91 **** ** ****',
                            'clientName' => 'Vikram Singh',
                            'company' => 'Construction Co',
                            'date' => 'June 1, 2025',
                            'time' => '10:30 AM',
                            'location' => 'Virtual Meeting',
                            'status' => 'Confirmed',
                            'priority' => 'High',
                            'type' => 'Client Presentation',
                            'agenda' => 'Final proposal presentation',
                            'participants' => ['Vikram Singh', 'Project Manager', 'Sales Director'],
                            'meetingLink' => 'https://meet.google.com/xyz-uvw-rst',
                            'notes' => 'Decision makers will be present',
                            'followUpTask' => 'Follow up within 24 hours',
                            'actions' => [
                                ['type' => 'view', 'action' => 'onMeetingView'],
                                ['type' => 'edit', 'action' => 'onMeetingEdit'],
                                ['type' => 'status', 'action' => 'onMeetingStatus', 'status' => 'Confirmed']
                            ]
                        ],
                        [
                            'id' => 'M-007',
                            'leadId' => 'L-007',
                            'title' => '+91 **** ** ****',
                            'clientName' => 'Sunita Reddy',
                            'company' => 'Healthcare Systems',
                            'date' => 'June 2, 2025',
                            'time' => '3:30 PM',
                            'location' => 'ABC Corp HQ',
                            'status' => 'Pending',
                            'priority' => 'Medium',
                            'type' => 'Sales Meeting',
                            'agenda' => 'Healthcare solution requirements',
                            'participants' => ['Sunita Reddy', 'Healthcare Specialist'],
                            'meetingLink' => '',
                            'notes' => 'Compliance requirements discussion needed',
                            'followUpTask' => 'Research compliance standards',
                            'actions' => [
                                ['type' => 'view', 'action' => 'onMeetingView'],
                                ['type' => 'edit', 'action' => 'onMeetingEdit'],
                                ['type' => 'status', 'action' => 'onMeetingStatus', 'status' => 'Pending']
                            ]
                        ]
                    ]
                ]
            ]
        ],
        'floatingActionButton' => [
            'type' => 'add_meeting',
            'action' => 'onAddMeeting',
            'icon' => 'add',
            'backgroundColor' => '#007C2F'
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

function handleNewMeetingScreenSchema() {
    $schema = [
        'type' => 'screen',
        'title' => 'New Meeting',
        'appbar' => [
            'title' => 'New Meeting',
            'backgroundColor' => '#007C2F',
            'foregroundColor' => '#FFFFFF',
            'showBackButton' => true,
            'actions' => [
                [
                    'type' => 'notification_bell',
                    'hasUnread' => true,
                    'count' => 3,
                    'action' => 'onNotificationTap'
                ]
            ]
        ],
        'body' => [
            'type' => 'scroll_view',
            'padding' => ['all' => 16],
            'children' => [
                [
                    'type' => 'form_section',
                    'title' => 'Meeting Information',
                    'fields' => [
                        [
                            'type' => 'text_field',
                            'key' => 'leadId',
                            'label' => 'Lead ID',
                            'required' => true,
                            'validation' => 'required'
                        ],
                        [
                            'type' => 'text_field',
                            'key' => 'clientName',
                            'label' => 'Client / Lead Name',
                            'required' => true,
                            'validation' => 'required'
                        ],
                        [
                            'type' => 'date_picker',
                            'key' => 'meetingDate',
                            'label' => 'Date',
                            'required' => true,
                            'validation' => 'required'
                        ],
                        [
                            'type' => 'time_picker',
                            'key' => 'meetingTime',
                            'label' => 'Time',
                            'required' => true,
                            'validation' => 'required'
                        ],
                        [
                            'type' => 'dropdown',
                            'key' => 'status',
                            'label' => 'Status',
                            'required' => true,
                            'options' => ['Scheduled', 'Pending', 'Confirmed', 'Cancelled'],
                            'placeholder' => 'Select'
                        ],
                        [
                            'type' => 'text_field',
                            'key' => 'meetingTitle',
                            'label' => 'Meeting Title',
                            'required' => true,
                            'validation' => 'required'
                        ],
                        [
                            'type' => 'dropdown',
                            'key' => 'meetingType',
                            'label' => 'Meeting Type',
                            'required' => true,
                            'options' => ['Sales Meeting', 'Product Demo', 'Follow-up Meeting', 'Contract Discussion', 'Technical Meeting', 'Client Presentation'],
                            'placeholder' => 'Select'
                        ],
                        [
                            'type' => 'text_field',
                            'key' => 'location',
                            'label' => 'Location / Meeting Link',
                            'required' => false
                        ],
                        [
                            'type' => 'text_area',
                            'key' => 'agenda',
                            'label' => 'Meeting Agenda / Notes',
                            'required' => false,
                            'maxLines' => 3
                        ],
                        [
                            'type' => 'text_field',
                            'key' => 'followUpTask',
                            'label' => 'Follow-up Task',
                            'required' => false
                        ],
                        [
                            'type' => 'dropdown',
                            'key' => 'priority',
                            'label' => 'Priority',
                            'required' => true,
                            'options' => ['High', 'Medium', 'Low'],
                            'placeholder' => 'Select'
                        ],
                        [
                            'type' => 'dropdown',
                            'key' => 'duration',
                            'label' => 'Duration',
                            'required' => true,
                            'options' => ['30 minutes', '1 hour', '1.5 hours', '2 hours', 'Half day', 'Full day'],
                            'placeholder' => 'Select'
                        ],
                        [
                            'type' => 'file_upload',
                            'key' => 'attachments',
                            'label' => 'Attachments',
                            'required' => false,
                            'allowedTypes' => ['png', 'jpg', 'jpeg', 'pdf', 'doc', 'docx'],
                            'maxSize' => '2MB',
                            'placeholder' => 'Click to upload'
                        ]
                    ]
                ]
            ]
        ],
        'submitButton' => [
            'type' => 'submit',
            'label' => 'Submit',
            'action' => 'onSubmitMeeting',
            'backgroundColor' => '#007C2F',
            'textColor' => '#FFFFFF'
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

function handleMeetingDetailsModalSchema() {
    $meetingId = $_GET['meeting_id'] ?? 'M-001';

    // Mock meeting data based on meeting_id
    $meetingData = [
        'M-001' => [
            'id' => 'M-001',
            'leadId' => 'L-001',
            'title' => '+91 **** ** ****',
            'clientName' => 'Khushi Yadav',
            'company' => 'ABCD Ltd',
            'email' => 'khushi@abcdltd.com',
            'phone' => '+91 **** ** ****',
            'date' => 'May 30, 2025',
            'time' => '11:00 AM',
            'location' => 'ABC Corp HQ',
            'status' => 'Scheduled',
            'priority' => 'High',
            'type' => 'Sales Meeting',
            'agenda' => 'Discuss CCTV requirements and pricing',
            'participants' => ['Khushi Yadav', 'John Smith', 'Sarah Wilson'],
            'meetingLink' => 'https://meet.google.com/abc-defg-hij',
            'notes' => 'Client interested in Mac support service',
            'followUpTask' => 'Send proposal within 2 days',
            'duration' => '1 hour'
        ],
        'M-002' => [
            'id' => 'M-002',
            'leadId' => 'L-002',
            'title' => '+91 **** ** ****',
            'clientName' => 'Rajesh Kumar',
            'company' => 'Tech Solutions Pvt Ltd',
            'email' => 'rajesh@techsolutions.com',
            'phone' => '+91 **** ** ****',
            'date' => 'May 30, 2025',
            'time' => '11:00 AM',
            'location' => 'ABC Corp HQ',
            'status' => 'Pending',
            'priority' => 'Medium',
            'type' => 'Product Demo',
            'agenda' => 'Product demonstration and feature walkthrough',
            'participants' => ['Rajesh Kumar', 'Mike Johnson'],
            'meetingLink' => 'https://zoom.us/j/123456789',
            'notes' => 'Interested in enterprise features',
            'followUpTask' => 'Schedule technical discussion',
            'duration' => '1.5 hours'
        ]
    ];

    $meeting = $meetingData[$meetingId] ?? $meetingData['M-001'];

    $schema = [
        'type' => 'modal',
        'title' => 'Meeting Details',
        'meetingData' => $meeting,
        'content' => [
            'type' => 'meeting_details',
            'sections' => [
                [
                    'title' => 'Contact Information',
                    'fields' => [
                        ['label' => 'Lead ID', 'value' => $meeting['leadId']],
                        ['label' => 'Meeting ID', 'value' => $meeting['id']],
                        ['label' => 'Name', 'value' => $meeting['clientName']],
                        ['label' => 'Title', 'value' => $meeting['title']],
                        ['label' => 'Company', 'value' => $meeting['company']],
                        ['label' => 'Email', 'value' => $meeting['email']],
                        ['label' => 'Phone', 'value' => $meeting['phone']]
                    ]
                ],
                [
                    'title' => 'Meeting Details',
                    'fields' => [
                        ['label' => 'Date & Time', 'value' => $meeting['date'] . ' - ' . $meeting['time']],
                        ['label' => 'Status', 'value' => $meeting['status']],
                        ['label' => 'Type', 'value' => $meeting['type']],
                        ['label' => 'Priority', 'value' => $meeting['priority']],
                        ['label' => 'Duration', 'value' => $meeting['duration']],
                        ['label' => 'Location / Meeting Link', 'value' => $meeting['location']],
                        ['label' => 'Meeting Agenda / Notes', 'value' => $meeting['agenda']],
                        ['label' => 'Follow-up Task', 'value' => $meeting['followUpTask']],
                        ['label' => 'Participants', 'value' => implode(', ', $meeting['participants'])]
                    ]
                ]
            ]
        ],
        'actions' => [
            [
                'type' => 'call',
                'label' => 'Call',
                'icon' => 'phone',
                'action' => 'onCallMeeting',
                'backgroundColor' => '#4CAF50',
                'textColor' => '#FFFFFF'
            ],
            [
                'type' => 'chat',
                'label' => 'Chat',
                'icon' => 'chat',
                'action' => 'onChatMeeting',
                'backgroundColor' => '#4CAF50',
                'textColor' => '#FFFFFF'
            ],
            [
                'type' => 'edit',
                'label' => 'Edit',
                'icon' => 'edit',
                'action' => 'onEditMeeting',
                'backgroundColor' => '#FF9800',
                'textColor' => '#FFFFFF'
            ],
            [
                'type' => 'delete',
                'label' => 'Delete',
                'icon' => 'delete',
                'action' => 'onDeleteMeeting',
                'backgroundColor' => '#F44336',
                'textColor' => '#FFFFFF'
            ]
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

function handleProfileScreenSchema() {
    $schema = [
        'type' => 'screen',
        'title' => 'Profile',
        'appbar' => [
            'title' => 'Profile',
            'backgroundColor' => '#007C2F',
            'foregroundColor' => '#FFFFFF',
            'showBackButton' => false,
            'greeting' => [
                'text' => 'Hi, Jenny Doe',
                'style' => [
                    'fontSize' => 18,
                    'fontWeight' => 'bold',
                    'color' => '#FFFFFF'
                ]
            ],
            'actions' => [
                [
                    'type' => 'notification_bell',
                    'hasUnread' => true,
                    'count' => 3,
                    'action' => 'onNotificationTap'
                ]
            ]
        ],
        'body' => [
            [
                'type' => 'status_section',
                'padding' => ['all' => 16],
                'children' => [
                    [
                        'type' => 'status_cards_row',
                        'children' => [
                            [
                                'type' => 'status_card',
                                'flex' => 1,
                                'backgroundColor' => '#E8F5E8',
                                'borderColor' => '#4CAF50',
                                'icon' => 'login',
                                'iconColor' => '#4CAF50',
                                'title' => 'Login',
                                'titleColor' => '#4CAF50',
                                'time' => '00:00 AM',
                                'timeColor' => '#A5D6A7'
                            ],
                            [
                                'type' => 'status_card',
                                'flex' => 1,
                                'backgroundColor' => '#FFEBEE',
                                'borderColor' => '#F44336',
                                'icon' => 'logout',
                                'iconColor' => '#F44336',
                                'title' => 'Logout',
                                'titleColor' => '#F44336',
                                'time' => '00:00 PM',
                                'timeColor' => '#FFCDD2'
                            ]
                        ]
                    ]
                ]
            ],
            [
                'type' => 'menu_section',
                'padding' => ['horizontal' => 16, 'top' => 8],
                'children' => [
                    [
                        'type' => 'menu_item',
                        'icon' => 'info',
                        'iconColor' => '#007C2F',
                        'title' => 'Personal info',
                        'action' => 'onPersonalInfo',
                        'showArrow' => true
                    ],
                    [
                        'type' => 'menu_item',
                        'icon' => 'assignment',
                        'iconColor' => '#007C2F',
                        'title' => 'Attendance',
                        'action' => 'onAttendance',
                        'showArrow' => true
                    ],
                    [
                        'type' => 'menu_item',
                        'icon' => 'verified_user',
                        'iconColor' => '#007C2F',
                        'title' => 'KYC Log',
                        'action' => 'onKYCLog',
                        'showArrow' => true
                    ],
                    [
                        'type' => 'menu_item',
                        'icon' => 'support_agent',
                        'iconColor' => '#007C2F',
                        'title' => 'Help & Support',
                        'action' => 'onHelpSupport',
                        'showArrow' => true
                    ],
                    [
                        'type' => 'menu_item',
                        'icon' => 'description',
                        'iconColor' => '#007C2F',
                        'title' => 'Privacy policy',
                        'action' => 'onPrivacyPolicy',
                        'showArrow' => true
                    ]
                ]
            ]
        ],
        'userData' => [
            'name' => 'Jenny Doe',
            'role' => 'Sales Person',
            'email' => 'jenny.doe@cracktech.com',
            'phone' => '+91 98765 43210',
            'employeeId' => 'CT-SP-001',
            'department' => 'Sales',
            'joinDate' => '2024-01-15',
            'loginTime' => '09:00 AM',
            'logoutTime' => '06:00 PM',
            'lastLogin' => '2025-09-24 09:00:00',
            'lastLogout' => '2025-09-23 18:00:00'
        ]
    ];

    echo json_encode($schema, JSON_PRETTY_PRINT);
}

?>
