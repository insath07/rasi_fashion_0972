<?php

namespace App\Services;

use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Product;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class OrderService
{
    public const STOCK_STATUSES = ['Confirmed', 'Packed', 'Delivered'];

    public function __construct(private readonly InventoryService $inventory)
    {
    }

    public function create(array $data, array $items): Order
    {
        return DB::transaction(function () use ($data, $items) {
            [$cleanItems, $total] = $this->prepareItems($items);

            $order = Order::create([
                ...$this->orderPayload($data, $total),
                'created_by' => Auth::id(),
                'stock_reduced' => false,
            ]);

            $this->storeItems($order, $cleanItems);
            $this->applyStockIfNeeded($order->fresh('items.product'));

            return $order->fresh(['customer', 'items.product']);
        });
    }

    public function update(Order $order, array $data, array $items): Order
    {
        return DB::transaction(function () use ($order, $data, $items) {
            if ($order->stock_reduced) {
                $this->restoreStock($order->load('items.product'));
            }

            [$cleanItems, $total] = $this->prepareItems($items);

            $order->items()->delete();
            $order->update([
                ...$this->orderPayload($data, $total),
                'stock_reduced' => false,
            ]);
            $this->storeItems($order, $cleanItems);
            $this->applyStockIfNeeded($order->fresh('items.product'));

            return $order->fresh(['customer', 'items.product']);
        });
    }

    public function syncPaymentStatus(Order $order): void
    {
        $paid = (float) $order->payments()->sum('amount');
        $status = 'Unpaid';

        if ($paid > 0 && $paid + 0.001 < (float) $order->grand_total) {
            $status = 'Partially Paid';
        }

        if ($paid > 0 && $paid + 0.001 >= (float) $order->grand_total) {
            $status = 'Paid';
        }

        $order->update(['payment_status' => $status]);
    }

    private function orderPayload(array $data, float $total): array
    {
        $discount = (float) ($data['discount'] ?? 0);
        $delivery = (float) ($data['delivery_charge'] ?? 0);

        return [
            'customer_id' => $data['customer_id'],
            'order_date' => $data['order_date'],
            'total_amount' => $total,
            'discount' => $discount,
            'delivery_charge' => $delivery,
            'grand_total' => max(0, $total - $discount + $delivery),
            'order_status' => $data['order_status'],
            'payment_status' => $data['payment_status'] ?? 'Unpaid',
            'payment_method' => $data['payment_method'] ?? null,
            'notes' => $data['notes'] ?? null,
        ];
    }

    private function prepareItems(array $items): array
    {
        $clean = [];
        $total = 0;

        foreach ($items as $item) {
            if (empty($item['product_id']) || empty($item['quantity'])) {
                continue;
            }

            $product = Product::query()->findOrFail((int) $item['product_id']);
            $quantity = max(1, (int) $item['quantity']);
            $price = array_key_exists('price', $item) && $item['price'] !== null && $item['price'] !== ''
                ? (float) $item['price']
                : (float) $product->price;
            $subtotal = $price * $quantity;

            $clean[] = [
                'product' => $product,
                'product_id' => $product->id,
                'quantity' => $quantity,
                'price' => $price,
                'subtotal' => $subtotal,
            ];

            $total += $subtotal;
        }

        if (!$clean) {
            throw ValidationException::withMessages(['items' => 'Please add at least one product to the order.']);
        }

        return [$clean, $total];
    }

    private function storeItems(Order $order, array $items): void
    {
        foreach ($items as $item) {
            OrderItem::create([
                'order_id' => $order->id,
                'product_id' => $item['product_id'],
                'quantity' => $item['quantity'],
                'price' => $item['price'],
                'subtotal' => $item['subtotal'],
            ]);
        }
    }

    private function applyStockIfNeeded(Order $order): void
    {
        if (!in_array($order->order_status, self::STOCK_STATUSES, true)) {
            return;
        }

        foreach ($order->items as $item) {
            $this->inventory->adjust(
                $item->product,
                -1 * $item->quantity,
                'sale',
                'order',
                $order->id,
                'Order #' . $order->id . ' confirmed stock reduction.'
            );
        }

        $order->update(['stock_reduced' => true]);
    }

    private function restoreStock(Order $order): void
    {
        foreach ($order->items as $item) {
            $this->inventory->adjust(
                $item->product,
                $item->quantity,
                'return',
                'order',
                $order->id,
                'Order #' . $order->id . ' stock restored before edit.'
            );
        }
    }
}
