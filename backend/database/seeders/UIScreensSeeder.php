<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class UIScreensSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $screens = [
            [
                'screen_name' => 'role_selection',
                'title' => 'Select your service role',
                'description' => 'Choose the role that best describes your service',
                'schema' => json_encode([
                    'type' => 'scaffold',
                    'backgroundColor' => '#FFFFFF',
                    'body' => [
                        'type' => 'safeArea',
                        'child' => [
                            'type' => 'padding',
                            'padding' => [
                                'horizontal' => 24.0
                            ],
                            'child' => [
                                'type' => 'column',
                                'children' => [
                                    [
                                        'type' => 'sizedBox',
                                        'height' => 100.0
                                    ],
                                    [
                                        'type' => 'text',
                                        'data' => 'Select your\nservice role',
                                        'style' => [
                                            'fontSize' => 28.0,
                                            'fontWeight' => 'w700',
                                            'color' => '#1A1A1A',
                                            'height' => 1.2
                                        ],
                                        'textAlign' => 'center'
                                    ],
                                    [
                                        'type' => 'sizedBox',
                                        'height' => 12.0
                                    ],
                                    [
                                        'type' => 'text',
                                        'data' => 'Choose the role that best describes your service',
                                        'style' => [
                                            'fontSize' => 16.0,
                                            'color' => '#666666',
                                            'fontWeight' => 'w400'
                                        ],
                                        'textAlign' => 'center'
                                    ],
                                    [
                                        'type' => 'sizedBox',
                                        'height' => 100.0
                                    ],
                                    [
                                        'type' => 'hybrid_role_list',
                                        'action' => 'onRoleSelected'
                                    ]
                                ]
                            ]
                        ]
                    ]
                ]),
                'version' => '1.0.0',
                'is_active' => true,
                'metadata' => json_encode([
                    'cache_duration' => 3600,
                    'requires_auth' => false
                ]),
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'screen_name' => 'location',
                'title' => 'Location Permission',
                'description' => 'Allow location access for better service delivery',
                'schema' => json_encode([
                    'type' => 'scaffold',
                    'backgroundColor' => '#FFFFFF',
                    'appBar' => [
                        'type' => 'appBar',
                        'title' => 'Location Access',
                        'backgroundColor' => '#218221',
                        'foregroundColor' => '#FFFFFF',
                        'elevation' => 0
                    ],
                    'body' => [
                        'type' => 'safeArea',
                        'child' => [
                            'type' => 'padding',
                            'padding' => [
                                'all' => 24.0
                            ],
                            'child' => [
                                'type' => 'column',
                                'mainAxisAlignment' => 'spaceBetween',
                                'children' => [
                                    [
                                        'type' => 'column',
                                        'children' => [
                                            [
                                                'type' => 'text',
                                                'data' => 'Hello, nice to\nmeet you!',
                                                'style' => [
                                                    'fontSize' => 28.0,
                                                    'fontWeight' => 'w700',
                                                    'color' => '#1A1A1A',
                                                    'height' => 1.2
                                                ],
                                                'textAlign' => 'left'
                                            ],
                                            [
                                                'type' => 'sizedBox',
                                                'height' => 16.0
                                            ],
                                            [
                                                'type' => 'text',
                                                'data' => 'We need your location to provide better service and connect you with nearby opportunities.',
                                                'style' => [
                                                    'fontSize' => 16.0,
                                                    'color' => '#666666',
                                                    'fontWeight' => 'w400',
                                                    'height' => 1.4
                                                ],
                                                'textAlign' => 'left'
                                            ],
                                            [
                                                'type' => 'sizedBox',
                                                'height' => 32.0
                                            ],
                                            [
                                                'type' => 'hybrid_location_map',
                                                'height' => 300.0,
                                                'action' => 'onLocationSelected'
                                            ],
                                            [
                                                'type' => 'sizedBox',
                                                'height' => 24.0
                                            ],
                                            [
                                                'type' => 'hybrid_location_info',
                                                'action' => 'onLocationInfoUpdate'
                                            ]
                                        ]
                                    ],
                                    [
                                        'type' => 'column',
                                        'children' => [
                                            [
                                                'type' => 'hybrid_location_consent',
                                                'action' => 'onConsentChanged'
                                            ],
                                            [
                                                'type' => 'sizedBox',
                                                'height' => 16.0
                                            ],
                                            [
                                                'type' => 'hybrid_location_button',
                                                'action' => 'onUseCurrentLocation'
                                            ]
                                        ]
                                    ]
                                ]
                            ]
                        ]
                    ]
                ]),
                'version' => '1.0.0',
                'is_active' => true,
                'metadata' => json_encode([
                    'cache_duration' => 1800, // 30 minutes
                    'requires_auth' => true
                ]),
                'created_at' => now(),
                'updated_at' => now(),
            ]
        ];

        DB::table('ui_screens')->insert($screens);
    }
}
