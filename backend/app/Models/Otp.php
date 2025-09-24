<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Carbon\Carbon;

class Otp extends Model
{
    use HasFactory;

    /**
     * The attributes that are mass assignable.
     */
    protected $fillable = [
        'phone',
        'otp_code',
        'expires_at',
        'verified_at',
        'attempts',
        'metadata',
    ];

    /**
     * The attributes that should be cast.
     */
    protected function casts(): array
    {
        return [
            'expires_at' => 'datetime',
            'verified_at' => 'datetime',
            'metadata' => 'array',
        ];
    }

    /**
     * Check if OTP is expired.
     */
    public function isExpired(): bool
    {
        return $this->expires_at->isPast();
    }

    /**
     * Check if OTP is verified.
     */
    public function isVerified(): bool
    {
        return !is_null($this->verified_at);
    }

    /**
     * Mark OTP as verified.
     */
    public function markAsVerified(): void
    {
        $this->update(['verified_at' => now()]);
    }

    /**
     * Increment attempts counter.
     */
    public function incrementAttempts(): void
    {
        $this->increment('attempts');
    }

    /**
     * Generate a new OTP code.
     */
    public static function generateCode(): string
    {
        // For development, always return 123456
        if (app()->environment('local', 'development')) {
            return '123456';
        }
        
        // For production, generate random 6-digit code
        return str_pad(random_int(0, 999999), 6, '0', STR_PAD_LEFT);
    }

    /**
     * Create a new OTP for a phone number.
     */
    public static function createForPhone(string $phone, array $metadata = []): self
    {
        // Delete any existing OTPs for this phone
        static::where('phone', $phone)->delete();

        return static::create([
            'phone' => $phone,
            'otp_code' => static::generateCode(),
            'expires_at' => now()->addMinutes(5),
            'metadata' => $metadata,
        ]);
    }

    /**
     * Find valid OTP for phone and code.
     */
    public static function findValidOtp(string $phone, string $code): ?self
    {
        return static::where('phone', $phone)
            ->where('otp_code', $code)
            ->where('expires_at', '>', now())
            ->whereNull('verified_at')
            ->first();
    }
}
