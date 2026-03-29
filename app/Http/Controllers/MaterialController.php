<?php

namespace App\Http\Controllers;

use App\Models\Material;
use App\Models\MaterialStock;
use Illuminate\Http\JsonResponse;

class MaterialController extends Controller
{
    /**
     * Get all materials
     */
    public function index(): JsonResponse
    {
        $materials = Material::all();

        return response()->json([
            'success' => true,
            'data' => $materials,
        ]);
    }

    /**
     * Get stock for a specific material
     */
    public function getStock(int $materialId): JsonResponse
    {
        $material = Material::findOrFail($materialId);
        $stock = MaterialStock::where('material_id', $materialId)->first();

        return response()->json([
            'success' => true,
            'data' => [
                'material_id' => $material->id,
                'material_name' => $material->name,
                'unit' => $material->unit,
                'price' => $material->price,
                'qty' => $stock ? $stock->qty : 0,
            ],
        ]);
    }
}
