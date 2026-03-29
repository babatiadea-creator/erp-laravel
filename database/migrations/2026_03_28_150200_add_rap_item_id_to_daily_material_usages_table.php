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
        Schema::table('daily_material_usages', function (Blueprint $table) {
            $table->foreignId('rap_item_id')
                ->nullable()
                ->after('material_id')
                ->constrained('rap_items')
                ->nullOnDelete();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('daily_material_usages', function (Blueprint $table) {
            $table->dropForeign(['rap_item_id']);
            $table->dropColumn('rap_item_id');
        });
    }
};
