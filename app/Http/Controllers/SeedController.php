<?php

namespace App\Http\Controllers;

use App\Models\MaterialStock;
use Illuminate\Http\JsonResponse;

class SeedController extends Controller
{
    /**
     * Seed material stocks
     */
    public function seedMaterialStocks(): JsonResponse
    {
        $stocks = [
            ['material_id' => 1, 'qty' => 100],
            ['material_id' => 2, 'qty' => 50],
        ];

        $results = [];
        foreach ($stocks as $stock) {
            $result = MaterialStock::updateOrCreate(
                ['material_id' => $stock['material_id']],
                ['qty' => $stock['qty']]
            );
            $results[] = $result;
        }

        return response()->json([
            'message' => 'Material stocks seeded successfully',
            'data' => $results,
        ]);
    }
}
