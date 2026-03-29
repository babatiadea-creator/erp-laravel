<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\DashboardService;
use Illuminate\Http\JsonResponse;
use Exception;

class DashboardController extends Controller
{
    protected DashboardService $dashboardService;

    /**
     * Constructor with dependency injection
     *
     * @param DashboardService $dashboardService
     */
    public function __construct(DashboardService $dashboardService)
    {
        $this->dashboardService = $dashboardService;
    }

    /**
     * Get project summary with cost analysis
     *
     * @param int $projectId
     * @return JsonResponse
     */
    public function getProjectSummary(int $projectId): JsonResponse
    {
        try {
            $summary = $this->dashboardService->getProjectSummary($projectId);

            return response()->json([
                'success' => true,
                'data' => $summary,
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 404);
        }
    }

    /**
     * Get dashboard data with daily costs, top materials, and costs per project
     *
     * @param int|null $projectId Optional project filter
     * @return JsonResponse
     */
    public function getDashboard(?int $projectId = null): JsonResponse
    {
        try {
            $dashboard = $this->dashboardService->getDashboard($projectId);

            return response()->json([
                'success' => true,
                'data' => $dashboard,
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Get daily cost graph data
     *
     * @param int|null $projectId Optional project filter
     * @return JsonResponse
     */
    public function getDailyCosts(?int $projectId = null): JsonResponse
    {
        try {
            $dailyCosts = $this->dashboardService->getDailyCosts($projectId);

            return response()->json([
                'success' => true,
                'data' => $dailyCosts,
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Get top 5 most used materials
     *
     * @param int|null $projectId Optional project filter
     * @return JsonResponse
     */
    public function getTopMaterials(?int $projectId = null): JsonResponse
    {
        try {
            $topMaterials = $this->dashboardService->getTopMaterials($projectId);

            return response()->json([
                'success' => true,
                'data' => $topMaterials,
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Get total cost per project
     *
     * @return JsonResponse
     */
    public function getCostsPerProject(): JsonResponse
    {
        try {
            $costsPerProject = $this->dashboardService->getCostsPerProject();

            return response()->json([
                'success' => true,
                'data' => $costsPerProject,
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Get advanced dashboard data with daily costs from RAP, top materials, and total cost
     *
     * @param int $projectId
     * @return JsonResponse
     */
    public function getAdvancedDashboard(int $projectId): JsonResponse
    {
        try {
            $dashboard = $this->dashboardService->getAdvancedDashboard($projectId);

            return response()->json([
                'success' => true,
                'data' => $dashboard,
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 404);
        }
    }
}
