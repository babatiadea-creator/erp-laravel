<?php

namespace App\Services;

use App\Models\EquipmentUsage;
use App\Models\DailyReport;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Http\UploadedFile;
use Exception;

class EquipmentUsageService
{
    /**
     * Store a new equipment usage
     *
     * @param int $dailyReportId
     * @param array $data
     * @return EquipmentUsage
     * @throws Exception
     */
    public function store(int $dailyReportId, array $data): EquipmentUsage
    {
        return DB::transaction(function () use ($dailyReportId, $data) {
            try {
                // Verify daily report exists
                $dailyReport = DailyReport::findOrFail($dailyReportId);

                // Calculate total hours
                $totalHours = $this->calculateTotalHours($data['hm_start'], $data['hm_end']);

                // Handle photo upload if exists
                $photoPath = null;
                if (isset($data['photo']) && $data['photo'] instanceof UploadedFile) {
                    $photoPath = $this->uploadPhoto($data['photo']);
                }

                // Create equipment usage
                $equipmentUsage = EquipmentUsage::create([
                    'daily_report_id' => $dailyReportId,
                    'equipment_name' => $data['equipment_name'],
                    'hm_start' => $data['hm_start'],
                    'hm_end' => $data['hm_end'],
                    'total_hours' => $totalHours,
                    'photo_path' => $photoPath,
                ]);

                Log::info('Equipment usage created successfully', [
                    'equipment_usage_id' => $equipmentUsage->id,
                    'daily_report_id' => $dailyReportId,
                    'equipment_name' => $data['equipment_name'],
                    'total_hours' => $totalHours,
                ]);

                return $equipmentUsage;
            } catch (Exception $e) {
                Log::error('Failed to create equipment usage', [
                    'error' => $e->getMessage(),
                    'daily_report_id' => $dailyReportId,
                    'data' => $data,
                ]);

                throw new Exception('Gagal menyimpan equipment usage: ' . $e->getMessage());
            }
        });
    }

    /**
     * Calculate total hours from hm_start and hm_end
     *
     * @param float $hmStart
     * @param float $hmEnd
     * @return float
     */
    protected function calculateTotalHours(float $hmStart, float $hmEnd): float
    {
        return round($hmEnd - $hmStart, 2);
    }

    /**
     * Upload photo to storage
     *
     * @param UploadedFile $photo
     * @return string
     */
    protected function uploadPhoto(UploadedFile $photo): string
    {
        // Store in equipment folder with timestamp
        $filename = time() . '_' . $photo->getClientOriginalName();
        $path = $photo->storeAs('equipment', $filename, 'public');

        return $path;
    }

    /**
     * Get equipment usages by daily report ID
     *
     * @param int $dailyReportId
     * @return \Illuminate\Database\Eloquent\Collection
     */
    public function getByDailyReportId(int $dailyReportId)
    {
        return EquipmentUsage::where('daily_report_id', $dailyReportId)
            ->orderBy('created_at', 'desc')
            ->get();
    }

    /**
     * Get equipment usage by ID
     *
     * @param int $id
     * @return EquipmentUsage
     * @throws Exception
     */
    public function getById(int $id): EquipmentUsage
    {
        $equipmentUsage = EquipmentUsage::find($id);

        if (!$equipmentUsage) {
            throw new Exception('Equipment usage tidak ditemukan.');
        }

        return $equipmentUsage;
    }

    /**
     * Delete equipment usage
     *
     * @param int $id
     * @return bool
     * @throws Exception
     */
    public function delete(int $id): bool
    {
        return DB::transaction(function () use ($id) {
            try {
                $equipmentUsage = $this->getById($id);

                // Delete photo if exists
                if ($equipmentUsage->photo_path) {
                    \Illuminate\Support\Facades\Storage::disk('public')->delete($equipmentUsage->photo_path);
                }

                $equipmentUsage->delete();

                Log::info('Equipment usage deleted successfully', [
                    'equipment_usage_id' => $id,
                ]);

                return true;
            } catch (Exception $e) {
                Log::error('Failed to delete equipment usage', [
                    'error' => $e->getMessage(),
                    'equipment_usage_id' => $id,
                ]);

                throw new Exception('Gagal menghapus equipment usage: ' . $e->getMessage());
            }
        });
    }
}
