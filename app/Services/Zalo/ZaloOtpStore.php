<?php

namespace App\Services\Zalo;

use Illuminate\Database\ConnectionInterface;
use Illuminate\Support\Facades\DB;

class ZaloOtpStore
{
    public const CONNECTION = 'zalo_bot';

    private function db(): ConnectionInterface
    {
        return DB::connection(self::CONNECTION);
    }

    public function recordChatInteraction(
        string $chatId,
        ?string $zaloUserId = null,
        ?string $displayName = null,
        ?string $chatType = null,
        ?int $now = null,
    ): bool {
        $now ??= time();
        $existing = $this->db()->table('zalo_chats')->where('chat_id', $chatId)->first();

        if ($existing) {
            $this->db()->table('zalo_chats')->where('chat_id', $chatId)->update([
                'zalo_user_id' => $zaloUserId ?? $existing->zalo_user_id,
                'display_name' => $displayName ?? $existing->display_name,
                'chat_type' => $chatType ?? $existing->chat_type,
                'last_seen_at' => $now,
            ]);

            return false;
        }

        $this->db()->table('zalo_chats')->insert([
            'chat_id' => $chatId,
            'zalo_user_id' => $zaloUserId,
            'display_name' => $displayName,
            'chat_type' => $chatType,
            'first_seen_at' => $now,
            'last_seen_at' => $now,
        ]);

        return true;
    }

    /** @return array<int, object> */
    public function getAllChats(): array
    {
        return $this->db()->table('zalo_chats')
            ->orderByDesc('last_seen_at')
            ->limit(30)
            ->get()
            ->all();
    }

    public function getPhoneLink(string $phone): ?object
    {
        return $this->db()->table('zalo_phone_links')->where('phone', $phone)->first();
    }

    /** @return array<int, object> */
    public function getLinksByChatId(string $chatId): array
    {
        return $this->db()->table('zalo_phone_links')
            ->where('chat_id', $chatId)
            ->orderByDesc('updated_at')
            ->get()
            ->all();
    }

    /** @return array<int, object> */
    public function getAllPhoneLinks(): array
    {
        return $this->db()->table('zalo_phone_links')
            ->orderByDesc('updated_at')
            ->get()
            ->all();
    }

    /** @return array<int, object> */
    public function searchPhoneLinks(string $keyword): array
    {
        $pattern = '%'.trim($keyword).'%';

        return $this->db()->table('zalo_phone_links')
            ->where(function ($q) use ($pattern): void {
                $q->where('phone', 'like', $pattern)
                    ->orWhere('chat_id', 'like', $pattern)
                    ->orWhere('display_name', 'like', $pattern)
                    ->orWhere('note', 'like', $pattern);
            })
            ->orderByDesc('updated_at')
            ->limit(20)
            ->get()
            ->all();
    }

    public function upsertPhoneLink(
        string $phone,
        string $chatId,
        ?string $zaloUserId = null,
        ?string $displayName = null,
        ?string $chatType = null,
        ?string $note = null,
        ?int $now = null,
    ): void {
        $now ??= time();
        $existing = $this->getPhoneLink($phone);

        if ($existing) {
            $this->db()->table('zalo_phone_links')->where('phone', $phone)->update([
                'chat_id' => $chatId,
                'zalo_user_id' => $zaloUserId,
                'display_name' => $displayName,
                'chat_type' => $chatType ?? $existing->chat_type,
                'note' => $note ?? $existing->note,
                'updated_at' => $now,
            ]);

            return;
        }

        $this->db()->table('zalo_phone_links')->insert([
            'phone' => $phone,
            'chat_id' => $chatId,
            'zalo_user_id' => $zaloUserId,
            'display_name' => $displayName,
            'chat_type' => $chatType,
            'note' => $note,
            'linked_at' => $now,
            'updated_at' => $now,
        ]);
    }

    public function unlinkPhoneForChat(string $chatId, ?string $phone = null): int
    {
        $query = $this->db()->table('zalo_phone_links')->where('chat_id', $chatId);
        if ($phone !== null) {
            $query->where('phone', $phone);
        }

        return $query->delete();
    }

    public function unlinkPhoneByNumber(string $phone): int
    {
        return $this->db()->table('zalo_phone_links')->where('phone', $phone)->delete();
    }

