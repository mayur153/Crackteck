<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class FieldExecutiveProfile extends Model
{
    use HasFactory;

    /**
     * The attributes that are mass assignable.
     */
    protected $fillable = [
        'user_id',
        'expertise',
        'additional_expertise',
        'aadhaar',
        'pan',
        'address',
        'certifications',
        'is_available',
    ];

    /**
     * The attributes that should be cast.
     */
    protected function casts(): array
    {
        return [
            'certifications' => 'array',
            'is_available' => 'boolean',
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
     * Get formatted expertise list.
     */
    public function getFormattedExpertiseAttribute(): string
    {
        $expertise = [$this->expertise];
        
        if ($this->additional_expertise) {
            $expertise[] = $this->additional_expertise;
        }
        
        return implode(', ', array_filter($expertise));
    }

    /**
     * Check if profile is complete.
     */
    public function isComplete(): bool
    {
        return !empty($this->expertise) && 
               !empty($this->aadhaar) && 
               !empty($this->pan) && 
               !empty($this->address);
    }
}
