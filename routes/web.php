<?php

use Illuminate\Support\Facades\Route;
use App\Services\MaterialService;
use App\Http\Controllers\ExportController;

Route::get('/', function () {
    return view('dashboard');
});

Route::get('/dashboard', function () {
    return view('dashboard');
});

// Temporary route for testing addStock
Route::get('/test-add-stock/{materialId}/{qty}', function ($materialId, $qty) {
    try {
        $materialService = new MaterialService();
        $result = $materialService->addStock((int)$materialId, (float)$qty);

        return response()->json([
            'success' => true,
            'message' => 'Stok berhasil ditambahkan',
            'data' => $result
        ]);
    } catch (\Exception $e) {
        return response()->json([
            'success' => false,
            'message' => 'Gagal menambah stok: ' . $e->getMessage()
        ], 500);
    }
});

// Export Routes
Route::prefix('export')->name('export.')->group(function () {
    Route::get('/excel', [ExportController::class, 'exportExcel'])->name('excel');
    Route::get('/csv', [ExportController::class, 'exportCsv'])->name('csv');
    Route::get('/pdf', [ExportController::class, 'exportPdf'])->name('pdf');
    Route::get('/pdf/preview', [ExportController::class, 'previewPdf'])->name('pdf.preview');
});
