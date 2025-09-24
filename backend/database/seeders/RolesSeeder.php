<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class RolesSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $roles = [
            [
                'name' => 'field_executive',
                'display_name' => 'Field Executive',
                'description' => 'Manage field operations and client visits',
                'icon' => 'business_center',
                'metadata' => json_encode([
                    'route' => '/field_login',
                    'signup_route' => '/field_signup',
                    'color' => '#2196F3',
                    'required_documents' => ['aadhaar', 'pan'],
                    'service_types' => ['CCTV Service', 'Laptop Expert', 'PC Expert']
                ]),
                'is_active' => true,
                'sort_order' => 1,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'name' => 'delivery_man',
                'display_name' => 'Delivery Man',
                'description' => 'Handle package delivery and logistics',
                'icon' => 'local_shipping',
                'metadata' => json_encode([
                    'route' => '/delivery_login',
                    'signup_route' => '/delivery_signup',
                    'color' => '#4CAF50',
                    'required_documents' => ['aadhaar', 'pan', 'driving_license', 'vehicle_registration'],
                    'vehicle_types' => ['Bike', 'Car', 'Van', 'Truck']
                ]),
                'is_active' => true,
                'sort_order' => 2,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'name' => 'sales_person',
                'display_name' => 'Sales Person',
                'description' => 'Drive sales and customer relationships',
                'icon' => 'trending_up',
                'metadata' => json_encode([
                    'route' => '/sales_login',
                    'signup_route' => '/sales_signup',
                    'color' => '#FF9800',
                    'required_documents' => ['aadhaar', 'pan'],
                    'experience_levels' => ['Fresher', '1-3 years', '3-5 years', '5+ years']
                ]),
                'is_active' => true,
                'sort_order' => 3,
                'created_at' => now(),
                'updated_at' => now(),
            ],
        ];

        DB::table('roles')->insert($roles);
    }
}
