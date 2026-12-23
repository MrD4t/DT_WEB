<?php

namespace App\Services\Zalo;

use Illuminate\Support\Facades\Log;
use Throwable;

class ZaloBotHandler
{
    public function __construct(
        private ZaloOtpStore $store,
        private ZaloBotClient $zalo,
        private ZaloOtpService $otpService,
    ) {}

    public function handleEvent(array $event): void
    {
        if (! ZaloBotClient::isEnabled()) {
            return;
        }

        $message = $event['message'] ?? null;
        if (! is_array($message) || ! empty($message['from']['is_bot'])) {
            return;
        }

        $chatId = isset($message['chat']['id']) ? (string) $message['chat']['id'] : '';
        if ($chatId === '') {
            return;
        }

        $messageId = isset($message['message_id']) ? (string) $message['message_id'] : '';
        if ($messageId !== '' && ! $this->store->markMessageProcessed($messageId)) {
            return;
        }

        $displayName = isset($message['from']['display_name']) ? (string) $message['from']['display_name'] : null;
        $zaloUserId = isset($message['from']['id']) ? (string) $message['from']['id'] : null;
        $chatType = strtoupper((string) ($message['chat']['chat_type'] ?? 'PRIVATE'));
        $isPrivate = $chatType === 'PRIVATE';

        $isFirstContact = $this->store->recordChatInteraction($chatId, $zaloUserId, $displayName, $chatType);

        Log::info('[ZaloBot] Incoming event', [
            'event_name' => $event['event_name'] ?? null,
            'chat_id' => $chatId,
            'chat_type' => $chatType,
            'from_id' => $zaloUserId,
            'display_name' => $displayName,
            'text' => $message['text'] ?? null,
        ]);

        // Nếu payload Zalo có kèm SĐT thì tự lưu luôn
        $payloadPhone = ZaloPhoneNormalizer::extractPayloadPhone($message);
        if ($payloadPhone !== null && ! $this->store->getPhoneLink($payloadPhone)) {
            $this->store->upsertPhoneLink(
                phone: $payloadPhone,
                chatId: $isPrivate ? $chatId : ($zaloUserId ?? $chatId),
                zaloUserId: $zaloUserId,
                displayName: $displayName,
                chatType: 'PRIVATE',
            );
        }

        // Tin không phải văn bản thuần: quét toàn bộ payload tìm SĐT trước khi bỏ qua
        $eventName = isset($event['event_name']) ? (string) $event['event_name'] : '';
        if ($eventName !== '' && $eventName !== 'message.text.received') {
            $phoneInPayload = ZaloPhoneNormalizer::findPhoneInMessage($message);
            if ($phoneInPayload !== null) {
                $linkChatId = $isPrivate ? $chatId : ($zaloUserId ?? $chatId);
                $this->linkPhoneToChat(
                    phone: $phoneInPayload,
                    chatId: $linkChatId,
                    zaloUserId: $zaloUserId,
                    displayName: $displayName,
                    chatType: $linkChatId === $chatId ? $chatType : 'PRIVATE',
                    replyChatId: $chatId,
                );

                return;
            }

            if ($isPrivate && count($this->store->getLinksByChatId($chatId)) === 0) {
                $brand = $this->brandName();
                $this->replySafe(
                    $chatId,
                    "[{$brand}]\nBot đã ghi nhận Zalo của bạn. Vui lòng gõ số điện thoại 10 chữ số của bạn (dạng 09xxxxxxxx) để lưu và nhận mã OTP."
                );
            }

            return;
        }

        $rawText = trim((string) ($message['text'] ?? ''));
        if ($rawText === '') {
            return;
        }

        // Chuẩn hóa tin tag Bot trong nhóm: "@Bot của Đạt nè /id" hoặc "/id@bot.JYgeZupP"
        $text = $rawText;
        if (! str_starts_with($text, '/') && str_starts_with($text, '@')) {
            if (preg_match('/\s+\/[a-z]/i', $text, $m, PREG_OFFSET_CAPTURE)) {
                $text = trim(substr($text, (int) $m[0][1]));
            }
        }
        if (str_starts_with($text, '/')) {
            $text = preg_replace('/^(\/[a-z0-9_]+)@\S+/i', '$1', $text) ?? $text;
        }

        $lower = mb_strtolower($text, 'UTF-8');
        $isAdmin = $this->isAdmin($chatId, $zaloUserId);

        // 0. Phân cấp /help và /start theo quyền
        if ($lower === '/help' || $lower === '/start') {
            $this->replySafe($chatId, $isAdmin ? $this->buildAdminHelpMessage($chatId) : $this->buildUserHelpMessage());

            return;
        }

        // 0.2 Cho phép cả người dùng lẫn Admin xem Chat ID của chính mình qua /id hoặc /chatid
        if (! $isAdmin && in_array($lower, ['/id', '/chatid'], true)) {
            $this->replyUserInfo($chatId);

            return;
        }

        // 0.5 Cho phép user dùng /dangky <SĐT>, /dk <SĐT>, /register <SĐT>, /sdt <SĐT> để đăng ký SĐT
        if (preg_match('/^\/(?:dangky|dk|register|sdt)(?:\s+(.*))?$/iu', $text, $regMatch)) {
            $regPhone = ZaloPhoneNormalizer::extractPhoneFromText((string) ($regMatch[1] ?? ''));
            if ($regPhone !== null) {
                $linkChatId = $isPrivate ? $chatId : ($zaloUserId ?? $chatId);
                $this->linkPhoneToChat(
                    phone: $regPhone,
                    chatId: $linkChatId,
                    zaloUserId: $zaloUserId,
                    displayName: $displayName,
                    chatType: $linkChatId === $chatId ? $chatType : 'PRIVATE',
                    replyChatId: $chatId,
                );
            } else {
                $this->replySafe(
                    $chatId,
                    "[{$this->brandName}]\nSố điện thoại không hợp lệ. Bạn chỉ cần nhắn thẳng 10 chữ số điện thoại (dạng 09xxxxxxxx) là Bot sẽ tự lưu."
                );
            }

            return;
        }

        // 1. Lệnh quản trị "/" — chỉ ADMIN_CHAT_IDS được phép dùng (cả chat riêng & nhóm)
        if (str_starts_with($text, '/')) {
            if (! $isAdmin) {
                if ($isPrivate) {
                    $brand = $this->brandName();
                    $this->replySafe(
                        $chatId,
                        "[{$brand}]\nLệnh này chỉ dành cho quản trị viên. Gõ /help để xem hướng dẫn dành cho khách hàng."
                    );
                }

                return;
            }

            $this->handleAdminCommand($text, $lower, $chatId, $chatType, $zaloUserId, $displayName);

            return;
        }

        // 2. Từ khóa tự nhiên dành cho Người dùng
        if (in_array($lower, ['help', 'huongdan', 'hướng dẫn', 'xin chào', 'hi', 'hello'], true)) {
            $this->replySafe($chatId, $isAdmin ? $this->buildAdminHelpMessage($chatId) : $this->buildUserHelpMessage());

            return;
        }

        if (in_array($lower, ['id', 'chatid', 'chat id', 'kiemtra', 'kiểm tra', 'sdt', 'sđt'], true)) {
            $this->replyUserInfo($chatId);

            return;
        }

        if (in_array($lower, ['hotro', 'hỗ trợ', 'lienhe', 'liên hệ', 'cskh'], true)) {
            $hotline = (string) config('store.hotline', '0833 41 6868');
            $email = (string) config('store.email', 'cskh@dtfood.vn');
            $address = (string) config('store.address', 'Nhà máy Yến sào Duy Trang, TP. Nha Trang, Khánh Hòa');
            $this->replySafe($chatId, implode("\n", [
                "[{$this->brandName()} — HỖ TRỢ KHÁCH HÀNG]",
                "- Hotline / Zalo CSKH: {$hotline}",
                "- Email: {$email}",
                "- Địa chỉ: {$address}",
            ]));

            return;
        }

        if (
            $lower === 'huy' || $lower === 'hủy'
            || str_starts_with($lower, 'huy ') || str_starts_with($lower, 'hủy ')
        ) {
            $arg = trim((string) preg_replace('/^(?:huy|hủy)\s*/iu', '', $text));
            if ($arg !== '') {
                $targetPhone = ZaloPhoneNormalizer::normalizeChatPhone($arg);
                if ($targetPhone === null) {
                    $this->replySafe(
                        $chatId,
                        'Số điện thoại cần hủy không hợp lệ. Nhắn "hủy 0908111222" hoặc nhắn "hủy" để gỡ tất cả SĐT của bạn.'
                    );

                    return;
                }
                $removed = $this->store->unlinkPhoneForChat($chatId, $targetPhone);
                $this->replySafe(
                    $chatId,
                    $removed > 0
                        ? "Đã hủy liên kết nhận OTP cho số điện thoại {$targetPhone}."
                        : "Số điện thoại {$targetPhone} không thuộc tài khoản Zalo này."
                );

                return;
            }

            $removedAll = $this->store->unlinkPhoneForChat($chatId);
            $this->replySafe(
                $chatId,
                $removedAll > 0
                    ? "Đã hủy liên kết {$removedAll} số điện thoại khỏi tài khoản Zalo của bạn."
                    : 'Tài khoản Zalo của bạn hiện chưa liên kết số điện thoại nào.'
            );

            return;
        }

        // 3. Tự động trích xuất SĐT từ câu chat bất kỳ (nếu nhắn trong nhóm -> gắn vào Zalo riêng của người gửi)
        $candidatePhone = ZaloPhoneNormalizer::extractPhoneFromText($text);
        if ($candidatePhone !== null) {
            $linkChatId = $isPrivate ? $chatId : ($zaloUserId ?? $chatId);
            $this->linkPhoneToChat(
                phone: $candidatePhone,
                chatId: $linkChatId,
                zaloUserId: $zaloUserId,
                displayName: $displayName,
                chatType: $linkChatId === $chatId ? $chatType : 'PRIVATE',
                replyChatId: $chatId,
            );

            return;
        }

        // 4. Người dùng gõ nhầm mã OTP 6 chữ số vào Zalo thay vì nhập trên web
        if ($isPrivate && preg_match('/^[0-9]{6}$/', $text)) {
            $this->replySafe(
                $chatId,
                "[{$this->brandName()}]\nVui lòng nhập mã OTP 6 chữ số này vào ô \"Mã OTP\" trên trang Đăng nhập của website Siêu thị DT để hoàn tất đăng nhập."
            );

            return;
        }

        // 5. Tin nhắn khác trong chat riêng
        if ($isPrivate) {
            $alreadyLinked = count($this->store->getLinksByChatId($chatId)) > 0;
            if ($alreadyLinked) {
                $this->replySafe($chatId, implode("\n", [
                    "[{$this->brandName()}]",
                    'Zalo của bạn đã liên kết số điện thoại nhận OTP. Gõ "kiểm tra" để xem lại hoặc "hỗ trợ" để liên hệ CSKH.',
                ]));
            } else {
                $greeting = $isFirstContact
                    ? 'Xin chào '.($displayName ?? 'bạn')."! Bot đã ghi nhận Zalo của bạn (Chat ID: {$chatId})."
                    : '';
                $this->replySafe($chatId, implode("\n", array_filter([
                    "[{$this->brandName()}]",
                    $greeting,
                    'Để nhận mã OTP đăng nhập website, bạn chỉ cần gõ số điện thoại 10 chữ số của mình vào đây (dạng 09xxxxxxxx) — Bot sẽ lưu lại, từ lần sau không cần nhắn nữa.',
                ])));
            }
        }
    }

