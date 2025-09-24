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
        Schema::create('ui_screens', function (Blueprint $table) {
            $table->id();
            $table->string('screen_name')->unique();
            $table->string('title');
            $table->text('description')->nullable();
            $table->json('schema'); // SDUI JSON schema
            $table->string('version')->default('1.0.0');
            $table->boolean('is_active')->default(true);
            $table->json('metadata')->nullable(); // Additional screen metadata
            $table->timestamps();
            
            // Indexes for performance
            $table->index(['screen_name', 'is_active']);
            $table->index('version');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('ui_screens');
    }
};
