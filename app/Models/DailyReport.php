<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class DailyReport extends Model
{
    use HasFactory;

    const STATUS_DRAFT = 'draft';
    const STATUS_SUBMITTED = 'submitted';
    const STATUS_APPROVED = 'approved';
    const STATUS_REJECTED = 'rejected';

    protected $fillable = [
        'project_id',
        'date',
        'weather',
        'worker_count',
        'status',
        'approved_by',
        'approved_at',
    ];

    protected $casts = [
        'date' => 'date',
        'approved_at' => 'datetime',
    ];

    /**
     * Check if report is in draft status
     */
    public function isDraft(): bool
    {
        return $this->status === self::STATUS_DRAFT;
    }

    /**
     * Check if report is submitted
     */
    public function isSubmitted(): bool
    {
        return $this->status === self::STATUS_SUBMITTED;
    }

    /**
     * Check if report is approved
     */
    public function isApproved(): bool
    {
        return $this->status === self::STATUS_APPROVED;
    }

    /**
     * Check if report is rejected
     */
    public function isRejected(): bool
    {
        return $this->status === self::STATUS_REJECTED;
    }

    /**
     * Check if report can be submitted
     */
    public function canBeSubmitted(): bool
    {
        return $this->isDraft() || $this->isRejected();
    }

    /**
     * Check if report can be approved/rejected
     */
    public function canBeReviewed(): bool
    {
        return $this->isSubmitted();
    }

    /**
     * Get the user who approved this report
     */
    public function approver(): BelongsTo
    {
        return $this->belongsTo(User::class, 'approved_by');
    }

    /**
     * Approve the report
     */
    public function approve(User $user): void
    {
        $this->update([
            'status' => self::STATUS_APPROVED,
            'approved_by' => $user->id,
            'approved_at' => now(),
        ]);
    }

    /**
     * Reject the report
     */
    public function reject(): void
    {
        $this->update([
            'status' => self::STATUS_REJECTED,
            'approved_by' => null,
            'approved_at' => null,
        ]);
    }

    /**
     * Get the project that owns the daily report
     */
    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class);
    }

    /**
     * Get the material usages for the daily report
     */
    public function materialUsages(): HasMany
    {
        return $this->hasMany(DailyMaterialUsage::class);
    }

    /**
     * Get the photos for the daily report
     */
    public function photos(): HasMany
    {
        return $this->hasMany(DailyReportPhoto::class);
    }

    /**
     * Get the equipment usages for the daily report
     */
    public function equipmentUsages(): HasMany
    {
        return $this->hasMany(EquipmentUsage::class);
    }
}
