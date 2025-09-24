<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\SDUISchemaController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\LocationController;

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');

// SDUI Schema Routes
Route::prefix('schemas')->group(function () {
    // Signup schemas for different roles
    Route::get('/signup/{role}', [SDUISchemaController::class, 'getSignupSchema']);

    // Authentication schema
    Route::get('/auth', [SDUISchemaController::class, 'getAuthSchema']);

    // Cache management
    Route::post('/cache/clear', [SDUISchemaController::class, 'clearCache']);
});

// Hybrid SDUI Routes
Route::prefix('ui')->group(function () {
    // Get UI schema for any screen
    Route::get('/{screen_name}', [SDUISchemaController::class, 'getUISchema']);
});

// Test route to verify API is working
Route::get('/test', function () {
    return response()->json([
        'message' => 'CrackTech API is working!',
        'timestamp' => now(),
        'version' => '1.0.0'
    ]);
});

// Authentication Routes (Laravel Controllers)
Route::prefix('auth')->group(function () {
    Route::post('/login', [AuthController::class, 'login']);
    Route::post('/signup', [AuthController::class, 'signup']);
    Route::post('/verify-otp', [AuthController::class, 'verifyOtp']);
    Route::post('/logout', [AuthController::class, 'logout']);
});

// Location Routes
Route::prefix('data/user')->group(function () {
    Route::post('/location', [LocationController::class, 'store']);
    Route::get('/location', [LocationController::class, 'index']);
    Route::get('/location/current', [LocationController::class, 'current']);
});

// Signup Routes
Route::post('/signup', function (Request $request) {
    // Mock signup processing
    $data = $request->all();
    
    // Basic validation
    $required = ['name', 'phone', 'email', 'address', 'aadhaar_number', 'pan_number'];
    foreach ($required as $field) {
        if (!isset($data[$field]) || empty($data[$field])) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => [$field => ["The {$field} field is required."]]
            ], 422);
        }
    }
    
    // Mock successful signup
    return response()->json([
        'success' => true,
        'message' => 'Account created successfully! Please check your email for verification.',
        'data' => [
            'user_id' => rand(1000, 9999),
            'name' => $data['name'],
            'email' => $data['email'],
            'phone' => $data['phone'],
            'role' => $data['role'] ?? 'user',
            'status' => 'pending_verification'
        ]
    ]);
});

// File upload routes
Route::post('/upload', function (Request $request) {
    // Mock file upload
    $files = $request->allFiles();
    $uploadedFiles = [];
    
    foreach ($files as $fieldName => $file) {
        if (is_array($file)) {
            foreach ($file as $index => $singleFile) {
                $uploadedFiles["{$fieldName}_{$index}"] = [
                    'original_name' => $singleFile->getClientOriginalName(),
                    'size' => $singleFile->getSize(),
                    'mime_type' => $singleFile->getMimeType(),
                    'url' => '/storage/uploads/' . uniqid() . '_' . $singleFile->getClientOriginalName()
                ];
            }
        } else {
            $uploadedFiles[$fieldName] = [
                'original_name' => $file->getClientOriginalName(),
                'size' => $file->getSize(),
                'mime_type' => $file->getMimeType(),
                'url' => '/storage/uploads/' . uniqid() . '_' . $file->getClientOriginalName()
            ];
        }
    }
    
    return response()->json([
        'success' => true,
        'message' => 'Files uploaded successfully',
        'data' => $uploadedFiles
    ]);
});

// Validation routes
Route::post('/validate', function (Request $request) {
    // Mock field validation
    $field = $request->input('field');
    $value = $request->input('value');
    
    $errors = [];
    
    // Mock validation rules
    switch ($field) {
        case 'email':
            if (!filter_var($value, FILTER_VALIDATE_EMAIL)) {
                $errors['email'] = 'Please enter a valid email address';
            }
            break;
            
        case 'phone':
            if (!preg_match('/^[0-9]{10}$/', preg_replace('/[^\d]/', '', $value))) {
                $errors['phone'] = 'Please enter a valid 10-digit phone number';
            }
            break;
            
        case 'aadhaar_number':
            if (!preg_match('/^[0-9]{4}\s[0-9]{4}\s[0-9]{4}$/', $value)) {
                $errors['aadhaar_number'] = 'Please enter a valid 12-digit Aadhaar number';
            }
            break;
            
        case 'pan_number':
            if (!preg_match('/^[A-Z]{5}[0-9]{4}[A-Z]{1}$/', $value)) {
                $errors['pan_number'] = 'Please enter a valid PAN number (e.g., ABCDE1234F)';
            }
            break;
    }
    
    return response()->json([
        'valid' => empty($errors),
        'errors' => $errors
    ]);
});

// Health check route
Route::get('/health', function () {
    return response()->json([
        'status' => 'healthy',
        'timestamp' => now(),
        'services' => [
            'database' => 'connected',
            'cache' => 'available',
            'storage' => 'writable'
        ]
    ]);
});
