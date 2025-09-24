<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Validator;
use App\Models\User;
use App\Models\Otp;
use App\Models\UserSession;
use App\Models\FieldExecutiveProfile;
use App\Models\DeliveryPersonProfile;
use App\Models\SalesPersonProfile;

class AuthController extends Controller
{
    /**
     * Check if user exists and send OTP for login.
     */
    public function login(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'country_code' => 'required|string|max:5',
            'phone_number' => 'required|string|max:15',
            'role_id' => 'required|integer|in:1,2,3',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $validator->errors()
            ], 422);
        }

        $fullPhone = $request->country_code . $request->phone_number;
        
        // Check if user exists with this phone and role
        $user = User::where('phone', $request->phone_number)
                   ->where('country_code', $request->country_code)
                   ->where('role_id', $request->role_id)
                   ->first();

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'User not found. Please sign up first.',
                'action' => 'redirect_to_signup'
            ], 404);
        }

        // Generate and send OTP
        $otp = Otp::createForPhone($fullPhone, [
            'user_id' => $user->id,
            'role_id' => $request->role_id,
            'action' => 'login'
        ]);

        return response()->json([
            'success' => true,
            'message' => 'OTP sent successfully',
            'otp_token' => base64_encode($fullPhone),
            'expires_in' => 300, // 5 minutes
            'user_exists' => true
        ]);
    }

    /**
     * Register new user and send OTP for verification.
     */
    public function signup(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'country_code' => 'required|string|max:5',
            'phone_number' => 'required|string|max:15',
            'email' => 'required|email|max:255',
            'role_id' => 'required|integer|in:1,2,3',
            'address' => 'required|string',
            'aadhaar_number' => 'required|string',
            'pan_number' => 'required|string',
            // Role-specific fields
            'expertise' => 'required_if:role_id,1|string|nullable',
            'additional_expertise' => 'nullable|string',
            'license_number' => 'required_if:role_id,2|string|nullable',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $validator->errors()
            ], 422);
        }

        $fullPhone = $request->country_code . $request->phone_number;

        // Check if user already exists
        $existingUser = User::where('phone', $request->phone_number)
                           ->where('country_code', $request->country_code)
                           ->where('role_id', $request->role_id)
                           ->first();

        if ($existingUser) {
            return response()->json([
                'success' => false,
                'message' => 'User already exists with this phone number and role. Please login instead.',
                'action' => 'redirect_to_login'
            ], 409);
        }

        // Create user
        $user = User::create([
            'name' => $request->name,
            'email' => $request->email,
            'country_code' => $request->country_code,
            'phone' => $request->phone_number,
            'role_id' => $request->role_id,
        ]);

        // Create role-specific profile
        $this->createRoleProfile($user, $request);

        // Generate and send OTP
        $otp = Otp::createForPhone($fullPhone, [
            'user_id' => $user->id,
            'role_id' => $request->role_id,
            'action' => 'signup'
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Account created successfully! OTP sent for verification.',
            'otp_token' => base64_encode($fullPhone),
            'expires_in' => 300, // 5 minutes
            'user_id' => $user->id
        ]);
    }

    /**
     * Verify OTP and complete authentication.
     */
    public function verifyOtp(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'otp_token' => 'required|string',
            'otp' => 'required|string|size:6',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $validator->errors()
            ], 422);
        }

        $phone = base64_decode($request->otp_token);
        $otpRecord = Otp::findValidOtp($phone, $request->otp);

        if (!$otpRecord) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid or expired OTP'
            ], 400);
        }

        // Mark OTP as verified
        $otpRecord->markAsVerified();

        // Get user
        $userId = $otpRecord->metadata['user_id'] ?? null;
        $user = User::find($userId);

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'User not found'
            ], 404);
        }

        // Mark phone as verified
        if (!$user->phone_verified_at) {
            $user->update(['phone_verified_at' => now()]);
        }

        // Create session
        $session = UserSession::createForUser($user, [
            'device_info' => $request->header('User-Agent'),
            'ip_address' => $request->ip()
        ]);

        return response()->json([
            'success' => true,
            'message' => 'OTP verified successfully',
            'token' => $session->token,
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'phone' => $user->full_phone,
                'role_id' => $user->role_id,
                'role_name' => $user->role->display_name ?? 'Unknown'
            ],
            'next_action' => 'location_screen'
        ]);
    }

    /**
     * Create role-specific profile.
     */
    private function createRoleProfile(User $user, Request $request): void
    {
        $baseData = [
            'user_id' => $user->id,
            'aadhaar' => $request->aadhaar_number,
            'pan' => $request->pan_number,
            'address' => $request->address,
        ];

        switch ($user->role_id) {
            case 1: // Field Executive
                FieldExecutiveProfile::create(array_merge($baseData, [
                    'expertise' => $request->expertise,
                    'additional_expertise' => $request->additional_expertise,
                ]));
                break;

            case 2: // Delivery Person
                DeliveryPersonProfile::create(array_merge($baseData, [
                    'license_number' => $request->license_number,
                ]));
                break;

            case 3: // Sales Person
                SalesPersonProfile::create($baseData);
                break;
        }
    }

    /**
     * Logout user by revoking session.
     */
    public function logout(Request $request): JsonResponse
    {
        $token = $request->bearerToken();
        
        if ($token) {
            $session = UserSession::where('token', $token)->first();
            if ($session) {
                $session->revoke();
            }
        }

        return response()->json([
            'success' => true,
            'message' => 'Logged out successfully'
        ]);
    }
}