    public function getLastSendTimestamp(string $phone): ?int
    {
        $sentAt = $this->db()->table('zalo_otp_send_logs')
            ->where('phone', $phone)
            ->orderByDesc('sent_at')
            ->value('sent_at');

        return $sentAt !== null ? (int) $sentAt : null;
    }

    public function countRecentSends(string $phone, int $sinceUnix): int
    {
        return (int) $this->db()->table('zalo_otp_send_logs')
            ->where('phone', $phone)
            ->where('sent_at', '>=', $sinceUnix)
            ->count();
    }

    public function saveChallengeAndLogSend(
        string $phone,
        string $otpHmac,
        string $chatId,
        int $now,
        int $expiresAt,
    ): void {
        $this->db()->transaction(function () use ($phone, $otpHmac, $chatId, $now, $expiresAt): void {
            $this->db()->table('zalo_otp_challenges')->upsert([[
                'phone' => $phone,
                'otp_hmac' => $otpHmac,
                'chat_id' => $chatId,
                'created_at' => $now,
                'expires_at' => $expiresAt,
                'attempts' => 0,
                'verified_at' => null,
            ]], ['phone'], ['otp_hmac', 'chat_id', 'created_at', 'expires_at', 'attempts', 'verified_at']);

            $this->db()->table('zalo_otp_send_logs')->insert([
                'phone' => $phone,
                'sent_at' => $now,
            ]);

            $this->db()->table('zalo_otp_send_logs')->where('sent_at', '<', $now - 86400)->delete();
        });
    }

    public function deleteChallenge(string $phone): void
    {
        $this->db()->table('zalo_otp_challenges')->where('phone', $phone)->delete();
    }

    public function getChallenge(string $phone): ?object
    {
        return $this->db()->table('zalo_otp_challenges')->where('phone', $phone)->first();
    }

    public function incrementChallengeAttempt(string $phone): void
    {
        $this->db()->table('zalo_otp_challenges')->where('phone', $phone)->increment('attempts');
    }

    public function markChallengeVerified(string $phone, int $now): bool
    {
        return $this->db()->table('zalo_otp_challenges')
            ->where('phone', $phone)
            ->whereNull('verified_at')
            ->where('expires_at', '>', $now)
            ->update(['verified_at' => $now]) > 0;
    }

    public function markMessageProcessed(string $messageId, ?int $now = null): bool
    {
        $now ??= time();
        $inserted = $this->db()->table('zalo_processed_messages')->insertOrIgnore([
            'message_id' => $messageId,
            'processed_at' => $now,
        ]);

        if ($inserted > 0) {
            $this->db()->table('zalo_processed_messages')->where('processed_at', '<', $now - 86400)->delete();

            return true;
        }

        return false;
    }

    /** @return array{phoneLinks:int, zaloChats:int, activeOtps:int, sendsLast24h:int} */
    public function getStats(?int $now = null): array
    {
        $now ??= time();

        return [
            'phoneLinks' => (int) $this->db()->table('zalo_phone_links')->count(),
            'zaloChats' => (int) $this->db()->table('zalo_chats')->count(),
            'activeOtps' => (int) $this->db()->table('zalo_otp_challenges')
                ->whereNull('verified_at')
                ->where('expires_at', '>', $now)
                ->count(),
            'sendsLast24h' => (int) $this->db()->table('zalo_otp_send_logs')
                ->where('sent_at', '>=', $now - 86400)
                ->count(),
        ];
    }

    /** @return array{phoneLinks:int, otpChallenges:int, otpSendLogs:int, zaloChats:int} */
    public function clearAllData(): array
    {
        return $this->db()->transaction(function (): array {
            $phoneLinks = $this->db()->table('zalo_phone_links')->delete();
            $otpChallenges = $this->db()->table('zalo_otp_challenges')->delete();
            $otpSendLogs = $this->db()->table('zalo_otp_send_logs')->delete();
            $this->db()->table('zalo_processed_messages')->delete();
            $zaloChats = $this->db()->table('zalo_chats')->delete();

            return [
                'phoneLinks' => $phoneLinks,
                'otpChallenges' => $otpChallenges,
                'otpSendLogs' => $otpSendLogs,
                'zaloChats' => $zaloChats,
            ];
        });
    }
}
