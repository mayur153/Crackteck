<?php

namespace App\Http\Controllers;

use App\Models\Role;
use App\Models\UIScreen;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;

/**
 * SDUI Schema Controller for serving JSON schemas to Flutter frontend
 */
class SDUISchemaController extends Controller
{
    /**
     * Get signup schema for specific role
     */
    public function getSignupSchema(Request $request, string $role): JsonResponse
    {
        try {
            Log::info("SDUI Schema request for role: {$role}");
            
            // Validate role
            $validRoles = ['field_executive', 'delivery_man', 'sales_person'];
            if (!in_array($role, $validRoles)) {
                return response()->json([
                    'error' => 'Invalid role specified',
                    'valid_roles' => $validRoles
                ], 400);
            }

            // Get schema version (for caching and A/B testing)
            $version = $request->query('version', '1.0');
            $cacheKey = "sdui_schema_signup_{$role}_v{$version}";

            // Try to get from cache first
            $schema = Cache::get($cacheKey);
            
            if (!$schema) {
                Log::info("Schema not in cache, generating for role: {$role}");
                $schema = $this->generateSignupSchema($role, $version);
                
                // Cache for 1 hour
                Cache::put($cacheKey, $schema, 3600);
            } else {
                Log::info("Schema served from cache for role: {$role}");
            }

            return response()->json($schema);

        } catch (\Exception $e) {
            Log::error("Error serving SDUI schema: " . $e->getMessage());
            
            return response()->json([
                'error' => 'Failed to load schema',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get authentication schema
     */
    public function getAuthSchema(Request $request): JsonResponse
    {
        try {
            $version = $request->query('version', '1.0');
            $cacheKey = "sdui_schema_auth_v{$version}";

            $schema = Cache::get($cacheKey);
            
            if (!$schema) {
                $schema = $this->generateAuthSchema($version);
                Cache::put($cacheKey, $schema, 3600);
            }

            return response()->json($schema);

        } catch (\Exception $e) {
            Log::error("Error serving auth schema: " . $e->getMessage());
            
            return response()->json([
                'error' => 'Failed to load auth schema',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Generate signup schema based on role
     */
    private function generateSignupSchema(string $role, string $version): array
    {
        $baseSchema = [
            'type' => 'scaffold',
            'backgroundColor' => '#FFFFFF',
            'appBar' => [
                'type' => 'appBar',
                'title' => [
                    'type' => 'text',
                    'data' => 'Sign Up',
                    'style' => [
                        'color' => '#000000',
                        'fontSize' => 18,
                        'fontWeight' => 'w600'
                    ]
                ],
                'backgroundColor' => '#FFFFFF',
                'elevation' => 0,
                'centerTitle' => true,
                'leading' => [
                    'type' => 'iconButton',
                    'icon' => 'arrow_back',
                    'onPressed' => [
                        'type' => 'custom_navigate',
                        'route' => "/{$role}_login"
                    ]
                ]
            ]
        ];

        // Role-specific configurations
        $roleConfigs = [
            'field_executive' => [
                'title' => 'Field Executive',
                'color' => '#4CAF50',
                'fields' => $this->getFieldExecutiveFields(),
                'documents' => ['aadhaar_front', 'pan_card']
            ],
            'delivery_man' => [
                'title' => 'Delivery Man',
                'color' => '#4CAF50',
                'fields' => $this->getDeliveryManFields(),
                'documents' => ['aadhaar_front', 'pan_card', 'license_front', 'license_back']
            ],
            'sales_person' => [
                'title' => 'Sales Person',
                'color' => '#4CAF50',
                'fields' => $this->getSalesPersonFields(),
                'documents' => ['aadhaar_front', 'pan_card']
            ]
        ];

        $config = $roleConfigs[$role];
        
        $baseSchema['body'] = [
            'type' => 'safeArea',
            'child' => [
                'type' => 'column',
                'children' => [
                    // Header section
                    [
                        'type' => 'container',
                        'padding' => [
                            'left' => 24,
                            'right' => 24,
                            'top' => 20,
                            'bottom' => 0
                        ],
                        'child' => [
                            'type' => 'column',
                            'crossAxisAlignment' => 'start',
                            'children' => [
                                [
                                    'type' => 'text',
                                    'data' => 'Hi, Welcome,',
                                    'style' => [
                                        'fontSize' => 24,
                                        'fontWeight' => 'w700',
                                        'color' => '#1A1A1A',
                                        'height' => 1.2
                                    ]
                                ],
                                [
                                    'type' => 'text',
                                    'data' => $config['title'],
                                    'style' => [
                                        'fontSize' => 24,
                                        'fontWeight' => 'w700',
                                        'color' => $config['color'],
                                        'height' => 1.2
                                    ]
                                ],
                                [
                                    'type' => 'sizedBox',
                                    'height' => 8
                                ],
                                [
                                    'type' => 'text',
                                    'data' => 'Please fill in your details to create your account',
                                    'style' => [
                                        'fontSize' => 16,
                                        'color' => '#666666',
                                        'fontWeight' => 'w400'
                                    ]
                                ]
                            ]
                        ]
                    ],
                    // Form section
                    [
                        'type' => 'expanded',
                        'child' => [
                            'type' => 'sdui_form',
                            'formId' => "{$role}_signup",
                            'padding' => [
                                'left' => 24,
                                'right' => 24,
                                'top' => 32,
                                'bottom' => 24
                            ],
                            'fields' => $config['fields'],
                            'submitButton' => $this->generateSubmitButton($role)
                        ]
                    ]
                ]
            ]
        ];

        return $baseSchema;
    }

    /**
     * Get Field Executive specific fields
     */
    private function getFieldExecutiveFields(): array
    {
        return [
            // Service Type Dropdown
            [
                'type' => 'sdui_dropdown',
                'name' => 'service_type',
                'label' => 'Service Type',
                'hintText' => 'Select your service type',
                'required' => true,
                'options' => [
                    ['value' => 'CCTV Service', 'label' => 'CCTV Service', 'icon' => 'security'],
                    ['value' => 'Laptop Expert', 'label' => 'Laptop Expert', 'icon' => 'laptop'],
                    ['value' => 'PC Expert', 'label' => 'PC Expert', 'icon' => 'computer']
                ],
                'validation' => [
                    'required' => true,
                    'requiredMessage' => 'Please select a service type'
                ],
                'style' => $this->getFieldStyle()
            ],
            ['type' => 'sizedBox', 'height' => 20],
            
            // Additional Skills
            [
                'type' => 'sdui_form_field',
                'fieldType' => 'multiline',
                'name' => 'additional_skills',
                'label' => 'Additional Skills',
                'hintText' => 'Describe any additional skills or expertise',
                'required' => false,
                'maxLines' => 3,
                'maxLength' => 500,
                'validation' => [
                    'maxLength' => 500,
                    'maxLengthMessage' => 'Maximum 500 characters allowed'
                ],
                'style' => $this->getFieldStyle()
            ],
            ['type' => 'sizedBox', 'height' => 20],
            
            // Common fields
            ...$this->getCommonFields(),
            
            // Document uploads
            ['type' => 'sizedBox', 'height' => 32],
            [
                'type' => 'text',
                'data' => 'Document Upload',
                'style' => [
                    'fontSize' => 18,
                    'fontWeight' => 'w600',
                    'color' => '#1A1A1A'
                ]
            ],
            ['type' => 'sizedBox', 'height' => 16],
            ...$this->getDocumentFields(['aadhaar_front', 'pan_card'])
        ];
    }

    /**
     * Get Delivery Man specific fields
     */
    private function getDeliveryManFields(): array
    {
        return [
            // Common fields first
            ...$this->getCommonFields(),
            
            // License Number
            ['type' => 'sizedBox', 'height' => 20],
            [
                'type' => 'sdui_form_field',
                'fieldType' => 'text',
                'name' => 'license_number',
                'label' => 'Driving License Number',
                'hintText' => 'Enter your driving license number',
                'required' => true,
                'validation' => [
                    'required' => true,
                    'requiredMessage' => 'Please enter your driving license number',
                    'minLength' => 8,
                    'minLengthMessage' => 'License number must be at least 8 characters'
                ],
                'style' => $this->getFieldStyle()
            ],
            
            // Document uploads
            ['type' => 'sizedBox', 'height' => 32],
            [
                'type' => 'text',
                'data' => 'Document Upload',
                'style' => [
                    'fontSize' => 18,
                    'fontWeight' => 'w600',
                    'color' => '#1A1A1A'
                ]
            ],
            ['type' => 'sizedBox', 'height' => 16],
            ...$this->getDocumentFields(['aadhaar_front', 'pan_card', 'license_front', 'license_back'])
        ];
    }

    /**
     * Get Sales Person specific fields
     */
    private function getSalesPersonFields(): array
    {
        return [
            // Common fields only
            ...$this->getCommonFields(),
            
            // Document uploads
            ['type' => 'sizedBox', 'height' => 32],
            [
                'type' => 'text',
                'data' => 'Document Upload',
                'style' => [
                    'fontSize' => 18,
                    'fontWeight' => 'w600',
                    'color' => '#1A1A1A'
                ]
            ],
            ['type' => 'sizedBox', 'height' => 16],
            ...$this->getDocumentFields(['aadhaar_front', 'pan_card'])
        ];
    }

    /**
     * Get common form fields used by all roles
     */
    private function getCommonFields(): array
    {
        return [
            // Name
            [
                'type' => 'sdui_form_field',
                'fieldType' => 'text',
                'name' => 'name',
                'label' => 'Name',
                'hintText' => 'Enter your full name',
                'required' => true,
                'validation' => [
                    'required' => true,
                    'requiredMessage' => 'Please enter your full name',
                    'minLength' => 2,
                    'minLengthMessage' => 'Name must be at least 2 characters'
                ],
                'style' => $this->getFieldStyle()
            ],
            ['type' => 'sizedBox', 'height' => 20],
            
            // Phone
            [
                'type' => 'sdui_form_field',
                'fieldType' => 'phone',
                'name' => 'phone',
                'label' => 'Phone Number',
                'hintText' => 'Enter your phone number',
                'required' => true,
                'validation' => [
                    'required' => true,
                    'requiredMessage' => 'Please enter your phone number',
                    'phone' => true,
                    'phoneMessage' => 'Please enter a valid phone number'
                ],
                'style' => $this->getFieldStyle()
            ],
            ['type' => 'sizedBox', 'height' => 20],
            
            // Email
            [
                'type' => 'sdui_form_field',
                'fieldType' => 'email',
                'name' => 'email',
                'label' => 'Email',
                'hintText' => 'Enter your email address',
                'required' => true,
                'validation' => [
                    'required' => true,
                    'requiredMessage' => 'Please enter your email address',
                    'email' => true,
                    'emailMessage' => 'Please enter a valid email address'
                ],
                'style' => $this->getFieldStyle()
            ],
            ['type' => 'sizedBox', 'height' => 20],
            
            // Address
            [
                'type' => 'sdui_form_field',
                'fieldType' => 'multiline',
                'name' => 'address',
                'label' => 'Address',
                'hintText' => 'Enter your complete address',
                'required' => true,
                'maxLines' => 3,
                'maxLength' => 200,
                'validation' => [
                    'required' => true,
                    'requiredMessage' => 'Please enter your address',
                    'minLength' => 10,
                    'minLengthMessage' => 'Please enter a complete address',
                    'maxLength' => 200,
                    'maxLengthMessage' => 'Maximum 200 characters allowed'
                ],
                'style' => $this->getFieldStyle()
            ],
            ['type' => 'sizedBox', 'height' => 20],
            
            // Aadhaar
            [
                'type' => 'sdui_form_field',
                'fieldType' => 'aadhaar',
                'name' => 'aadhaar_number',
                'label' => 'Aadhaar Number',
                'hintText' => 'XXXX XXXX XXXX',
                'required' => true,
                'validation' => [
                    'required' => true,
                    'requiredMessage' => 'Please enter your Aadhaar number',
                    'pattern' => '^[0-9]{4}\\s[0-9]{4}\\s[0-9]{4}$',
                    'patternMessage' => 'Please enter a valid 12-digit Aadhaar number'
                ],
                'style' => $this->getFieldStyle()
            ],
            ['type' => 'sizedBox', 'height' => 20],
            
            // PAN
            [
                'type' => 'sdui_form_field',
                'fieldType' => 'pan',
                'name' => 'pan_number',
                'label' => 'PAN Number',
                'hintText' => 'ABCDE1234F',
                'required' => true,
                'validation' => [
                    'required' => true,
                    'requiredMessage' => 'Please enter your PAN number',
                    'pattern' => '^[A-Z]{5}[0-9]{4}[A-Z]{1}$',
                    'patternMessage' => 'Please enter a valid PAN number (e.g., ABCDE1234F)'
                ],
                'style' => $this->getFieldStyle()
            ]
        ];
    }

    /**
     * Get document upload fields
     */
    private function getDocumentFields(array $documents): array
    {
        $fields = [];
        $documentLabels = [
            'aadhaar_front' => 'Aadhaar Card (Front)',
            'pan_card' => 'PAN Card',
            'license_front' => 'Driving License (Front)',
            'license_back' => 'Driving License (Back)'
        ];

        foreach ($documents as $doc) {
            $fields[] = [
                'type' => 'sdui_file_upload',
                'fieldName' => $doc,
                'label' => $documentLabels[$doc] ?? ucfirst(str_replace('_', ' ', $doc)),
                'acceptedTypes' => ['image/*'],
                'maxSizeBytes' => 5242880, // 5MB
                'required' => true,
                'style' => [
                    'backgroundColor' => '#F8F9FA',
                    'borderColor' => '#E9ECEF',
                    'borderRadius' => 12
                ]
            ];
            
            if ($doc !== end($documents)) {
                $fields[] = ['type' => 'sizedBox', 'height' => 16];
            }
        }

        return $fields;
    }

    /**
     * Get standard field styling
     */
    private function getFieldStyle(): array
    {
        return [
            'backgroundColor' => '#F8F9FA',
            'borderColor' => '#E9ECEF',
            'borderRadius' => 12,
            'labelColor' => '#1A1A1A'
        ];
    }

    /**
     * Generate submit button configuration
     */
    private function generateSubmitButton(string $role): array
    {
        return [
            'type' => 'container',
            'margin' => [
                'top' => 32,
                'bottom' => 24
            ],
            'child' => [
                'type' => 'elevatedButton',
                'child' => [
                    'type' => 'text',
                    'data' => 'Create Account',
                    'style' => [
                        'fontSize' => 16,
                        'fontWeight' => 'w600',
                        'color' => '#FFFFFF'
                    ]
                ],
                'style' => [
                    'backgroundColor' => '#4CAF50',
                    'minimumSize' => [
                        'width' => 9999,
                        'height' => 56
                    ],
                    'shape' => [
                        'type' => 'roundedRectangleBorder',
                        'borderRadius' => [
                            'topLeft' => 12,
                            'topRight' => 12,
                            'bottomLeft' => 12,
                            'bottomRight' => 12
                        ]
                    ],
                    'elevation' => 2
                ],
                'onPressed' => [
                    'type' => 'form_submit',
                    'formId' => "{$role}_signup",
                    'endpoint' => '/signup',
                    'method' => 'POST',
                    'validateBeforeSubmit' => true,
                    'showLoadingIndicator' => true,
                    'successMessage' => 'Account created successfully! Please check your email for verification.',
                    'successRoute' => "/{$role}_login"
                ]
            ]
        ];
    }

    /**
     * Generate authentication schema
     */
    private function generateAuthSchema(string $version): array
    {
        // This would contain the phone login schema
        return [
            'type' => 'scaffold',
            'backgroundColor' => '#FFFFFF',
            // ... auth schema structure
        ];
    }

    /**
     * Clear schema cache
     */
    public function clearCache(Request $request): JsonResponse
    {
        try {
            $pattern = $request->query('pattern', 'sdui_schema_*');
            
            // Clear cache based on pattern
            if ($pattern === 'all') {
                Cache::flush();
                $message = 'All cache cleared';
            } else {
                // Clear specific pattern (simplified implementation)
                Cache::forget('sdui_schema_signup_field_executive_v1.0');
                Cache::forget('sdui_schema_signup_delivery_man_v1.0');
                Cache::forget('sdui_schema_signup_sales_person_v1.0');
                Cache::forget('sdui_schema_auth_v1.0');
                $message = 'SDUI schema cache cleared';
            }

            Log::info("Cache cleared: {$message}");

            return response()->json([
                'success' => true,
                'message' => $message
            ]);

        } catch (\Exception $e) {
            Log::error("Error clearing cache: " . $e->getMessage());
            
            return response()->json([
                'error' => 'Failed to clear cache',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get UI schema for a specific screen (Hybrid SDUI)
     */
    public function getUISchema(Request $request, string $screenName): JsonResponse
    {
        try {
            Log::info("HYBRID_UI: Requesting schema for screen '{$screenName}'");

            // Try to get from cache first
            $cacheKey = "ui_schema_{$screenName}";
            $schema = Cache::get($cacheKey);

            if (!$schema) {
                // Get from database
                $uiScreen = UIScreen::active()->byName($screenName)->first();

                if (!$uiScreen) {
                    Log::warning("HYBRID_UI: Schema not found for screen '{$screenName}'");
                    return response()->json([
                        'error' => 'Schema not found',
                        'message' => "UI schema for screen '{$screenName}' not found"
                    ], 404);
                }

                $schema = $uiScreen->schema;

                // Inject dynamic data if needed
                $schema = $this->injectDynamicData($schema, $screenName);

                // Cache the schema
                Cache::put($cacheKey, $schema, $uiScreen->getCacheDuration());

                Log::info("HYBRID_UI: Schema loaded from database and cached for screen '{$screenName}'");
            } else {
                Log::info("HYBRID_UI: Schema loaded from cache for screen '{$screenName}'");
            }

            return response()->json([
                'screen' => $screenName,
                'schema' => $schema,
                'timestamp' => now()->toISOString(),
                'cached' => Cache::has($cacheKey)
            ]);

        } catch (\Exception $e) {
            Log::error("HYBRID_UI: Error loading schema for screen '{$screenName}': " . $e->getMessage());

            return response()->json([
                'error' => 'Schema load failed',
                'message' => 'Failed to load UI schema',
                'debug' => config('app.debug') ? $e->getMessage() : null
            ], 500);
        }
    }

    /**
     * Inject dynamic data into schema
     */
    private function injectDynamicData(array $schema, string $screenName): array
    {
        if ($screenName === 'role_selection') {
            // Inject roles data
            $roles = Role::active()->ordered()->get();
            $schema = $this->injectRolesData($schema, $roles);
        }

        return $schema;
    }

    /**
     * Inject roles data into role selection schema
     */
    private function injectRolesData(array $schema, $roles): array
    {
        // Find the hybrid_role_list component and inject roles data
        return $this->recursivelyInjectRoles($schema, $roles);
    }

    /**
     * Recursively find and inject roles data
     */
    private function recursivelyInjectRoles(array $data, $roles): array
    {
        foreach ($data as $key => $value) {
            if (is_array($value)) {
                if (isset($value['type']) && $value['type'] === 'hybrid_role_list') {
                    // Inject roles data
                    $data[$key]['roles'] = $roles->map(function ($role) {
                        return [
                            'id' => $role->id,
                            'name' => $role->name,
                            'display_name' => $role->display_name,
                            'description' => $role->description,
                            'icon' => $role->icon,
                            'color' => $role->getColor(),
                            'route' => $role->getRoute(),
                            'action' => 'onRoleSelected'
                        ];
                    })->toArray();
                } else {
                    $data[$key] = $this->recursivelyInjectRoles($value, $roles);
                }
            }
        }

        return $data;
    }
}
