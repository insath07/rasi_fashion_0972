@php use App\Support\Erp; @endphp
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Tax Invoice #{{ $order->id }} | Rasi Business Suite ERP</title>
    <link href="{{ asset('assets/css/rasi.css') }}" rel="stylesheet">
</head>
<body class="invoice-body">
    <div class="print-actions">
        <button class="btn primary" onclick="window.print()"><i class="ri-printer-line"></i> Print Invoice</button>
        <a class="btn ghost" href="{{ route('orders.show', $order) }}">Back to Orders</a>
    </div>
    <section class="invoice-box">
        <div class="invoice-head">
            <div class="brand-large" style="color:var(--text);">
                @if(Erp::logoUrl($settings->shop_logo ?? null))
                    <img class="invoice-logo" src="{{ Erp::logoUrl($settings->shop_logo) }}" alt="{{ $settings->shop_name }}">
                @else
                    <span class="brand-mark">RF</span>
                @endif
                <div>
                    <strong>{{ $settings->shop_name }}</strong>
                    <small class="muted">{{ $settings->shop_address }}</small>
                    <small class="muted">{{ $settings->shop_phone }} · {{ $settings->shop_email }}</small>
                </div>
            </div>
            <div style="text-align:right;">
                <h1 style="margin:0;">Tax Invoice</h1>
                <p class="money">#{{ str_pad((string) $order->id, 5, '0', STR_PAD_LEFT) }}</p>
                <small class="muted">{{ $order->order_date->format('Y-m-d H:i') }}</small>
            </div>
        </div>

        <div class="invoice-meta">
            <div>
                <strong>Bill To</strong>
                <p>{{ $order->customer->customer_name }}<br>{{ $order->customer->phone ?? '-' }}<br>{{ $order->customer->address ?? '-' }}</p>
            </div>
            <div style="text-align:right;">
                <strong>Payment Details</strong>
                <p>{{ $order->payment_method ?? '-' }}<br>{{ $order->payment_status }}<br>Cashier: {{ auth()->user()->name ?? 'System' }}</p>
            </div>
        </div>

        <table class="data-table">
            <thead><tr><th>Product</th><th>Quantity</th><th>Unit Price</th><th>Subtotal</th></tr></thead>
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

        <div class="totals-panel" style="margin-top:18px;">
            <div class="total-row"><span>Subtotal</span><strong>{{ Erp::money($order->total_amount) }}</strong></div>
            <div class="total-row"><span>Discount</span><strong>{{ Erp::money($order->discount) }}</strong></div>
            <div class="total-row"><span>Delivery Charge</span><strong>{{ Erp::money($order->delivery_charge) }}</strong></div>
            <div class="total-row grand"><span>Grand Total</span><strong>{{ Erp::money($order->grand_total) }}</strong></div>
        </div>

        <div class="info-card" style="margin-top:24px;">
            <strong>Sales Receipt</strong>
            <p class="muted" style="margin:6px 0 0;">Rasi Fashion World<br>Thank you for shopping with Rasi Fashion World.<br>Powered by Rasi Business Suite ERP.</p>
        </div>

        <p style="margin-top:18px;text-align:center;color:var(--muted);">{{ $settings->invoice_footer_message }}</p>
    </section>
</body>
</html>
