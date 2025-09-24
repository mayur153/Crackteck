<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SalesPersonProfile extends Model
{
    use HasFactory;

    /**
     * The attributes that are mass assignable.
     */
    protected $fillable = [
        'user_id',
        'aadhaar',
        'pan',
        'address',
        'territory_id',
        'sales_target',
        'achieved_sales',
        'is_active',
    ];

    /**
     * The attributes that should be cast.
     */
    protected function casts(): array
    {
        return [
            'sales_target' => 'decimal:2',
            'achieved_sales' => 'decimal:2',
            'is_active' => 'boolean',
        ];
    }

    /**
     * Get the user that owns the profile.
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * Calculate achievement percentage.
     */
    public function getAchievementPercentageAttribute(): float
    {
        if ($this->sales_target <= 0) {
            return 0;
        }

        return round(($this->achieved_sales / $this->sales_target) * 100, 2);
    }

    /**
     * Get remaining target amount.
     */
    public function getRemainingTargetAttribute(): float
    {
        return max(0, $this->sales_target - $this->achieved_sales);
    }

    /**
     * Check if target is achieved.
     */
    public function isTargetAchieved(): bool
    {
        return $this->achieved_sales >= $this->sales_target;
    }

    /**
     * Get formatted sales target.
     */
    public function getFormattedTargetAttribute(): string
    {
        return '₹' . number_format($this->sales_target, 2);
    }

    /**
     * Get formatted achieved sales.
     */
    public function getFormattedAchievedAttribute(): string
    {
        return '₹' . number_format($this->achieved_sales, 2);
    }

    /**
     * Check if profile is complete.
     */
    public function isComplete(): bool
    {
        return !empty($this->aadhaar) && 
               !empty($this->pan) && 
               !empty($this->address) &&
               !empty($this->territory_id);
    }
}
