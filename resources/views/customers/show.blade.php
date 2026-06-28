@extends('layouts.app')

@section('title', 'Customer History')

@section('content')
    @php use App\Support\Erp; @endphp
    <div class="page-head">
        <div>
            <h2>{{ $customer->customer_name }}</h2>
            <p>{{ $customer->phone ?? 'No phone' }} · {{ $customer->email ?? 'No email' }} · {{ $customer->city ?? 'No city' }}</p>
        </div>
        <a class="btn ghost" href="{{ route('customers.index') }}"><i class="ri-arrow-left-line"></i> Customers</a>
    </div>

    <div class="grid grid-2">
        <div class="table-wrap">
            <h3 class="section-title">Order history</h3>
            <table class="data-table">
                <thead><tr><th>Invoice</th><th>Date</th><th>Total</th><th>Status</th></tr></thead>
                <tbody>
                @forelse($customer->orders as $order)
                    <tr>
                        <td><a class="money" href="{{ route('orders.show', $order) }}">#{{ $order->id }}</a></td>
                        <td>{{ $order->order_date->format('Y-m-d') }}</td>
                        <td>{{ Erp::money($order->grand_total) }}</td>
                        <td><span class="badge {{ Erp::badgeClass($order->order_status) }}">{{ $order->order_status }}</span></td>
                    </tr>
                @empty
                    <tr><td colspan="4">No orders for this customer.</td></tr>
                @endforelse
                </tbody>
            </table>
        </div>
        <div class="table-wrap">
            <h3 class="section-title">Payments</h3>
            <table class="data-table">
                <thead><tr><th>Date</th><th>Method</th><th>Amount</th><th>Status</th></tr></thead>
                <tbody>
                @forelse($customer->payments as $payment)
                    <tr>
                        <td>{{ $payment->payment_date->format('Y-m-d') }}</td>
                        <td>{{ $payment->payment_method }}</td>
                        <td>{{ Erp::money($payment->amount) }}</td>
                        <td><span class="badge {{ Erp::badgeClass($payment->payment_status) }}">{{ $payment->payment_status }}</span></td>
                    </tr>
                @empty
                    <tr><td colspan="4">No payments for this customer.</td></tr>
                @endforelse
                </tbody>
            </table>
        </div>
    </div>
@endsection
