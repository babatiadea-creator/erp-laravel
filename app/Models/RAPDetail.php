<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class RAPDetail extends Model
{
    use HasFactory;

    protected $table = 'rap_details';

    protected $fillable = [
        'rap_item_id',
        'type',
        'material_id',
        'planned_qty',
        'planned_cost',
        'actual_qty',
        'actual_cost',
    ];

    protected $casts = [
        'planned_qty' => 'decimal:2',
        'planned_cost' => 'decimal:2',
        'actual_qty' => 'decimal:2',
        'actual_cost' => 'decimal:2',
    ];

    /**
     * Get the RAP item that owns the detail
     */
    public function rapItem(): BelongsTo
    {
        return $this->belongsTo(RAPItem::class, 'rap_item_id');
    }

    /**
     * Get the material associated with this detail (if type is material)
     */
    public function material(): BelongsTo
    {
        return $this->belongsTo(Material::class);
    }

    /**
     * Check if this detail is for material
     */
    public function isMaterial(): bool
    {
        return $this->type === 'material';
    }

    /**
     * Check if this detail is for labor (tenaga_kerja)
     */
    public function isLabor(): bool
    {
        return $this->type === 'tenaga_kerja';
    }

    /**
     * Check if this detail is for equipment (alat)
     */
    public function isEquipment(): bool
    {
        return $this->type === 'alat';
    }
}
