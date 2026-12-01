<?php

namespace App\Casts;

use Illuminate\Contracts\Database\Eloquent\CastsAttributes;
use Illuminate\Contracts\Encryption\DecryptException;
use Illuminate\Support\Facades\Crypt;

class FallbackEncrypted implements CastsAttributes
{
    public function get($model, string $key, $value, array $attributes): mixed
    {
        if (! is_string($value) || $value === '') {
            return $value;
        }

        try {
            return Crypt::decryptString($value);
        } catch (DecryptException) {
            return $value;
        }
    }

    public function set($model, string $key, $value, array $attributes): mixed
    {
        if (! is_string($value) || $value === '') {
            return $value;
        }

        try {
            Crypt::decryptString($value);
            return $value;
        } catch (DecryptException) {
            return Crypt::encryptString($value);
        }
    }
}
