<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Material extends Model
{
    use HasFactory;

    protected $fillable = [
        'division_id',
        'name',
        'unit',
        'price',
    ];

    protected $casts = [
        'price' => 'decimal:2',
    ];

    /**
     * Get the division that owns the material.
     */
    public function division(): BelongsTo
    {
        return $this->belongsTo(Division::class);
    }

    /**
     * Get the daily material usages for the material
     */
    public function dailyMaterialUsages(): HasMany
    {
        return $this->hasMany(DailyMaterialUsage::class);
    }

    /**
     * Get the stock for the material
     */
    public function stock(): HasMany
    {
        return $this->hasMany(MaterialStock::class);
    }
}
