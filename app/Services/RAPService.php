<?php

namespace App\Services;

use App\Models\RAPItem;
use App\Models\RAPDetail;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Exception;

class RAPService
{
    /**
     * Create RAP (Rencana Anggaran Pelaksanaan) for a project
     *
     * Creates RAP items and their details in a single transaction.
     * Supports hierarchical structure with parent-child items.
     *
     * @param int $projectId
     * @param array $data
     * @return array ['items' => Collection, 'details' => Collection]
     * @throws Exception
     */
    public function createRAP(int $projectId, array $data): array
    {
        return DB::transaction(function () use ($projectId, $data) {
            try {
                $items = collect();
                $details = collect();

                foreach ($data['items'] as $itemData) {
                    // Create RAP item
                    $rapItem = $this->createRAPItem($projectId, $itemData);
                    $items->push($rapItem);

                    // Create RAP details if provided
                    if (isset($itemData['details']) && is_array($itemData['details'])) {
                        foreach ($itemData['details'] as $detailData) {
                            $rapDetail = $this->createRAPDetail($rapItem->id, $detailData);
                            $details->push($rapDetail);
                        }
                    }
                }

                Log::info('RAP created successfully', [
                    'project_id' => $projectId,
                    'items_count' => $items->count(),
                    'details_count' => $details->count(),
                ]);

                return [
                    'items' => $items,
                    'details' => $details,
                ];
            } catch (Exception $e) {
                Log::error('Failed to create RAP', [
                    'project_id' => $projectId,
                    'error' => $e->getMessage(),
                ]);

                throw new Exception('Gagal membuat RAP: ' . $e->getMessage());
            }
        });
    }

    /**
     * Create a single RAP item
     *
     * @param int $projectId
     * @param array $itemData
     * @return RAPItem
     */
    protected function createRAPItem(int $projectId, array $itemData): RAPItem
    {
        $rapItem = RAPItem::create([
            'project_id' => $projectId,
            'name' => $itemData['name'],
            'parent_id' => $itemData['parent_id'] ?? null,
        ]);

        Log::info('RAP item created', [
            'rap_item_id' => $rapItem->id,
            'name' => $rapItem->name,
            'parent_id' => $rapItem->parent_id,
        ]);

        return $rapItem;
    }

    /**
     * Create a single RAP detail
     *
     * @param int $rapItemId
     * @param array $detailData
     * @return RAPDetail
     */
    protected function createRAPDetail(int $rapItemId, array $detailData): RAPDetail
    {
        $rapDetail = RAPDetail::create([
            'rap_item_id' => $rapItemId,
            'type' => $detailData['type'],
            'material_id' => $detailData['material_id'] ?? null,
            'planned_qty' => $detailData['planned_qty'] ?? 0,
            'planned_cost' => $detailData['planned_cost'] ?? 0,
            'actual_qty' => 0,
            'actual_cost' => 0,
        ]);

        Log::info('RAP detail created', [
            'rap_detail_id' => $rapDetail->id,
            'rap_item_id' => $rapItemId,
            'type' => $rapDetail->type,
            'material_id' => $rapDetail->material_id,
            'planned_qty' => $rapDetail->planned_qty,
            'planned_cost' => $rapDetail->planned_cost,
        ]);

        return $rapDetail;
    }

    /**
     * Update RAP detail actual quantity and cost when material is used
     *
     * @param int $rapItemId
     * @param int $materialId
     * @param float $qty
     * @param float $price
     * @return RAPDetail|null
     */
    public function updateRAPRealisasi(int $rapItemId, int $materialId, float $qty, float $price): ?RAPDetail
    {
        $rapDetail = RAPDetail::where('rap_item_id', $rapItemId)
            ->where('material_id', $materialId)
            ->where('type', 'material')
            ->first();

        if ($rapDetail) {
            $actualCost = round($qty * $price, 2);

            $rapDetail->update([
                'actual_qty' => $rapDetail->actual_qty + $qty,
                'actual_cost' => $rapDetail->actual_cost + $actualCost,
            ]);

            $rapDetail->refresh();

            Log::info('RAP realisasi updated', [
                'rap_item_id' => $rapItemId,
                'material_id' => $materialId,
                'qty_added' => $qty,
                'cost_added' => $actualCost,
                'new_actual_qty' => $rapDetail->actual_qty,
                'new_actual_cost' => $rapDetail->actual_cost,
            ]);

            return $rapDetail;
        }

        Log::warning('RAP detail not found for update realisasi', [
            'rap_item_id' => $rapItemId,
            'material_id' => $materialId,
        ]);

        return null;
    }
}
