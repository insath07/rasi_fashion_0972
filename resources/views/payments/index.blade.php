@extends('layouts.app')

@section('title', 'Payments')

@section('content')
    @php use App\Support\Erp; @endphp
    <div class="page-head">
        <div>
            <h2>Payment management</h2>
            <p>Record order payments and keep payment status updated automatically.</p>
        </div>
    </div>

    <div class="form-panel">
        <form method="POST" action="{{ route('payments.store') }}" class="form-grid">
            @csrf
            <div class="field">
                <label>Order</label>
                <select class="select" name="order_id" required>
                    <option value="">Select order</option>
                    @foreach($orders as $order)
                        <option value="{{ $order->id }}">#{{ $order->id }} - {{ $order->customer->customer_name }} - {{ Erp::money($order->grand_total) }}</option>
                    @endforeach
                </select>
            </div>
            <div class="field"><label>Payment date</label><input class="input" type="date" name="payment_date" value="{{ now()->toDateString() }}" required></div>
            <div class="field">
                <label>Method</label>
                <select class="select" name="payment_method" required>
                    @foreach(['Cash','Bank Transfer','Card','Online Payment'] as $method)
                        <option>{{ $method }}</option>
                    @endforeach
                </select>
            </div>
            <div class="field"><label>Amount</label><input class="input" type="number" min="0.01" step="0.01" name="amount" required></div>
            <div class="field">
                <label>Status</label>
                <select class="select" name="payment_status">
                    <option>Paid</option>
                    <option>Partially Paid</option>
                </select>
            </div>
            <div class="field full"><label>Note</label><textarea class="textarea" name="note"></textarea></div>
            <div class="actions"><button class="btn primary" type="submit"><i class="ri-save-line"></i> Record Payment</button></div>
        </form>
    </div>

    <div class="table-wrap" style="margin-top:18px;">
        <form class="filter-bar" method="GET">
            <input class="input" name="search" value="{{ request('search') }}" placeholder="Search customer or method">
            <button class="btn ghost" type="submit"><i class="ri-search-line"></i> Search</button>
            <a class="btn ghost" href="{{ route('payments.index') }}"><i class="ri-refresh-line"></i> Reset</a>
        </form>
        <table class="data-table">
            <thead><tr><th>Date</th><th>Order</th><th>Customer</th><th>Method</th><th>Amount</th><th>Status</th><th>Actions</th></tr></thead>
            <tbody>
            @forelse($payments as $payment)
                <tr>
                    <td>{{ $payment->payment_date->format('Y-m-d') }}</td>
                    <td><a class="money" href="{{ route('orders.show', $payment->order) }}">#{{ $payment->order_id }}</a></td>
                    <td>{{ $payment->customer?->customer_name ?? $payment->order?->customer?->customer_name ?? '-' }}</td>
                    <td>{{ $payment->payment_method }}</td>
                    <td>{{ Erp::money($payment->amount) }}</td>
                    <td><span class="badge {{ Erp::badgeClass($payment->payment_status) }}">{{ $payment->payment_status }}</span></td>
                    <td>
                        <form method="POST" action="{{ route('payments.destroy', $payment) }}" data-confirm="Delete this payment?">
                            @csrf
                            @method('DELETE')
                            <button class="btn danger" type="submit"><i class="ri-delete-bin-line"></i> Delete</button>
                        </form>
                    </td>
                </tr>
            @empty
                <tr><td colspan="7">No payments found.</td></tr>
            @endforelse
            </tbody>
        </table>
        <div class="pagination">{{ $payments->links() }}</div>
    </div>
@endsection
