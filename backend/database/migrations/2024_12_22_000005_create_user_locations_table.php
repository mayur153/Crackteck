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
        Schema::create('user_locations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->onDelete('cascade');
            $table->foreignId('role_id')->constrained('roles');
            $table->decimal('latitude', 10, 8);
            $table->decimal('longitude', 11, 8);
            $table->text('address')->nullable();
            $table->decimal('accuracy', 8, 2)->nullable(); // GPS accuracy in meters
            $table->string('location_type')->default('current'); // current, home, work, etc.
            $table->boolean('is_active')->default(true);
            $table->json('metadata')->nullable(); // Additional location data
            $table->timestamps();
            
            // Indexes for performance
            $table->index(['user_id', 'role_id']);
            $table->index(['latitude', 'longitude']);
            $table->index(['user_id', 'is_active']);
            $table->index('location_type');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('user_locations');
    }
};
