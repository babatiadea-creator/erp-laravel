<?php

namespace App\Exceptions;

use Exception;

class InsufficientStockException extends Exception
{
    protected $materialId;
    protected $requestedQty;
    protected $availableQty;

    /**
     * Create a new exception instance
     *
     * @param int $materialId
     * @param float $requestedQty
     * @param float $availableQty
     * @return void
     */
    public function __construct(int $materialId, float $requestedQty, float $availableQty)
    {
        $this->materialId = $materialId;
        $this->requestedQty = $requestedQty;
        $this->availableQty = $availableQty;

        $message = "Stock tidak cukup. Diminta: {$requestedQty}, Tersedia: {$availableQty}";

        parent::__construct($message, 422);
    }

    /**
     * Get material ID
     *
     * @return int
     */
    public function getMaterialId(): int
    {
        return $this->materialId;
    }

    /**
     * Get requested quantity
     *
     * @return float
     */
    public function getRequestedQty(): float
    {
        return $this->requestedQty;
    }

    /**
     * Get available quantity
     *
     * @return float
     */
    public function getAvailableQty(): float
    {
        return $this->availableQty;
    }
}
