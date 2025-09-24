<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class DeliveryPersonProfile extends Model
{
    use HasFactory;

    /**
     * The attributes that are mass assignable.
     */
    protected $fillable = [
        'user_id',
        'license_number',
        'aadhaar',
        'pan',
        'address',
        'vehicle_details',
        'is_available',
        'rating',
    ];

    /**
     * The attributes that should be cast.
     */
    protected function casts(): array
    {
        return [
            'vehicle_details' => 'array',
            'is_available' => 'boolean',
            'rating' => 'decimal:2',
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
     * Get formatted vehicle information.
     */
    public function getVehicleInfoAttribute(): string
    {
        if (!$this->vehicle_details) {
            return 'No vehicle information';
        }

        $details = $this->vehicle_details;
        $info = [];

        if (isset($details['type'])) {
            $info[] = $details['type'];
        }
        if (isset($details['model'])) {
            $info[] = $details['model'];
        }
        if (isset($details['number'])) {
            $info[] = $details['number'];
        }

        return implode(' - ', $info) ?: 'Vehicle details available';
    }

    /**
     * Check if profile is complete.
     */
    public function isComplete(): bool
    {
        return !empty($this->license_number) && 
               !empty($this->aadhaar) && 
               !empty($this->pan) && 
               !empty($this->address);
    }

    /**
     * Get rating stars display.
     */
    public function getRatingStarsAttribute(): string
    {
        $rating = $this->rating;
        $stars = str_repeat('★', floor($rating));
        $halfStar = ($rating - floor($rating)) >= 0.5 ? '☆' : '';
        $emptyStars = str_repeat('☆', 5 - ceil($rating));
        
        return $stars . $halfStar . $emptyStars;
    }
}
