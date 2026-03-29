<?php

namespace App\Http\Controllers;

use App\Models\RAPItem;
use Illuminate\Http\JsonResponse;

class RAPItemController extends Controller
{
    /**
     * Get all RAP items
     */
    public function index(): JsonResponse
    {
        $rapItems = RAPItem::all();

        return response()->json([
            'success' => true,
            'data' => $rapItems,
        ]);
    }
}
