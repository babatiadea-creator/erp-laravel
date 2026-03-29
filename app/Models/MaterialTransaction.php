<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class MaterialTransaction extends Model
{
    use HasFactory;

    /**
     * The attributes that are mass assignable.
     *
     * @var array<int, string>
     */
    protected $fillable = [
        'material_id',
        'type',
        'qty',
        'description',
    ];

    /**
     * The attributes that should be cast.
     *
     * @var array<string, string>
     */
    protected $casts = [
        'qty' => 'decimal:2',
    ];

    /**
     * Get the material that owns the transaction.
     */
    public function material(): BelongsTo
    {
        return $this->belongsTo(Material::class);
    }

    /**
     * Check if transaction is an IN type.
     *
     * @return bool
     */
    public function isIn(): bool
    {
        return $this->type === 'IN';
    }

    /**
     * Check if transaction is an OUT type.
     *
     * @return bool
     */
    public function isOut(): bool
    {
        return $this->type === 'OUT';
    }
}
