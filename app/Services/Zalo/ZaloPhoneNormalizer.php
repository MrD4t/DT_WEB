<?php

namespace App\Services\Zalo;

class ZaloPhoneNormalizer
{
    public static function isStrictVnPhone(mixed $value): bool
    {
        return is_string($value) && (bool) preg_match('/^0[0-9]{9}$/', $value);
    }

    public static function normalizeChatPhone(string $input): ?string
    {
        $compact = preg_replace('/[\s.\-()]/', '', trim($input)) ?? '';
        if (preg_match('/^0[0-9]{9}$/', $compact)) {
            return $compact;
        }
        if (preg_match('/^\+?84([0-9]{9})$/', $compact, $m)) {
            return '0'.$m[1];
        }

        return null;
    }

    public static function extractPhoneFromText(string $text): ?string
    {
        $direct = self::normalizeChatPhone($text);
        if ($direct !== null) {
            return $direct;
        }

        if (! preg_match_all('/(?<!\d)(?:\+?84|0)(?:[\s.\-()]*\d){9}(?!\d)/', $text, $matches)) {
            return null;
        }

        foreach ($matches[0] as $raw) {
            $normalized = self::normalizeChatPhone($raw);
            if ($normalized !== null) {
                return $normalized;
            }
        }

        return null;
    }

    public static function extractPayloadPhone(array $message): ?string
    {
        $sources = [
            $message,
            is_array($message['from'] ?? null) ? $message['from'] : null,
            is_array($message['contact'] ?? null) ? $message['contact'] : null,
        ];

        foreach ($sources as $src) {
            if (! is_array($src)) {
                continue;
            }
            foreach (['phone', 'phone_number', 'phoneNumber', 'mobile'] as $key) {
                if (is_string($src[$key] ?? null)) {
                    $normalized = self::normalizeChatPhone($src[$key]);
                    if ($normalized !== null) {
                        return $normalized;
                    }
                }
            }
        }

        return null;
    }

    public static function findPhoneInMessage(array $message): ?string
    {
        $direct = self::extractPayloadPhone($message);
        if ($direct !== null) {
            return $direct;
        }

        $skipKeys = ['id', 'message_id', 'chat_id', 'user_id', 'date', 'timestamp'];
        $strings = [];

        $walk = function (mixed $value, string $key, int $depth) use (&$walk, &$strings, $skipKeys): void {
            if ($depth > 5 || $value === null) {
                return;
            }
            if (is_string($value) || is_int($value) || is_float($value)) {
                if (! in_array($key, $skipKeys, true)) {
                    $strings[] = (string) $value;
                }

                return;
            }
            if (is_array($value)) {
                foreach ($value as $k => $v) {
                    $walk($v, is_string($k) ? $k : $key, $depth + 1);
                }
            }
        };

        $walk($message, '', 0);

        foreach ($strings as $s) {
            $cleaned = preg_replace('/^tel:/i', '', $s) ?? $s;
            $phone = self::extractPhoneFromText($cleaned);
            if ($phone !== null) {
                return $phone;
            }
            if (preg_match('/^[1-9][0-9]{8}$/', $s)) {
                return '0'.$s;
            }
        }

        return null;
    }
}
