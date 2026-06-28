<?php

namespace App\Services;

use App\Models\InventoryLog;
use App\Models\Product;
use Illuminate\Support\Facades\Auth;
use Illuminate\Validation\ValidationException;

class InventoryService
{
    public function adjust(
        Product $product,
        int $quantityChange,
        string $movementType,
        ?string $referenceType = null,
        ?int $referenceId = null,
        ?string $note = null
    ): Product {
        $product->refresh();
        $newStock = $product->stock_quantity + $quantityChange;

        if ($newStock < 0) {
            throw ValidationException::withMessages([
                'stock' => "Insufficient stock for {$product->product_name}. Available: {$product->stock_quantity}.",
            ]);
        }

        $product->update(['stock_quantity' => $newStock]);

        InventoryLog::create([
            'product_id' => $product->id,
            'movement_type' => $movementType,
            'quantity_change' => $quantityChange,
            'stock_after' => $newStock,
            'reference_type' => $referenceType,
            'reference_id' => $referenceId,
            'note' => $note,
            'created_by' => Auth::id(),
        ]);

        return $product;
    }
}
