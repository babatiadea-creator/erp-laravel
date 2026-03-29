<?php

namespace App\Services;

use App\Models\Material;
use App\Models\MaterialStock;
use App\Models\MaterialTransaction;
use App\Exceptions\InsufficientStockException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Exception;

class MaterialService
{
    /**
     * Add stock to a material
     *
     * Creates a new stock record if material doesn't have stock yet,
     * or updates existing stock by adding the quantity.
     *
     * @param int $materialId
     * @param float $qty
     * @return MaterialStock
     * @throws Exception
     */
    public function addStock(int $materialId, float $qty): MaterialStock
    {
        return DB::transaction(function () use ($materialId, $qty) {
            try {
                // Validate material exists
                $material = Material::findOrFail($materialId);

                // Check if material already has stock
                $materialStock = MaterialStock::where('material_id', $materialId)->first();

                if ($materialStock) {
                    // Update existing stock
                    $materialStock = $this->updateExistingStock($materialStock, $qty);
                } else {
                    // Create new stock record
                    $materialStock = $this->createNewStock($materialId, $qty);
                }

                // Create transaction record for stock addition
                MaterialTransaction::create([
                    'material_id' => $materialId,
                    'type' => 'IN',
                    'qty' => $qty,
                    'description' => 'Penambahan stok',
                ]);

                Log::info('Material stock updated successfully', [
                    'material_id' => $materialId,
                    'material_name' => $material->name,
                    'quantity_added' => $qty,
                    'new_quantity' => $materialStock->qty
                ]);

                return $materialStock;
            } catch (Exception $e) {
                Log::error('Failed to add material stock', [
                    'material_id' => $materialId,
                    'quantity' => $qty,
                    'error' => $e->getMessage()
                ]);

                throw new Exception('Gagal menambah stok material: ' . $e->getMessage());
            }
        });
    }

    /**
     * Create new stock record
     *
     * @param int $materialId
     * @param float $qty
     * @return MaterialStock
     */
    protected function createNewStock(int $materialId, float $qty): MaterialStock
    {
        return MaterialStock::create([
            'material_id' => $materialId,
            'qty' => $qty,
        ]);
    }

    /**
     * Update existing stock by adding quantity
     *
     * @param MaterialStock $materialStock
     * @param float $qty
     * @return MaterialStock
     */
    protected function updateExistingStock(MaterialStock $materialStock, float $qty): MaterialStock
    {
        $materialStock->qty = $materialStock->qty + $qty;
        $materialStock->save();

        return $materialStock;
    }

    /**
     * Reduce stock from a material
     *
     * Validates stock availability and reduces the quantity.
     * Throws exception if material stock doesn't exist or quantity is insufficient.
     *
     * @param int $materialId
     * @param float $qty
     * @return MaterialStock
     * @throws InsufficientStockException
     * @throws Exception
     */
    public function reduceStock(int $materialId, float $qty): MaterialStock
    {
        return DB::transaction(function () use ($materialId, $qty) {
            try {
                // Validate material exists
                $material = Material::findOrFail($materialId);

                // Get existing stock with lock for update
                $materialStock = MaterialStock::where('material_id', $materialId)
                    ->lockForUpdate()
                    ->first();

                // Check if stock exists
                if (!$materialStock) {
                    throw new Exception("Stock untuk material '{$material->name}' tidak ditemukan");
                }

                // Check if quantity is sufficient
                if ($materialStock->qty < $qty) {
                    throw new InsufficientStockException($materialId, $qty, $materialStock->qty);
                }

                // Reduce stock
                $materialStock->qty = $materialStock->qty - $qty;
                $materialStock->save();

                // Create transaction record for stock reduction
                MaterialTransaction::create([
                    'material_id' => $materialId,
                    'type' => 'OUT',
                    'qty' => $qty,
                    'description' => 'Pemakaian material (daily report)',
                ]);

                Log::info('Material stock reduced successfully', [
                    'material_id' => $materialId,
                    'material_name' => $material->name,
                    'quantity_reduced' => $qty,
                    'remaining_quantity' => $materialStock->qty
                ]);

                return $materialStock;
            } catch (InsufficientStockException $e) {
                Log::warning('Insufficient stock for material', [
                    'material_id' => $materialId,
                    'requested_quantity' => $qty,
                    'error' => $e->getMessage()
                ]);

                throw $e;
            } catch (Exception $e) {
                Log::error('Failed to reduce material stock', [
                    'material_id' => $materialId,
                    'quantity' => $qty,
                    'error' => $e->getMessage()
                ]);

                throw new Exception('Gagal mengurangi stok material: ' . $e->getMessage());
            }
        });
    }
}
