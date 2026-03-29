<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreEquipmentUsageRequest;
use App\Services\EquipmentUsageService;
use Illuminate\Http\JsonResponse;
use Exception;

class EquipmentUsageController extends Controller
{
    public function __construct(
        private readonly EquipmentUsageService $equipmentUsageService
    ) {}

    /**
     * Store a new equipment usage for a daily report.
     *
     * @param int $dailyReportId
     * @param StoreEquipmentUsageRequest $request
     * @return JsonResponse
     */
    public function store(int $dailyReportId, StoreEquipmentUsageRequest $request): JsonResponse
    {
        try {
            $data = $request->validated();

            // Add photo to data if exists
            if ($request->hasFile('photo')) {
                $data['photo'] = $request->file('photo');
            }

            $equipmentUsage = $this->equipmentUsageService->store($dailyReportId, $data);

            return response()->json([
                'success' => true,
                'message' => 'Equipment usage berhasil ditambahkan.',
                'data' => $equipmentUsage,
            ], 201);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Get equipment usages by daily report ID.
     *
     * @param int $dailyReportId
     * @return JsonResponse
     */
    public function getByDailyReport(int $dailyReportId): JsonResponse
    {
        try {
            $equipmentUsages = $this->equipmentUsageService->getByDailyReportId($dailyReportId);

            return response()->json([
                'success' => true,
                'data' => $equipmentUsages,
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Get equipment usage by ID.
     *
     * @param int $id
     * @return JsonResponse
     */
    public function show(int $id): JsonResponse
    {
        try {
            $equipmentUsage = $this->equipmentUsageService->getById($id);

            return response()->json([
                'success' => true,
                'data' => $equipmentUsage,
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 404);
        }
    }

    /**
     * Delete equipment usage.
     *
     * @param int $id
     * @return JsonResponse
     */
    public function destroy(int $id): JsonResponse
    {
        try {
            $this->equipmentUsageService->delete($id);

            return response()->json([
                'success' => true,
                'message' => 'Equipment usage berhasil dihapus.',
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 500);
        }
    }
}
