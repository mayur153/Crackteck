<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Validator;
use App\Models\User;
use App\Models\UserLocation;
use App\Models\UserSession;

class LocationController extends Controller
{
    /**
     * Store user location.
     */
    public function store(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'latitude' => 'required|numeric|between:-90,90',
            'longitude' => 'required|numeric|between:-180,180',
            'accuracy' => 'nullable|numeric|min:0',
            'address' => 'nullable|string|max:500',
            'location_type' => 'nullable|string|in:current,home,work',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $validator->errors()
            ], 422);
        }

        // Get authenticated user from token
        $token = $request->bearerToken();
        if (!$token) {
            return response()->json([
                'success' => false,
                'message' => 'Authentication token required'
            ], 401);
        }

        $session = UserSession::findValidSession($token);
        if (!$session) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid or expired session'
            ], 401);
        }

        $user = $session->user;

        // Store location
        $location = UserLocation::storeForUser(
            $user,
            $request->latitude,
            $request->longitude,
            [
                'address' => $request->address,
                'accuracy' => $request->accuracy,
                'location_type' => $request->location_type ?? 'current',
                'timestamp' => now()->toISOString(),
            ]
        );

        return response()->json([
            'success' => true,
            'message' => 'Location stored successfully',
            'location' => [
                'id' => $location->id,
                'latitude' => $location->latitude,
                'longitude' => $location->longitude,
                'address' => $location->address,
                'accuracy' => $location->accuracy,
                'stored_at' => $location->created_at->toISOString(),
            ],
            'next_action' => 'dashboard_redirect'
        ]);
    }

    /**
     * Get user's location history.
     */
    public function index(Request $request): JsonResponse
    {
        $token = $request->bearerToken();
        if (!$token) {
            return response()->json([
                'success' => false,
                'message' => 'Authentication token required'
            ], 401);
        }

        $session = UserSession::findValidSession($token);
        if (!$session) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid or expired session'
            ], 401);
        }

        $user = $session->user;
        $locations = $user->locations()
                         ->orderBy('created_at', 'desc')
                         ->limit(10)
                         ->get();

        return response()->json([
            'success' => true,
            'locations' => $locations->map(function ($location) {
                return [
                    'id' => $location->id,
                    'latitude' => $location->latitude,
                    'longitude' => $location->longitude,
                    'address' => $location->address,
                    'accuracy' => $location->accuracy,
                    'location_type' => $location->location_type,
                    'is_active' => $location->is_active,
                    'created_at' => $location->created_at->toISOString(),
                ];
            })
        ]);
    }

    /**
     * Get current active location.
     */
    public function current(Request $request): JsonResponse
    {
        $token = $request->bearerToken();
        if (!$token) {
            return response()->json([
                'success' => false,
                'message' => 'Authentication token required'
            ], 401);
        }

        $session = UserSession::findValidSession($token);
        if (!$session) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid or expired session'
            ], 401);
        }

        $user = $session->user;
        $currentLocation = $user->locations()
                               ->where('is_active', true)
                               ->where('location_type', 'current')
                               ->latest()
                               ->first();

        if (!$currentLocation) {
            return response()->json([
                'success' => false,
                'message' => 'No current location found'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'location' => [
                'id' => $currentLocation->id,
                'latitude' => $currentLocation->latitude,
                'longitude' => $currentLocation->longitude,
                'address' => $currentLocation->address,
                'accuracy' => $currentLocation->accuracy,
                'stored_at' => $currentLocation->created_at->toISOString(),
            ]
        ]);
    }
}
