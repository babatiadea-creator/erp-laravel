<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class DailyMaterialUsage extends Model
{
    use HasFactory;

    protected $fillable = [
        'daily_report_id',
        'material_id',
        'rap_item_id',
        'qty',
        'total_cost',
    ];

    protected $casts = [
        'qty' => 'decimal:2',
        'total_cost' => 'decimal:2',
    ];

    /**
     * Get the daily report that owns the material usage
     */
    public function dailyReport(): BelongsTo
    {
        return $this->belongsTo(DailyReport::class);
    }

    /**
     * Get the material that owns the material usage
     */
    public function material(): BelongsTo
    {
        return $this->belongsTo(Material::class);
    }

    /**
     * Get the RAP item that owns the material usage
     */
    public function rapItem(): BelongsTo
    {
        return $this->belongsTo(RAPItem::class);
    }
}
