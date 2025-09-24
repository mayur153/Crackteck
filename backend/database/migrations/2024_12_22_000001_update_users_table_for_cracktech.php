<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            // Add phone number fields
            $table->string('country_code', 5)->default('+91')->after('email');
            $table->string('phone', 15)->unique()->after('country_code');
            $table->timestamp('phone_verified_at')->nullable()->after('email_verified_at');
            
            // Add role relationship
            $table->foreignId('role_id')->constrained('roles')->after('phone_verified_at');
            
            // Make email nullable since we're using phone as primary identifier
            $table->string('email')->nullable()->change();
            
            // Make password nullable since we're using OTP authentication
            $table->string('password')->nullable()->change();
            
            // Add indexes for performance
            $table->index(['phone', 'country_code']);
            $table->index(['role_id', 'phone_verified_at']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropForeign(['role_id']);
            $table->dropIndex(['phone', 'country_code']);
            $table->dropIndex(['role_id', 'phone_verified_at']);
            $table->dropColumn([
                'country_code',
                'phone',
                'phone_verified_at',
                'role_id'
            ]);
            
            // Restore original constraints
            $table->string('email')->nullable(false)->change();
            $table->string('password')->nullable(false)->change();
        });
    }
};