    private function handleAdminCommand(
        string $text,
        string $lower,
        string $chatId,
        string $chatType,
        ?string $zaloUserId,
        ?string $displayName,
    ): void {
        $brand = $this->brandName();

        if (in_array($lower, ['/clearall', '/xoadata', '/resetdata'], true)) {
            $deleted = $this->store->clearAllData();
            Log::info('[ZaloBot][ADMIN] Đã xóa toàn bộ dữ liệu', ['chat_id' => $chatId, 'deleted' => $deleted]);
            $this->replySafe($chatId, implode("\n", [
                "[{$brand} — ADMIN]",
                'Đã xóa toàn bộ dữ liệu thành công:',
                "- SĐT liên kết: {$deleted['phoneLinks']}",
                "- Phiên OTP: {$deleted['otpChallenges']}",
                "- Log gửi OTP: {$deleted['otpSendLogs']}",
                "- Lịch sử chat: {$deleted['zaloChats']}",
            ]));

            return;
        }

        if (in_array($lower, ['/ds', '/list'], true)) {
            $links = $this->store->getAllPhoneLinks();
            $lines = count($links) > 0
                ? array_map(fn (object $l): string => $this->formatPhoneLinkLine($l), $links)
                : ['(Chưa có số điện thoại nào đăng ký)'];
            $this->replySafe($chatId, implode("\n", [
                "[{$brand} — ADMIN] Danh sách SĐT (".count($links).'):',
                ...$lines,
            ]));

            return;
        }

        if (in_array($lower, ['/chats', '/nhom', '/chatids'], true)) {
            $chats = $this->store->getAllChats();
            $lines = count($chats) > 0
                ? array_map(
                    fn (object $c): string => "- {$c->chat_id} [".($c->chat_type ?? 'PRIVATE').'] ('.($c->display_name ?? $c->zalo_user_id ?? 'N/A').')',
                    $chats
                )
                : ['(Chưa có cuộc trò chuyện nào được ghi nhận)'];
            $this->replySafe($chatId, implode("\n", [
                "[{$brand} — ADMIN] Danh sách Chat ID gần đây (".count($chats).'):',
                ...$lines,
            ]));

            return;
        }

        if (in_array($lower, ['/id', '/chatid', '/info', '/kiemtra'], true)) {
            $links = $this->store->getLinksByChatId($chatId);
            $phoneList = count($links) > 0
                ? implode("\n", array_map(
                    fn (object $l): string => "- {$l->phone}".($l->note ? " ({$l->note})" : ''),
                    $links
                ))
                : '(Chưa có số điện thoại nào gắn với Chat ID này)';
            $label = $chatType === 'GROUP' ? 'nhóm này' : 'cuộc trò chuyện này';
            $this->replySafe($chatId, implode("\n", array_filter([
                "[{$brand} — ADMIN]",
                "Chat ID {$label}: {$chatId}",
                "Loại: {$chatType}",
                $zaloUserId ? "User ID người gửi: {$zaloUserId}" : '',
                'Số điện thoại đang nhận OTP tại đây:',
                $phoneList,
            ])));

            return;
        }

        if (in_array($lower, ['/stats', '/thongke'], true)) {
            $stats = $this->store->getStats();
            $fallback = trim((string) config('services.zalo_bot.default_test_chat_id', '')) ?: '(Tắt)';
            $mode = strtoupper((string) config('services.zalo_bot.mode', 'polling'));
            $this->replySafe($chatId, implode("\n", [
                "[{$brand} — THỐNG KÊ ADMIN]",
                "- Tổng SĐT đã liên kết: {$stats['phoneLinks']}",
                "- Tổng tài khoản/nhóm từng chat: {$stats['zaloChats']}",
                "- Phiên OTP đang còn hiệu lực: {$stats['activeOtps']}",
                "- Lượt gửi OTP trong 24h qua: {$stats['sendsLast24h']}",
                "- Chế độ Bot: {$mode}",
                "- Fallback Chat ID: {$fallback}",
            ]));

            return;
        }

        if (str_starts_with($lower, '/tim ') || str_starts_with($lower, '/find ')) {
            $keyword = trim((string) preg_replace('/^\/(?:tim|find)\s+/i', '', $text));
            if ($keyword === '') {
                $this->replySafe($chatId, '[ADMIN] Cú pháp: /tim <SĐT hoặc tên Zalo>');

                return;
            }
            $results = $this->store->searchPhoneLinks($keyword);
            if (count($results) === 0) {
                $this->replySafe($chatId, "[ADMIN] Không tìm thấy kết quả nào cho \"{$keyword}\".");

                return;
            }
            $lines = array_map(fn (object $l): string => $this->formatPhoneLinkLine($l), $results);
            $this->replySafe($chatId, implode("\n", [
                "[ADMIN] Kết quả tìm kiếm \"{$keyword}\" (".count($results).'):',
                ...$lines,
            ]));

            return;
        }

        if (
            $lower === '/huy' || str_starts_with($lower, '/huy ')
            || $lower === '/unlink' || str_starts_with($lower, '/unlink ')
        ) {
            $arg = trim((string) preg_replace('/^\/(?:huy|unlink)\s*/i', '', $text));
            if ($arg !== '') {
                $targetPhone = ZaloPhoneNormalizer::normalizeChatPhone($arg);
                if ($targetPhone === null) {
                    $this->replySafe($chatId, 'Số điện thoại cần hủy không hợp lệ. Cú pháp: /huy 0908111222 hoặc /huy để hủy SĐT của bạn.');

                    return;
                }
                $removed = $this->store->unlinkPhoneByNumber($targetPhone);
                $this->replySafe(
                    $chatId,
                    $removed > 0
                        ? "[ADMIN] Đã hủy liên kết nhận OTP cho số điện thoại {$targetPhone}."
                        : "[ADMIN] Không tìm thấy số điện thoại {$targetPhone} trong danh sách liên kết."
                );

                return;
            }

            $removedAll = $this->store->unlinkPhoneForChat($chatId);
            $this->replySafe(
                $chatId,
                $removedAll > 0
                    ? "[ADMIN] Đã hủy liên kết {$removedAll} số điện thoại khỏi Chat ID này."
                    : '[ADMIN] Chat ID này hiện chưa liên kết số điện thoại nào.'
            );

            return;
        }

        if (
            $lower === '/gan' || str_starts_with($lower, '/gan ')
            || $lower === '/themsdt' || str_starts_with($lower, '/themsdt ')
            || $lower === '/add' || str_starts_with($lower, '/add ')
            || $lower === '/link' || str_starts_with($lower, '/link ')
        ) {
            $parts = preg_split('/\s+/', trim($text)) ?: [];
            $phone = ZaloPhoneNormalizer::normalizeChatPhone($parts[1] ?? '');
            if ($phone === null) {
                $this->replySafe($chatId, implode("\n", [
                    '[ADMIN] Cú pháp thêm/gán SĐT:',
                    '- Gõ trong nhóm/chat hiện tại: /themsdt 0908111222',
                    '- Gõ kèm ghi chú nhóm hiện tại: /themsdt 0908111222 nhom Nhóm CSKH',
                    '- Gõ chỉ định Chat ID cụ thể: /themsdt 0908111222 <chat_id> [ghi chú]',
                ]));

                return;
            }

            $secondArg = $parts[2] ?? '';
            $secondLower = mb_strtolower($secondArg, 'UTF-8');
            $useCurrentChat = $secondArg === '' || in_array($secondLower, ['here', 'nhom', 'nhóm'], true);
            $targetChatId = $useCurrentChat ? $chatId : $secondArg;
            $note = trim(implode(' ', array_slice($parts, 3)));
            if ($note === '' && $useCurrentChat && $chatType === 'GROUP') {
                $note = 'Nhóm Zalo';
            }
            $noteVal = $note !== '' ? $note : null;
            $targetChatType = $useCurrentChat
                ? $chatType
                : ($noteVal !== null && preg_match('/nh[oó]m|group/iu', $noteVal) ? 'GROUP' : null);

            $this->store->upsertPhoneLink(
                phone: $phone,
                chatId: $targetChatId,
                displayName: 'Gán bởi Admin ('.($displayName ?? $zaloUserId ?? $chatId).')',
                chatType: $targetChatType,
                note: $noteVal,
            );
            $this->replySafe($chatId, implode("\n", array_filter([
                '[ADMIN] Đã thêm/gán thành công:',
                "- SĐT: {$phone}",
                "- Chat ID: {$targetChatId}".($targetChatType ? " [{$targetChatType}]" : ''),
                $noteVal ? "- Ghi chú: {$noteVal}" : '',
            ])));

            return;
        }

        if (str_starts_with($lower, '/testotp ')) {
            $rawPhone = trim((string) preg_replace('/^\/testotp\s+/i', '', $text));
            $phone = ZaloPhoneNormalizer::normalizeChatPhone($rawPhone);
            if ($phone === null) {
                $this->replySafe($chatId, '[ADMIN] Cú pháp: /testotp <SĐT 10 số>');

                return;
            }
            try {
                $res = $this->otpService->send($phone);
                $mode = $res['usedFallbackChat'] ? 'FALLBACK_DEFAULT' : 'LINKED_ZALO';
                $this->replySafe($chatId, "[ADMIN] Đã gửi OTP thử cho {$phone} ({$mode}).");
            } catch (Throwable $e) {
                $this->replySafe($chatId, "[ADMIN] Gửi OTP thử thất bại cho {$phone}: {$e->getMessage()}");
            }

            return;
        }

        $this->replySafe($chatId, '[ADMIN] Lệnh không hợp lệ. Gõ /help để xem danh sách lệnh quản trị.');
    }

