<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class UIScreen extends Model
{
    use HasFactory;

    protected $fillable = [
        'screen_name',
        'title',
        'description',
        'schema',
        'version',
        'is_active',
        'metadata',
    ];

    protected $casts = [
        'schema' => 'array',
        'metadata' => 'array',
        'is_active' => 'boolean',
    ];

    /**
     * Scope to get only active screens
     */
    public function scopeActive($query)
    {
        return $query->where('is_active', true);
    }

    /**
     * Get screen by name
     */
    public function scopeByName($query, $name)
    {
        return $query->where('screen_name', $name);
    }

    /**
     * Get cache duration from metadata
     */
    public function getCacheDuration()
    {
        return $this->metadata['cache_duration'] ?? 3600;
    }

    /**
     * Check if screen requires authentication
     */
    public function requiresAuth()
    {
        return $this->metadata['requires_auth'] ?? false;
    }
}
