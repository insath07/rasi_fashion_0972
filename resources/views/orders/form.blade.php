@extends('layouts.app')

@section('title', $order->exists ? 'Edit Order' : 'New Order')

@section('content')
    @php
        use App\Support\Erp;
        $existingItems = old('items.product_id') ? collect(old('items.product_id'))->map(function ($productId, $index) {
            return ['product_id' => $productId, 'quantity' => old("items.quantity.$index"), 'price' => old("items.price.$index")];
        }) : ($order->exists ? $order->items->map(fn($item) => ['product_id' => $item->product_id, 'quantity' => $item->quantity, 'price' => $item->price]) : collect([['product_id' => '', 'quantity' => 1, 'price' => '']]));
    @endphp

    <div class="page-head">
        <div>
            <h2>{{ $order->exists ? 'Edit order #' . $order->id : 'Create customer order' }}</h2>
            <p>Totals are calculated automatically. Confirmed, packed, and delivered orders reduce stock.</p>
        </div>
        <a class="btn ghost" href="{{ route('orders.index') }}"><i class="ri-arrow-left-line"></i> Orders</a>
    </div>

    <form method="POST" action="{{ $order->exists ? route('orders.update', $order) : route('orders.store') }}" class="grid">
        @csrf
        @if($order->exists)
            @method('PUT')
        @endif

        <div class="form-panel">
            <div class="form-grid">
                <div class="field">
                    <label>Customer</label>
                    <select class="select" name="customer_id" required>
                        <option value="">Select customer</option>
                        @foreach($customers as $customer)
                            <option value="{{ $customer->id }}" @selected(old('customer_id', $order->customer_id) == $customer->id)>{{ $customer->customer_name }} - {{ $customer->phone }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="field"><label>Order date</label><input class="input" type="date" name="order_date" value="{{ old('order_date', $order->order_date?->format('Y-m-d') ?? now()->toDateString()) }}" required></div>
                <div class="field">
                    <label>Order status</label>
                    <select class="select" name="order_status" required>
                        @foreach($statuses as $status)
                            <option @selected(old('order_status', $order->order_status ?: 'Pending') === $status)>{{ $status }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="field">
                    <label>Payment status</label>
                    <select class="select" name="payment_status" required>
                        @foreach($paymentStatuses as $status)
                            <option @selected(old('payment_status', $order->payment_status ?: 'Unpaid') === $status)>{{ $status }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="field">
                    <label>Payment method</label>
                    <select class="select" name="payment_method">
                        <option value="">Select method</option>
                        @foreach($paymentMethods as $method)
                            <option @selected(old('payment_method', $order->payment_method) === $method)>{{ $method }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="field"><label>Discount</label><input class="input" type="number" step="0.01" min="0" name="discount" data-discount value="{{ old('discount', $order->discount ?? 0) }}"></div>
                <div class="field"><label>Delivery charge</label><input class="input" type="number" step="0.01" min="0" name="delivery_charge" data-delivery value="{{ old('delivery_charge', $order->delivery_charge ?? 0) }}"></div>
                <div class="field full"><label>Notes</label><textarea class="textarea" name="notes">{{ old('notes', $order->notes) }}</textarea></div>
            </div>
        </div>

        <div class="form-panel">
            <div class="page-head">
                <div>
                    <h2>Order items</h2>
                    <p>Select products and quantities for this bill.</p>
                </div>
                <button class="btn ghost" type="button" data-add-line><i class="ri-add-line"></i> Add Item</button>
            </div>

            <div data-order-lines>
                @foreach($existingItems as $line)
                    <div class="order-line">
                        <div class="field">
                            <label>Product</label>
                            <select class="select" name="items[product_id][]" data-product-select>
                                <option value="">Select product</option>
                                @foreach($products as $product)
                                    <option value="{{ $product->id }}" data-price="{{ $product->price }}" data-stock="{{ $product->stock_quantity }}" @selected((string) $line['product_id'] === (string) $product->id)>
                                        {{ $product->product_name }} - stock {{ $product->stock_quantity }}
                                    </option>
                                @endforeach
                            </select>
                        </div>
                        <div class="field"><label>Qty</label><input class="input" type="number" min="1" name="items[quantity][]" data-quantity value="{{ $line['quantity'] ?: 1 }}"></div>
                        <div class="field"><label>Price</label><input class="input" type="number" min="0" step="0.01" name="items[price][]" data-price value="{{ $line['price'] }}"></div>
                        <div class="field"><label>Subtotal</label><span class="line-total" data-subtotal>0.00</span></div>
                        <button class="icon-btn remove-line" type="button" data-remove-line title="Remove item"><i class="ri-close-line"></i></button>
                    </div>
                @endforeach
            </div>

            <template id="order-line-template">
                <div class="order-line">
                    <div class="field">
                        <label>Product</label>
                        <select class="select" name="items[product_id][]" data-product-select>
                            <option value="">Select product</option>
                            @foreach($products as $product)
                                <option value="{{ $product->id }}" data-price="{{ $product->price }}" data-stock="{{ $product->stock_quantity }}">{{ $product->product_name }} - stock {{ $product->stock_quantity }}</option>
                            @endforeach
                        </select>
                    </div>
                    <div class="field"><label>Qty</label><input class="input" type="number" min="1" name="items[quantity][]" data-quantity value="1"></div>
                    <div class="field"><label>Price</label><input class="input" type="number" min="0" step="0.01" name="items[price][]" data-price></div>
                    <div class="field"><label>Subtotal</label><span class="line-total" data-subtotal>0.00</span></div>
                    <button class="icon-btn remove-line" type="button" data-remove-line title="Remove item"><i class="ri-close-line"></i></button>
                </div>
            </template>

            <div class="totals-panel">
                <div class="total-row"><span>Total</span><strong data-order-total>0.00</strong></div>
                <div class="total-row"><span>Discount</span><strong>{{ Erp::money(old('discount', $order->discount ?? 0)) }}</strong></div>
                <div class="total-row"><span>Delivery</span><strong>{{ Erp::money(old('delivery_charge', $order->delivery_charge ?? 0)) }}</strong></div>
                <div class="total-row grand"><span>Grand Total</span><strong data-order-grand>0.00</strong></div>
            </div>
        </div>

        <div class="actions">
            <button class="btn primary" type="submit"><i class="ri-save-line"></i> Save Order</button>
            <a class="btn ghost" href="{{ route('orders.index') }}">Cancel</a>
        </div>
    </form>
@endsection
