@extends('layouts.app')

@section('title', 'Order #' . $order->id)

@section('content')
    @php use App\Support\Erp; @endphp
    <div class="page-head">
        <div>
            <h2>Invoice #{{ $order->id }}</h2>
            <p>{{ $order->customer->customer_name }} · {{ $order->order_date->format('Y-m-d') }}</p>
        </div>
        <div class="toolbar">
            <a class="btn ghost" href="{{ route('orders.edit', $order) }}"><i class="ri-edit-line"></i> Edit</a>
            <a class="btn gold" href="{{ route('orders.invoice', $order) }}"><i class="ri-printer-line"></i> Print Bill</a>
            <a class="btn ghost" href="{{ route('orders.index') }}"><i class="ri-arrow-left-line"></i> Orders</a>
        </div>
    </div>

    <div class="grid grid-3">
        <div class="card">
            <h3 class="section-title">Customer</h3>
            <p><strong>{{ $order->customer->customer_name }}</strong></p>
            <p class="muted">{{ $order->customer->phone ?? '-' }}<br>{{ $order->customer->address ?? '-' }}</p>
        </div>
        <div class="card">
            <h3 class="section-title">Status</h3>
            <p><span class="badge {{ Erp::badgeClass($order->order_status) }}">{{ $order->order_status }}</span></p>
            <p><span class="badge {{ Erp::badgeClass($order->payment_status) }}">{{ $order->payment_status }}</span></p>
        </div>
        <div class="card">
            <h3 class="section-title">Payment</h3>
            <p>{{ $order->payment_method ?? 'No method selected' }}</p>
            <p class="money">{{ Erp::money($order->grand_total) }}</p>
        </div>
    </div>

    <div class="table-wrap" style="margin-top:18px;">
        <h3 class="section-title">Products</h3>
        <table class="data-table">
            <thead><tr><th>Product</th><th>Qty</th><th>Unit Price</th><th>Subtotal</th></tr></thead>
            <tbody>
            @foreach($order->items as $item)
                <tr>
                    <td>{{ $item->product->product_name }}</td>
                    <td>{{ $item->quantity }}</td>
                    <td>{{ Erp::money($item->price) }}</td>
                    <td>{{ Erp::money($item->subtotal) }}</td>
                </tr>
            @endforeach
            </tbody>
        </table>
        <div class="totals-panel" style="margin-top:16px;">
            <div class="total-row"><span>Total</span><strong>{{ Erp::money($order->total_amount) }}</strong></div>
            <div class="total-row"><span>Discount</span><strong>{{ Erp::money($order->discount) }}</strong></div>
            <div class="total-row"><span>Delivery</span><strong>{{ Erp::money($order->delivery_charge) }}</strong></div>
            <div class="total-row grand"><span>Grand Total</span><strong>{{ Erp::money($order->grand_total) }}</strong></div>
        </div>
    </div>

    <div class="table-wrap" style="margin-top:18px;">
        <h3 class="section-title">Payments</h3>
        <table class="data-table">
            <thead><tr><th>Date</th><th>Method</th><th>Amount</th><th>Status</th></tr></thead>
            <tbody>
            @forelse($order->payments as $payment)
                <tr>
                    <td>{{ $payment->payment_date->format('Y-m-d') }}</td>
                    <td>{{ $payment->payment_method }}</td>
                    <td>{{ Erp::money($payment->amount) }}</td>
                    <td><span class="badge {{ Erp::badgeClass($payment->payment_status) }}">{{ $payment->payment_status }}</span></td>
                </tr>
            @empty
                <tr><td colspan="4">No payment records yet.</td></tr>
            @endforelse
            </tbody>
        </table>
    </div>
@endsection
