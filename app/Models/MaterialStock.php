<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class MaterialStock extends Model
{
    use HasFactory;

    protected $fillable = [
        'material_id',
        'qty',
    ];

    protected $casts = [
        'qty' => 'decimal:2',
    ];

    /**
     * Get the material that owns the stock
     */
    public function material(): BelongsTo
    {
        return $this->belongsTo(Material::class);
    }
}
