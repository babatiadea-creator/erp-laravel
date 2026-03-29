<?php

namespace App\Services;

use App\Models\DailyReport;
use App\Models\Material;
use App\Models\DailyMaterialUsage;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Exception;

class DailyReportService
{
    /**
     * @var MaterialService
     */
    protected MaterialService $materialService;

    /**
     * @var RAPService
     */
    protected RAPService $rapService;

    /**
     * @var FinanceService
     */
    protected FinanceService $financeService;

    /**
     * Constructor with dependency injection
     *
     * @param MaterialService $materialService
     * @param RAPService $rapService
     * @param FinanceService $financeService
     */
    public function __construct(
        MaterialService $materialService,
        RAPService $rapService,
        FinanceService $financeService
    ) {
        $this->materialService = $materialService;
        $this->rapService = $rapService;
        $this->financeService = $financeService;
    }

    /**
     * Store a new daily report with material usages
     *
     * @param array $data
     * @return DailyReport
     * @throws Exception
     */
    public function store(array $data): DailyReport
    {
        return DB::transaction(function () use ($data) {
            try {
                // Create daily report
                $dailyReport = $this->createDailyReport($data);

                // Process material usages
                $this->processMaterialUsages($dailyReport->id, $data['materials'], $data['date']);

                // Load relationships for response
                $dailyReport->load('materialUsages.material');

                Log::info('Daily report created successfully', [
                    'daily_report_id' => $dailyReport->id,
                    'project_id' => $data['project_id'],
                    'materials_count' => count($data['materials'])
                ]);

                return $dailyReport;
            } catch (Exception $e) {
                Log::error('Failed to create daily report', [
                    'error' => $e->getMessage(),
                    'data' => $data
                ]);

                throw new Exception('Gagal menyimpan daily report: ' . $e->getMessage());
            }
        });
    }

    /**
     * Create daily report
     *
     * @param array $data
     * @return DailyReport
     */
    protected function createDailyReport(array $data): DailyReport
    {
        return DailyReport::create([
            'project_id' => $data['project_id'],
            'date' => $data['date'],
            'weather' => $data['weather'],
            'worker_count' => $data['worker_count'] ?? null,
            'status' => DailyReport::STATUS_DRAFT,
        ]);
    }

    /**
     * Process material usages
     *
     * @param int $dailyReportId
     * @param array $materials
     * @param string $date
     * @return void
     * @throws Exception
     */
    protected function processMaterialUsages(int $dailyReportId, array $materials, string $date): void
    {
        foreach ($materials as $materialData) {
            $materialId = $materialData['material_id'];
            $rapItemId = $materialData['rap_item_id'];
            $qty = $materialData['qty'];

            // Reduce stock before saving usage
            $this->materialService->reduceStock($materialId, $qty);

            // Get material for price calculation
            $material = Material::findOrFail($materialId);
            $totalCost = $this->calculateTotalCost($qty, $material->price);

            // Save material usage
            DailyMaterialUsage::create([
                'daily_report_id' => $dailyReportId,
                'material_id' => $materialId,
                'rap_item_id' => $rapItemId,
                'qty' => $qty,
                'total_cost' => $totalCost,
            ]);

            // Create journal entry for material usage
            $description = "Pemakaian material {$material->name} - Qty: {$qty}";
            $this->financeService->createMaterialUsageJournal($date, $description, $totalCost);

            // Update RAP realisasi
            $this->rapService->updateRAPRealisasi($rapItemId, $materialId, $qty, $material->price);
        }
    }

    /**
     * Calculate total cost
     *
     * @param float $qty
     * @param float $price
     * @return float
     */
    protected function calculateTotalCost(float $qty, float $price): float
    {
        return round($qty * $price, 2);
    }

    /**
     * Submit daily report for approval
     *
     * @param int $id
     * @return DailyReport
     * @throws Exception
     */
    public function submit(int $id): DailyReport
    {
        $dailyReport = DailyReport::findOrFail($id);

        if (!$dailyReport->isDraft()) {
            throw new Exception('Laporan harian tidak dapat disubmit. Status harus draft.');
        }

        $dailyReport->update([
            'status' => DailyReport::STATUS_SUBMITTED,
        ]);

        Log::info('Daily report submitted', [
            'daily_report_id' => $id,
            'previous_status' => $dailyReport->getOriginal('status'),
            'new_status' => DailyReport::STATUS_SUBMITTED,
        ]);

        return $dailyReport->fresh();
    }

    /**
     * Approve daily report
     *
     * @param int $id
     * @param string|null $notes
     * @return DailyReport
     * @throws Exception
     */
    public function approve(int $id, ?string $notes = null): DailyReport
    {
        $dailyReport = DailyReport::findOrFail($id);

        if (!$dailyReport->canBeReviewed()) {
            throw new Exception('Laporan harian tidak dapat diapprove. Status saat ini: ' . $dailyReport->status);
        }

        $dailyReport->update([
            'status' => DailyReport::STATUS_APPROVED,
            'approved_by' => 1,
            'approved_at' => now(),
        ]);

        Log::info('Daily report approved', [
            'daily_report_id' => $id,
            'previous_status' => $dailyReport->getOriginal('status'),
            'new_status' => DailyReport::STATUS_APPROVED,
            'approved_by' => 1,
            'notes' => $notes,
        ]);

        return $dailyReport->fresh();
    }

    /**
     * Reject daily report
     *
     * @param int $id
     * @param string $reason
     * @return DailyReport
     * @throws Exception
     */
    public function reject(int $id, string $reason): DailyReport
    {
        $dailyReport = DailyReport::findOrFail($id);

        if (!$dailyReport->canBeReviewed()) {
            throw new Exception('Laporan harian tidak dapat direject. Status saat ini: ' . $dailyReport->status);
        }

        $dailyReport->update([
            'status' => DailyReport::STATUS_REJECTED,
        ]);

        Log::info('Daily report rejected', [
            'daily_report_id' => $id,
            'previous_status' => $dailyReport->getOriginal('status'),
            'new_status' => DailyReport::STATUS_REJECTED,
            'reason' => $reason,
        ]);

        return $dailyReport->fresh();
    }

    /**
     * Get daily report by ID
     *
     * @param int $id
     * @return DailyReport
     */
    public function getById(int $id): DailyReport
    {
        return DailyReport::with(['materialUsages.material', 'photos', 'equipmentUsages'])
            ->findOrFail($id);
    }

    /**
     * Get daily reports with filters
     *
     * @param array $filters
     * @return \Illuminate\Pagination\LengthAwarePaginator
     */
    public function getPaginated(array $filters = []): \Illuminate\Pagination\LengthAwarePaginator
    {
        $query = DailyReport::with(['project', 'materialUsages.material']);

        if (isset($filters['project_id'])) {
            $query->where('project_id', $filters['project_id']);
        }

        if (isset($filters['status'])) {
            $query->where('status', $filters['status']);
        }

        if (isset($filters['date_from'])) {
            $query->where('date', '>=', $filters['date_from']);
        }

        if (isset($filters['date_to'])) {
            $query->where('date', '<=', $filters['date_to']);
        }

        return $query->orderBy('date', 'desc')->paginate($filters['per_page'] ?? 15);
    }
}
