<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\User;
use App\Models\FieldExecutiveProfile;
use App\Models\DeliveryPersonProfile;
use App\Models\SalesPersonProfile;

class UserSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Field Executive Users
        $fieldExecutive1 = User::updateOrCreate(
            ['phone' => '9876543210'],
            [
                'name' => 'John Doe',
                'email' => 'john@example.com',
                'country_code' => '+91',
                'phone' => '9876543210',
                'role_id' => 1,
                'phone_verified_at' => now(),
                'email_verified_at' => now(),
            ]
        );

        FieldExecutiveProfile::updateOrCreate(
            ['user_id' => $fieldExecutive1->id],
            [
                'expertise' => 'CCTV Expert',
                'additional_expertise' => 'Network Security',
                'aadhaar' => '1234 5678 9012',
                'pan' => 'ABCDE1234F',
                'address' => '123 Tech Street, Bangalore, Karnataka 560001',
                'certifications' => ['CCTV Installation', 'Network Security'],
                'is_available' => true,
            ]
        );

        $fieldExecutive2 = User::updateOrCreate(
            ['phone' => '9876543211'],
            [
                'name' => 'Jane Smith',
                'email' => 'jane@example.com',
                'country_code' => '+91',
                'phone' => '9876543211',
                'role_id' => 1,
                'phone_verified_at' => now(),
                'email_verified_at' => now(),
            ]
        );

        FieldExecutiveProfile::updateOrCreate(
            ['user_id' => $fieldExecutive2->id],
            [
                'expertise' => 'Network Security',
                'additional_expertise' => 'IoT Systems',
                'aadhaar' => '2345 6789 0123',
                'pan' => 'BCDEF2345G',
                'address' => '456 Security Lane, Mumbai, Maharashtra 400001',
                'certifications' => ['Network Security', 'IoT Installation'],
                'is_available' => true,
            ]
        );

        // Delivery Person Users
        $deliveryPerson1 = User::updateOrCreate(
            ['phone' => '9876543220'],
            [
                'name' => 'Mike Wilson',
                'email' => 'mike@example.com',
                'country_code' => '+91',
                'phone' => '9876543220',
                'role_id' => 2,
                'phone_verified_at' => now(),
                'email_verified_at' => now(),
            ]
        );

        DeliveryPersonProfile::updateOrCreate(
            ['user_id' => $deliveryPerson1->id],
            [
                'license_number' => 'DL123456789',
                'aadhaar' => '3456 7890 1234',
                'pan' => 'CDEFG3456H',
                'address' => '789 Delivery Road, Delhi, Delhi 110001',
                'vehicle_details' => [
                    'type' => 'Motorcycle',
                    'model' => 'Honda Activa',
                    'number' => 'DL01AB1234',
                    'year' => '2022'
                ],
                'is_available' => true,
                'rating' => 4.5,
            ]
        );

        $deliveryPerson2 = User::updateOrCreate(
            ['phone' => '9876543221'],
            [
                'name' => 'Sarah Johnson',
                'email' => 'sarah@example.com',
                'country_code' => '+91',
                'phone' => '9876543221',
                'role_id' => 2,
                'phone_verified_at' => now(),
                'email_verified_at' => now(),
            ]
        );

        DeliveryPersonProfile::updateOrCreate(
            ['user_id' => $deliveryPerson2->id],
            [
                'license_number' => 'DL987654321',
                'aadhaar' => '4567 8901 2345',
                'pan' => 'DEFGH4567I',
                'address' => '321 Transport Street, Chennai, Tamil Nadu 600001',
                'vehicle_details' => [
                    'type' => 'Scooter',
                    'model' => 'TVS Jupiter',
                    'number' => 'TN01CD5678',
                    'year' => '2023'
                ],
                'is_available' => true,
                'rating' => 4.8,
            ]
        );

        // Sales Person Users
        $salesPerson1 = User::updateOrCreate(
            ['phone' => '9876543230'],
            [
                'name' => 'David Brown',
                'email' => 'david@example.com',
                'country_code' => '+91',
                'phone' => '9876543230',
                'role_id' => 3,
                'phone_verified_at' => now(),
                'email_verified_at' => now(),
            ]
        );

        SalesPersonProfile::updateOrCreate(
            ['user_id' => $salesPerson1->id],
            [
                'aadhaar' => '5678 9012 3456',
                'pan' => 'EFGHI5678J',
                'address' => '654 Sales Avenue, Pune, Maharashtra 411001',
                'territory_id' => 'NORTH_ZONE',
                'sales_target' => 500000.00,
                'achieved_sales' => 350000.00,
                'is_active' => true,
            ]
        );

        $salesPerson2 = User::updateOrCreate(
            ['phone' => '9876543231'],
            [
                'name' => 'Lisa Davis',
                'email' => 'lisa@example.com',
                'country_code' => '+91',
                'phone' => '9876543231',
                'role_id' => 3,
                'phone_verified_at' => now(),
                'email_verified_at' => now(),
            ]
        );

        SalesPersonProfile::updateOrCreate(
            ['user_id' => $salesPerson2->id],
            [
                'aadhaar' => '6789 0123 4567',
                'pan' => 'FGHIJ6789K',
                'address' => '987 Commerce Road, Hyderabad, Telangana 500001',
                'territory_id' => 'SOUTH_ZONE',
                'sales_target' => 600000.00,
                'achieved_sales' => 480000.00,
                'is_active' => true,
            ]
        );
    }
}
