<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Role extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'display_name',
        'description',
        'icon',
        'metadata',
        'is_active',
        'sort_order',
    ];

    protected $casts = [
        'metadata' => 'array',
        'is_active' => 'boolean',
    ];

    /**
     * Scope to get only active roles
     */
    public function scopeActive($query)
    {
        return $query->where('is_active', true);
    }

    /**
     * Scope to order by sort order
     */
    public function scopeOrdered($query)
    {
        return $query->orderBy('sort_order');
    }

    /**
     * Get role metadata value
     */
    public function getMetadataValue($key, $default = null)
    {
        return $this->metadata[$key] ?? $default;
    }

    /**
     * Get role route
     */
    public function getRoute()
    {
        return $this->getMetadataValue('route');
    }

    /**
     * Get signup route
     */
    public function getSignupRoute()
    {
        return $this->getMetadataValue('signup_route');
    }

    /**
     * Get role color
     */
    public function getColor()
    {
        return $this->getMetadataValue('color', '#2196F3');
    }

    /**
     * Get required documents
     */
    public function getRequiredDocuments()
    {
        return $this->getMetadataValue('required_documents', []);
    }
}
