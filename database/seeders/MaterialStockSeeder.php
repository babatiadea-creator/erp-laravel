<?php

namespace Database\Seeders;

use App\Models\MaterialStock;
use Illuminate\Database\Seeder;

class MaterialStockSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $stocks = [
            ['material_id' => 1, 'qty' => 100],
            ['material_id' => 2, 'qty' => 50],
        ];

        foreach ($stocks as $stock) {
            MaterialStock::updateOrCreate(
                ['material_id' => $stock['material_id']],
                ['qty' => $stock['qty']]
            );
        }
    }
}
