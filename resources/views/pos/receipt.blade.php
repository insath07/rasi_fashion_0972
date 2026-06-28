@php use App\Support\Erp; @endphp
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Receipt #{{ $order->id }} | Rasi Business Suite ERP</title>
    <link href="{{ asset('assets/css/rasi.css') }}" rel="stylesheet">
</head>
<body class="invoice-body">
    <div class="print-actions">
        <button class="btn primary" onclick="window.print()"><i class="ri-printer-line"></i> Print Receipt</button>
        <a class="btn ghost" href="{{ route('dashboard') }}">Back to Dashboard</a>
    </div>

    <section class="thermal-receipt">
        <div class="receipt-center">
            <strong class="receipt-title">Rasi Fashion World</strong>
            <p class="muted" style="margin:4px 0 0;">{{ $order->customer->customer_name ?? 'Walk-in Customer' }}</p>
        </div>
        <hr class="receipt-rule">
        <div class="receipt-row"><span>Receipt #</span><strong>{{ str_pad((string) $order->id, 5, '0', STR_PAD_LEFT) }}</strong></div>
        <div class="receipt-row"><span>Date</span><strong>{{ $order->order_date->format('Y-m-d H:i') }}</strong></div>
        <div class="receipt-row"><span>Payment</span><strong>{{ $order->payment_method ?? 'Cash' }}</strong></div>
        <hr class="receipt-rule">
        <table class="receipt-items">
            <thead><tr><th>Item</th><th>Qty</th><th>Amount</th></tr></thead>
            <tbody>
            @foreach($order->items as $item)
                <tr>
                    <td>{{ $item->product->product_name }}</td>
                    <td>{{ $item->quantity }}</td>
                    <td>{{ Erp::money($item->subtotal) }}</td>
                </tr>
            @endforeach
            </tbody>
        </table>
        <hr class="receipt-rule">
        <div class="receipt-row"><span>Subtotal</span><strong>{{ Erp::money($order->total_amount) }}</strong></div>
        <div class="receipt-row"><span>Discount</span><strong>{{ Erp::money($order->discount) }}</strong></div>
        <div class="receipt-row receipt-total"><span>Grand Total</span><strong>{{ Erp::money($order->grand_total) }}</strong></div>
        <div class="receipt-row"><span>Status</span><strong>{{ $order->payment_status }}</strong></div>
        <hr class="receipt-rule">
        <p class="receipt-center muted" style="margin-top:8px;">Thank you for shopping with Rasi Fashion World.</p>
    </section>
</body>
</html>
