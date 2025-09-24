<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Role;

class RoleSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $roles = [
            [
                'id' => 1,
                'name' => 'field_executive',
                'display_name' => 'Field Executive',
                'description' => 'Manage field operations and customer visits (Backend)',
                'icon' => 'work',
                'metadata' => [
                    'color' => '#4CAF50',
                    'permissions' => [
                        'view_own_tasks',
                        'update_task_status',
                        'upload_reports',
                        'view_customer_details'
                    ]
                ],
                'is_active' => true,
                'sort_order' => 1,
            ],
            [
                'id' => 2,
                'name' => 'delivery_person',
                'display_name' => 'Delivery Person',
                'description' => 'Handle product deliveries and logistics (Backend)',
                'icon' => 'local_shipping',
                'metadata' => [
                    'color' => '#4CAF50',
                    'permissions' => [
                        'view_assigned_orders',
                        'update_delivery_status',
                        'access_navigation',
                        'contact_customers'
                    ]
                ],
                'is_active' => true,
                'sort_order' => 2,
            ],
            [
                'id' => 3,
                'name' => 'sales_person',
                'display_name' => 'Sales Person',
                'description' => 'Drive sales and customer relationships (Backend)',
                'icon' => 'trending_up',
                'metadata' => [
                    'color' => '#4CAF50',
                    'permissions' => [
                        'view_leads',
                        'create_leads',
                        'update_lead_status',
                        'view_sales_analytics'
                    ]
                ],
                'is_active' => true,
                'sort_order' => 3,
            ],
        ];

        foreach ($roles as $role) {
            Role::updateOrCreate(
                ['id' => $role['id']],
                $role
            );
        }
    }
}