    private function linkPhoneToChat(
        string $phone,
        string $chatId,
        ?string $zaloUserId,
        ?string $displayName,
        string $chatType,
        ?string $replyChatId = null,
    ): void {
        $replyTo = $replyChatId ?? $chatId;
        $existing = $this->store->getPhoneLink($phone);
        $allowReassign = (bool) config('services.zalo_bot.allow_phone_reassign', false);

        if ($existing && (string) $existing->chat_id === $chatId) {
            $this->store->upsertPhoneLink($phone, $chatId, $zaloUserId, $displayName, $chatType);
            $this->replySafe($replyTo, implode("\n", [
                "[{$this->brandName()}]",
                "Số điện thoại {$phone} đã được liên kết với Zalo của bạn.",
                'Bạn có thể quay lại trang Đăng nhập trên website và nhấn "Nhận mã" để nhận OTP.',
            ]));

            return;
        }

        if ($existing && (string) $existing->chat_id !== $chatId && ! $allowReassign) {
            $this->replySafe($replyTo, implode("\n", [
                "[{$this->brandName()}]",
                "Số điện thoại {$phone} hiện đã được liên kết với một tài khoản Zalo khác.",
                'Để đổi sang Zalo mới, vui lòng dùng tài khoản Zalo cũ nhắn "hủy" trước hoặc liên hệ Admin.',
            ]));

            return;
        }

        $this->store->upsertPhoneLink($phone, $chatId, $zaloUserId, $displayName, $chatType);
        $this->replySafe($replyTo, implode("\n", [
            "[{$this->brandName()}]",
            "Đăng ký thành công! Đã lưu số điện thoại {$phone} cho tài khoản Zalo này.",
            'Bây giờ bạn hãy quay lại website Siêu thị DT, nhập số điện thoại và nhấn "Nhận mã" để nhận mã OTP.',
        ]));
    }

