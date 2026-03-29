<?php

namespace App\Services;

use App\Models\Project;
use App\Models\DailyReport;
use App\Models\DailyMaterialUsage;
use App\Models\RAPDetail;
use App\Models\RAPItem;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Exception;

class DashboardService
{
    /**
     * Get project summary with cost analysis
     *
     * @param int $projectId
     * @return array
     * @throws Exception
     */
    public function getProjectSummary(int $projectId): array
    {
        try {
            // Verify project exists
            $project = Project::findOrFail($projectId);

            // Get all data in parallel with efficient queries
            $materialCost = $this->getTotalMaterialCost($projectId);
            $rapCosts = $this->getRAPCosts($projectId);
            $materialUsageCount = $this->getTotalMaterialUsageCount($projectId);
            $dailyReportCount = $this->getDailyReportCount($projectId);

            // Calculate variance
            $variance = $rapCosts['total_planned_cost'] - $rapCosts['total_actual_cost'];

            $summary = [
                'project_id' => $projectId,
                'project_name' => $project->name,
                'total_material_cost' => $materialCost,
                'total_actual_cost' => $rapCosts['total_actual_cost'],
                'total_planned_cost' => $rapCosts['total_planned_cost'],
                'selisih' => $variance,
                'total_penggunaan_material' => $materialUsageCount,
                'jumlah_daily_report' => $dailyReportCount,
            ];

            Log::info('Project summary generated', [
                'project_id' => $projectId,
                'summary' => $summary
            ]);

            return $summary;
        } catch (Exception $e) {
            Log::error('Failed to get project summary', [
                'project_id' => $projectId,
                'error' => $e->getMessage()
            ]);

            throw new Exception('Gagal mengambil ringkasan project: ' . $e->getMessage());
        }
    }

    /**
     * Get total material cost from daily material usages
     *
     * @param int $projectId
     * @return float
     */
    protected function getTotalMaterialCost(int $projectId): float
    {
        return DailyMaterialUsage::whereHas('dailyReport', function ($query) use ($projectId) {
            $query->where('project_id', $projectId);
        })->sum('total_cost');
    }

    /**
     * Get RAP costs (planned and actual) from rap_details
     *
     * @param int $projectId
     * @return array
     */
    protected function getRAPCosts(int $projectId): array
    {
        $costs = RAPDetail::whereHas('rapItem', function ($query) use ($projectId) {
            $query->where('project_id', $projectId);
        })
            ->select(
                DB::raw('COALESCE(SUM(planned_cost), 0) as total_planned_cost'),
                DB::raw('COALESCE(SUM(actual_cost), 0) as total_actual_cost')
            )
            ->first();

        return [
            'total_planned_cost' => (float) $costs->total_planned_cost,
            'total_actual_cost' => (float) $costs->total_actual_cost,
        ];
    }

    /**
     * Get total material usage count
     *
     * @param int $projectId
     * @return int
     */
    protected function getTotalMaterialUsageCount(int $projectId): int
    {
        return DailyMaterialUsage::whereHas('dailyReport', function ($query) use ($projectId) {
            $query->where('project_id', $projectId);
        })->count();
    }

    /**
     * Get daily report count for project
     *
     * @param int $projectId
     * @return int
     */
    protected function getDailyReportCount(int $projectId): int
    {
        return DailyReport::where('project_id', $projectId)->count();
    }

    /**
     * Get daily cost graph data (sum total_cost per date)
     *
     * @param int|null $projectId Optional project filter
     * @return array
     */
    public function getDailyCosts(?int $projectId = null): array
    {
        $query = DailyMaterialUsage::join('daily_reports', 'daily_material_usages.daily_report_id', '=', 'daily_reports.id')
            ->join('materials', 'daily_material_usages.material_id', '=', 'materials.id')
            ->select(
                'daily_reports.date',
                DB::raw('SUM(daily_material_usages.total_cost) as total_cost'),
                DB::raw('SUM(daily_material_usages.qty) as total_qty')
            )
            ->groupBy('daily_reports.date')
            ->orderBy('daily_reports.date');

        if ($projectId) {
            $query->where('daily_reports.project_id', $projectId);
        }

        return $query->get()->map(function ($item) {
            return [
                'date' => \Carbon\Carbon::parse($item->date)->format('Y-m-d'),
                'total_cost' => (float) $item->total_cost,
                'total_qty' => (float) $item->total_qty,
            ];
        })->toArray();
    }

    /**
     * Get top 5 most used materials
     *
     * @param int|null $projectId Optional project filter
     * @return array
     */
    public function getTopMaterials(?int $projectId = null): array
    {
        $query = DailyMaterialUsage::join('materials', 'daily_material_usages.material_id', '=', 'materials.id')
            ->join('daily_reports', 'daily_material_usages.daily_report_id', '=', 'daily_reports.id')
            ->select(
                'materials.id',
                'materials.name',
                'materials.unit',
                DB::raw('SUM(daily_material_usages.qty) as total_qty'),
                DB::raw('SUM(daily_material_usages.total_cost) as total_cost'),
                DB::raw('COUNT(daily_material_usages.id) as usage_count')
            )
            ->groupBy('materials.id', 'materials.name', 'materials.unit')
            ->orderByDesc('total_qty')
            ->limit(5);

        if ($projectId) {
            $query->where('daily_reports.project_id', $projectId);
        }

        return $query->get()->map(function ($item) {
            return [
                'material_id' => $item->id,
                'material_name' => $item->name,
                'unit' => $item->unit,
                'total_qty' => (float) $item->total_qty,
                'total_cost' => (float) $item->total_cost,
                'usage_count' => (int) $item->usage_count,
            ];
        })->toArray();
    }

