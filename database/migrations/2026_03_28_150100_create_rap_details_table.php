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
        Schema::create('rap_details', function (Blueprint $table) {
            $table->id();
            $table->foreignId('rap_item_id')->constrained('rap_items')->onDelete('cascade');
            $table->enum('type', ['material', 'tenaga_kerja', 'alat']);
            $table->foreignId('material_id')->nullable()->constrained('materials')->onDelete('set null');
            $table->decimal('planned_qty', 12, 2)->default(0);
            $table->decimal('planned_cost', 15, 2)->default(0);
            $table->decimal('actual_qty', 12, 2)->default(0);
            $table->decimal('actual_cost', 15, 2)->default(0);
            $table->timestamps();

            // Index untuk performa query
            $table->index(['rap_item_id', 'type']);
            $table->index('material_id');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('rap_details');
    }
};