    private function isAdmin(string $chatId, ?string $zaloUserId): bool
    {
        $admins = (array) config('services.zalo_bot.admin_chat_ids', []);

        return in_array($chatId, $admins, true)
            || ($zaloUserId !== null && in_array($zaloUserId, $admins, true));
    }

    private function brandName(): string
    {
        return (string) config('services.zalo_bot.brand_name', 'Siêu thị DT — DT FOOD');
    }

    private function formatPhoneLinkLine(object $link): string
    {
        $typeTag = ! empty($link->chat_type) ? " [{$link->chat_type}]" : '';
        $extra = implode(' — ', array_filter([$link->note ?? null, $link->display_name ?? null]));

        return "- {$link->phone} -> {$link->chat_id}{$typeTag}".($extra !== '' ? " ({$extra})" : '');
    }

    private function replyUserInfo(string $chatId): void
    {
        $links = $this->store->getLinksByChatId($chatId);
        $phoneList = count($links) > 0
            ? implode("\n", array_map(fn (object $l): string => "- {$l->phone}", $links))
            : '(Chưa có số điện thoại nào được liên kết)';
        $this->replySafe($chatId, implode("\n", [
            "[{$this->brandName()}]",
            "Chat ID của bạn: {$chatId}",
            'Số điện thoại đang liên kết nhận OTP với Zalo của bạn:',
            $phoneList,
        ]));
    }

