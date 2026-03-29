<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class MaterialMutation extends Model
{
    use HasFactory;

    protected $table = 'material_mutations';

    protected $fillable = [
        'daily_report_id',
        'material_id',
        'type',
        'qty',
        'description',
    ];

    protected $casts = [
        'qty' => 'decimal:2',
    ];

    /**
     * Get the material that owns the mutation.
     */
    public function material(): BelongsTo
    {
        return $this->belongsTo(Material::class);
    }

    /**
     * Get the daily report that owns the mutation.
     */
    public function dailyReport(): BelongsTo
    {
        return $this->belongsTo(DailyReport::class);
    }
}
