<?php

namespace App\Services;

use App\Models\MaterialMutation;
use App\Models\MaterialStock;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Exception;

class MaterialMutationService
{
    /**
     * Store a new material mutation and update stock.
     *
     * @param array $data
     * @return MaterialMutation
     * @throws Exception
     */
    public function store(array $data): MaterialMutation
    {
        return DB::transaction(function () use ($data) {
            try {
                $materialId = $data['material_id'];
                $type = $data['type'];
                $qty = $data['qty'];

                // Get or create material stock
                $materialStock = MaterialStock::firstOrCreate(
                    ['material_id' => $materialId],
                    ['qty' => 0]
                );

                // Handle mutation based on type
                if ($type === 'in') {
                    // Stock in: add quantity
                    $materialStock->qty += $qty;
                } else {
                    // Stock out: validate and subtract quantity
                    if ($materialStock->qty < $qty) {
                        throw new Exception('Stok tidak mencukupi. Stok tersedia: ' . $materialStock->qty);
                    }
                    $materialStock->qty -= $qty;
                }

                // Save updated stock
                $materialStock->save();

                // Create mutation record
                $mutation = MaterialMutation::create([
                    'daily_report_id' => $data['daily_report_id'] ?? null,
                    'material_id' => $materialId,
                    'type' => $type,
                    'qty' => $qty,
                    'description' => $data['description'] ?? null,
                ]);

                Log::info('Material mutation created successfully', [
                    'mutation_id' => $mutation->id,
                    'material_id' => $materialId,
                    'type' => $type,
                    'qty' => $qty,
                    'new_stock' => $materialStock->qty,
                ]);

                return $mutation->load('material');
            } catch (Exception $e) {
                Log::error('Failed to create material mutation', [
                    'error' => $e->getMessage(),
                    'data' => $data,
                ]);

                throw $e;
            }
        });
    }

    /**
     * Get all material mutations.
     *
     * @return \Illuminate\Database\Eloquent\Collection
     */
    public function getAll()
    {
        return MaterialMutation::with('material')
            ->orderBy('created_at', 'desc')
            ->get();
    }

    /**
     * Get material mutation by ID.
     *
     * @param int $id
     * @return MaterialMutation
     * @throws Exception
     */
    public function getById(int $id): MaterialMutation
    {
        $mutation = MaterialMutation::with('material')->find($id);

        if (!$mutation) {
            throw new Exception('Material mutation tidak ditemukan.');
        }

        return $mutation;
    }

    /**
     * Get mutations by material ID.
     *
     * @param int $materialId
     * @return \Illuminate\Database\Eloquent\Collection
     */
    public function getByMaterialId(int $materialId)
    {
        return MaterialMutation::with('material')
            ->where('material_id', $materialId)
            ->orderBy('created_at', 'desc')
            ->get();
    }
}
