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
        // Field Executive Profiles
        Schema::create('field_executive_profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->onDelete('cascade');
            $table->string('expertise')->nullable();
            $table->text('additional_expertise')->nullable();
            $table->string('aadhaar', 20)->nullable();
            $table->string('pan', 15)->nullable();
            $table->text('address')->nullable();
            $table->json('certifications')->nullable();
            $table->boolean('is_available')->default(true);
            $table->timestamps();
            
            $table->unique('user_id');
            $table->index(['expertise', 'is_available']);
        });

        // Delivery Person Profiles
        Schema::create('delivery_person_profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->onDelete('cascade');
            $table->string('license_number')->nullable();
            $table->string('aadhaar', 20)->nullable();
            $table->string('pan', 15)->nullable();
            $table->text('address')->nullable();
            $table->json('vehicle_details')->nullable();
            $table->boolean('is_available')->default(true);
            $table->decimal('rating', 3, 2)->default(0.00);
            $table->timestamps();
            
            $table->unique('user_id');
            $table->unique('license_number');
            $table->index(['is_available', 'rating']);
        });

        // Sales Person Profiles
        Schema::create('sales_person_profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->onDelete('cascade');
            $table->string('aadhaar', 20)->nullable();
            $table->string('pan', 15)->nullable();
            $table->text('address')->nullable();
            $table->string('territory_id')->nullable();
            $table->decimal('sales_target', 12, 2)->default(0.00);
            $table->decimal('achieved_sales', 12, 2)->default(0.00);
            $table->boolean('is_active')->default(true);
            $table->timestamps();
            
            $table->unique('user_id');
            $table->index(['territory_id', 'is_active']);
            $table->index(['sales_target', 'achieved_sales']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('sales_person_profiles');
        Schema::dropIfExists('delivery_person_profiles');
        Schema::dropIfExists('field_executive_profiles');
    }
};
