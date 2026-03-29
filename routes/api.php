<?php

use App\Http\Controllers\DailyReportController;
use App\Http\Controllers\DailyReportExportController;
use App\Http\Controllers\DailyReportPhotoController;
use App\Http\Controllers\EquipmentUsageController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\MaterialController;
use App\Http\Controllers\MaterialMutationController;
use App\Http\Controllers\MaterialUsageExportController;
use App\Http\Controllers\ProjectController;
use App\Http\Controllers\RAPItemController;
use App\Http\Controllers\SeedController;
use Illuminate\Support\Facades\Route;

Route::get('/daily-reports', [DailyReportController::class, 'index']);
Route::post('/daily-reports', [DailyReportController::class, 'store']);
Route::get('/daily-reports/{id}', [DailyReportController::class, 'show']);
Route::post('/daily-reports/{id}/submit', [DailyReportController::class, 'submit']);
Route::post('/daily-reports/{id}/approve', [DailyReportController::class, 'approve']);
Route::post('/daily-reports/{id}/reject', [DailyReportController::class, 'reject']);
Route::post('/daily-reports/{id}/photos', [DailyReportPhotoController::class, 'store']);
Route::post('/seed/material-stocks', [SeedController::class, 'seedMaterialStocks']);
Route::get('/projects', [ProjectController::class, 'index']);
Route::get('/materials', [MaterialController::class, 'index']);
Route::get('/materials/export-excel', [MaterialUsageExportController::class, 'exportExcel']);
Route::get('/materials/{materialId}/stock', [MaterialController::class, 'getStock']);
Route::get('/rap-items', [RAPItemController::class, 'index']);
// Dashboard Routes
Route::get('/dashboard', [DashboardController::class, 'getDashboard']);
Route::get('/dashboard/project/{projectId}', [DashboardController::class, 'getDashboard']);
Route::get('/dashboard/project/{project_id}/summary', [DashboardController::class, 'getProjectSummary']);
Route::get('/dashboard/daily-costs', [DashboardController::class, 'getDailyCosts']);
Route::get('/dashboard/daily-costs/project/{projectId}', [DashboardController::class, 'getDailyCosts']);
Route::get('/dashboard/top-materials', [DashboardController::class, 'getTopMaterials']);
Route::get('/dashboard/top-materials/project/{projectId}', [DashboardController::class, 'getTopMaterials']);
Route::get('/dashboard/costs-per-project', [DashboardController::class, 'getCostsPerProject']);
Route::get('/dashboard/advanced/{project_id}', [DashboardController::class, 'getAdvancedDashboard']);

// Equipment Usage Routes
Route::post('/daily-reports/{dailyReportId}/equipment', [EquipmentUsageController::class, 'store']);
Route::get('/daily-reports/{dailyReportId}/equipment', [EquipmentUsageController::class, 'getByDailyReport']);
Route::get('/equipment/{id}', [EquipmentUsageController::class, 'show']);
Route::delete('/equipment/{id}', [EquipmentUsageController::class, 'destroy']);

// Material Mutation Routes
Route::post('/material-mutations', [MaterialMutationController::class, 'store']);
Route::get('/material-mutations', [MaterialMutationController::class, 'index']);
Route::get('/material-mutations/{id}', [MaterialMutationController::class, 'show']);
Route::get('/materials/{materialId}/mutations', [MaterialMutationController::class, 'getByMaterial']);

// Export Routes
Route::get('/daily-reports/{id}/export/pdf', [DailyReportExportController::class, 'exportPdf']);
Route::get('/daily-reports/{id}/preview/pdf', [DailyReportExportController::class, 'previewPdf']);
Route::get('/material-usages/export/excel', [MaterialUsageExportController::class, 'exportExcel']);
Route::get('/daily-reports/{dailyReportId}/material-usages/export/excel', [MaterialUsageExportController::class, 'exportByDailyReport']);
