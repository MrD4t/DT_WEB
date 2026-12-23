<?php

namespace App\Services\Zalo;

use RuntimeException;

class ZaloBotApiException extends RuntimeException
{
    public function __construct(
        string $message,
        public readonly ?int $statusCode = null,
        public readonly ?int $errorCode = null,
    ) {
        parent::__construct($message);
    }

    public function isPollingTimeout(): bool
    {
        return $this->statusCode === 408
            || $this->errorCode === 408
            || (bool) preg_match('/request timeout/i', $this->getMessage());
    }
}
