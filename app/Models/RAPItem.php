<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class RAPItem extends Model
{
    use HasFactory;

    protected $table = 'rap_items';

    protected $fillable = [
        'project_id',
        'name',
        'parent_id',
    ];

    /**
     * Get the project that owns the RAP item
     */
    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class);
    }

    /**
     * Get the parent RAP item (for hierarchical structure)
     */
    public function parent(): BelongsTo
    {
        return $this->belongsTo(RAPItem::class, 'parent_id');
    }

    /**
     * Get the child RAP items
     */
    public function children(): HasMany
    {
        return $this->hasMany(RAPItem::class, 'parent_id');
    }

    /**
     * Get the RAP details for this item
     */
    public function details(): HasMany
    {
        return $this->hasMany(RAPDetail::class, 'rap_item_id');
    }
}
