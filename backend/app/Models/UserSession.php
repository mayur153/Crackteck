<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Str;

class UserSession extends Model
{
    use HasFactory;

    /**
     * The attributes that are mass assignable.
     */
    protected $fillable = [
        'user_id',
        'token',
        'expires_at',
        'device_info',
        'ip_address',
    ];

    /**
     * The attributes that should be cast.
     */
    protected function casts(): array
    {
        return [
            'expires_at' => 'datetime',
        ];
    }

    /**
     * Get the user that owns the session.
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * Check if session is expired.
     */
    public function isExpired(): bool
    {
        return $this->expires_at->isPast();
    }

    /**
     * Generate a new session token.
     */
    public static function generateToken(): string
    {
        return 'cracktech_' . Str::random(60) . '_' . time();
    }

    /**
     * Create a new session for a user.
     */
    public static function createForUser(User $user, array $metadata = []): self
    {
        return static::create([
            'user_id' => $user->id,
            'token' => static::generateToken(),
            'expires_at' => now()->addDays(30), // 30 days expiry
            'device_info' => $metadata['device_info'] ?? null,
            'ip_address' => $metadata['ip_address'] ?? request()->ip(),
        ]);
    }

    /**
     * Find valid session by token.
     */
    public static function findValidSession(string $token): ?self
    {
        return static::where('token', $token)
            ->where('expires_at', '>', now())
            ->with('user')
            ->first();
    }

    /**
     * Revoke (delete) the session.
     */
    public function revoke(): void
    {
        $this->delete();
    }
}