    /**
     * Get total cost per project
     *
     * @return array
     */
    public function getCostsPerProject(): array
    {
        return Project::leftJoin('daily_reports', 'projects.id', '=', 'daily_reports.project_id')
            ->leftJoin('daily_material_usages', 'daily_reports.id', '=', 'daily_material_usages.daily_report_id')
            ->select(
                'projects.id as project_id',
                'projects.name as project_name',
                'projects.status as project_status',
                DB::raw('COALESCE(SUM(daily_material_usages.total_cost), 0) as total_cost'),
                DB::raw('COUNT(DISTINCT daily_reports.id) as daily_report_count')
            )
            ->groupBy('projects.id', 'projects.name', 'projects.status')
            ->orderByDesc('total_cost')
            ->get()
            ->map(function ($item) {
                return [
                    'project_id' => $item->project_id,
                    'project_name' => $item->project_name,
                    'project_status' => $item->project_status,
                    'total_cost' => (float) $item->total_cost,
                    'daily_report_count' => (int) $item->daily_report_count,
                ];
            })
            ->toArray();
    }

    /**
     * Get full dashboard data
     *
     * @param int|null $projectId Optional project filter
     * @return array
     */
    public function getDashboard(?int $projectId = null): array
    {
        return [
            'daily_costs' => $this->getDailyCosts($projectId),
            'top_materials' => $this->getTopMaterials($projectId),
            'costs_per_project' => $this->getCostsPerProject(),
        ];
    }

    /**
     * Get advanced dashboard data with daily costs from RAP, top materials, and total cost
     *
     * @param int $projectId Project ID (required)
     * @return array
     * @throws Exception
     */
    public function getAdvancedDashboard(int $projectId): array
    {
        try {
            // Verify project exists
            Project::findOrFail($projectId);

            // Get all data in parallel with efficient queries
            $dailyCosts = $this->getDailyCostsFromRAP($projectId);
            $topMaterials = $this->getTopMaterialsByProject($projectId);
            $totalCost = $this->getTotalCostFromRAP($projectId);

            $result = [
                'daily_costs' => $dailyCosts,
                'top_materials' => $topMaterials,
                'total_cost' => $totalCost,
            ];

            Log::info('Advanced dashboard generated', [
                'project_id' => $projectId,
                'result' => $result
            ]);

            return $result;
        } catch (Exception $e) {
            Log::error('Failed to get advanced dashboard', [
                'project_id' => $projectId,
                'error' => $e->getMessage()
            ]);

            throw new Exception('Gagal mengambil advanced dashboard: ' . $e->getMessage());
        }
    }

    /**
     * Get daily costs from RAP details grouped by date
     *
     * @param int $projectId
     * @return array
     */
    protected function getDailyCostsFromRAP(int $projectId): array
    {
        return RAPDetail::join('rap_items', 'rap_details.rap_item_id', '=', 'rap_items.id')
            ->where('rap_items.project_id', $projectId)
            ->select(
                DB::raw('DATE(rap_details.created_at) as date'),
                DB::raw('SUM(rap_details.actual_cost) as total')
            )
            ->groupBy(DB::raw('DATE(rap_details.created_at)'))
            ->orderBy('date')
            ->get()
            ->map(function ($item) {
                return [
                    'date' => $item->date,
                    'total' => (float) $item->total,
                ];
            })
            ->toArray();
    }

    /**
     * Get top 5 materials by quantity for a specific project
     *
     * @param int $projectId
     * @return array
     */
    protected function getTopMaterialsByProject(int $projectId): array
    {
        return DailyMaterialUsage::join('materials', 'daily_material_usages.material_id', '=', 'materials.id')
            ->join('daily_reports', 'daily_material_usages.daily_report_id', '=', 'daily_reports.id')
            ->where('daily_reports.project_id', $projectId)
            ->select(
                'materials.name as material_name',
                DB::raw('SUM(daily_material_usages.qty) as total_qty')
            )
            ->groupBy('materials.id', 'materials.name')
            ->orderByDesc('total_qty')
            ->limit(5)
            ->get()
            ->map(function ($item) {
                return [
                    'material_name' => $item->material_name,
                    'total_qty' => (float) $item->total_qty,
                ];
            })
            ->toArray();
    }

    /**
     * Get total cost from RAP details for a specific project
     *
     * @param int $projectId
     * @return float
     */
    protected function getTotalCostFromRAP(int $projectId): float
    {
        return (float) RAPDetail::join('rap_items', 'rap_details.rap_item_id', '=', 'rap_items.id')
            ->where('rap_items.project_id', $projectId)
            ->sum('rap_details.actual_cost');
    }
}