    private function buildUserHelpMessage(): string
    {
        $botName = (string) config('services.zalo_bot.bot_display_name', 'Bot OTP Siêu thị DT');

        return implode("\n", [
            "Xin chào! Đây là {$botName} ({$this->brandName()}).",
            '',
            'Hướng dẫn nhận mã OTP:',
            '1. Nhắn trực tiếp số điện thoại 10 số của bạn vào đây (dạng 09xxxxxxxx).',
            '2. Quay lại trang Đăng nhập của website Siêu thị DT, nhập SĐT và nhấn "Nhận mã".',
            '3. Nhập mã OTP 6 chữ số Bot gửi qua Zalo lên website để đăng nhập.',
            '',
            'Tiện ích dành cho bạn:',
            '- /id hoặc id : Xem Chat ID và SĐT đang liên kết của bạn',
            '- kiểm tra : Xem Chat ID và SĐT đang liên kết với Zalo của bạn',
            '- hủy hoặc hủy <SĐT> : Tự gỡ liên kết SĐT của bạn',
            '- hỗ trợ : Xem Hotline & CSKH Siêu thị DT',
            '- /help : Xem lại hướng dẫn này',
        ]);
    }

    private function buildAdminHelpMessage(string $chatId): string
    {
        return implode("\n", [
            "[{$this->brandName()} — BẢNG LỆNH QUẢN TRỊ (ADMIN)]",
            '- /id (/chatid) : Lấy Chat ID của chat hiện tại hoặc nhóm hiện tại',
            '- /chats (/nhom) : Xem danh sách tất cả Chat ID cá nhân & nhóm đã gặp',
            '- /themsdt <SĐT> [chat_id|nhom] [ghi chú] : Thêm/gán SĐT vào cá nhân hoặc nhóm',
            '- /ds (/list) : Xem tất cả SĐT đang liên kết',
            '- /tim <SĐT/tên/ghi chú> : Tìm kiếm SĐT, tên Zalo hoặc tên nhóm',
            '- /huy <SĐT> : Hủy liên kết 1 SĐT bất kỳ (hoặc /huy để hủy của bạn)',
            '- /testotp <SĐT> : Gửi thử mã OTP cho 1 SĐT ngay từ Zalo',
            '- /stats (/thongke) : Thống kê hệ thống & lượt gửi OTP 24h',
            '- /xoadata (/clearall) : Xóa sạch toàn bộ dữ liệu Zalo Bot OTP',
            '- /help : Xem lại bảng lệnh quản trị',
            '',
            'Tiện ích người dùng (không cần dấu /): kiểm tra, hủy, hỗ trợ',
            "(Chat ID hiện tại: {$chatId})",
        ]);
    }

    private function replySafe(string $chatId, string $text): void
    {
        try {
            $this->zalo->sendMessage($chatId, $text);
        } catch (Throwable $e) {
            Log::warning('[ZaloBot] Không gửi được tin phản hồi', [
                'chat_id' => $chatId,
                'error' => $e->getMessage(),
            ]);
        }
    }
}
