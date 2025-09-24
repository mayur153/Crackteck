<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class UserLocation extends Model
{
    use HasFactory;

    /**
     * The attributes that are mass assignable.
     */
    protected $fillable = [
        'user_id',
        'role_id',
        'latitude',
        'longitude',
        'address',
        'accuracy',
        'location_type',
        'is_active',
        'metadata',
    ];

    /**
     * The attributes that should be cast.
     */
    protected function casts(): array
    {
        return [
            'latitude' => 'decimal:8',
            'longitude' => 'decimal:8',
            'accuracy' => 'decimal:2',
            'is_active' => 'boolean',
            'metadata' => 'array',
        ];
    }

    /**
     * Get the user that owns the location.
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * Get the role associated with the location.
     */
    public function role(): BelongsTo
    {
        return $this->belongsTo(Role::class);
    }

    /**
     * Get formatted coordinates.
     */
    public function getCoordinatesAttribute(): string
    {
        return "{$this->latitude}, {$this->longitude}";
    }

    /**
     * Calculate distance to another location in kilometers.
     */
    public function distanceTo(float $lat, float $lng): float
    {
        $earthRadius = 6371; // Earth's radius in kilometers

        $latDelta = deg2rad($lat - $this->latitude);
        $lngDelta = deg2rad($lng - $this->longitude);

        $a = sin($latDelta / 2) * sin($latDelta / 2) +
             cos(deg2rad($this->latitude)) * cos(deg2rad($lat)) *
             sin($lngDelta / 2) * sin($lngDelta / 2);

        $c = 2 * atan2(sqrt($a), sqrt(1 - $a));

        return $earthRadius * $c;
    }

    /**
     * Store user location.
     */
    public static function storeForUser(
        User $user,
        float $latitude,
        float $longitude,
        array $metadata = []
    ): self {
        // Deactivate previous locations of the same type
        $locationType = $metadata['location_type'] ?? 'current';
        
        static::where('user_id', $user->id)
            ->where('location_type', $locationType)
            ->update(['is_active' => false]);

        return static::create([
            'user_id' => $user->id,
            'role_id' => $user->role_id,
            'latitude' => $latitude,
            'longitude' => $longitude,
            'address' => $metadata['address'] ?? null,
            'accuracy' => $metadata['accuracy'] ?? null,
            'location_type' => $locationType,
            'is_active' => true,
            'metadata' => $metadata,
        ]);
    }
}
