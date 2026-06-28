@extends('layouts.app')

@section('title', 'Orders')

@section('content')
    @php use App\Support\Erp; @endphp
    <div class="page-head">
        <div>
            <h2>Order Management</h2>
            <p>Record, track, update, and manage customer orders from inquiry to delivery.</p>
        </div>
        <a class="btn primary" href="{{ route('orders.create') }}"><i class="ri-add-circle-line"></i> New Order</a>
    </div>

    <div class="table-wrap">
        <form class="filter-bar" method="GET">
            <input class="input" name="search" value="{{ request('search') }}" placeholder="Invoice, customer, phone">
            <select class="select" name="order_status">
                <option value="">All order status</option>
                @foreach(['Pending','Confirmed','Packed','Delivered','Cancelled'] as $status)
                    <option @selected(request('order_status') === $status)>{{ $status }}</option>
                @endforeach
            </select>
            <select class="select" name="payment_status">
                <option value="">All payment status</option>
                @foreach(['Unpaid','Paid','Partially Paid'] as $status)
                    <option @selected(request('payment_status') === $status)>{{ $status }}</option>
                @endforeach
            </select>
            <button class="btn ghost" type="submit"><i class="ri-search-line"></i> Search</button>
            <a class="btn ghost" href="{{ route('orders.index') }}"><i class="ri-refresh-line"></i> Reset</a>
        </form>
        <table class="data-table">
            <thead><tr><th>Invoice</th><th>Customer</th><th>Date</th><th>Total</th><th>Order</th><th>Payment</th><th>Actions</th></tr></thead>
            <tbody>
            @forelse($orders as $order)
                <tr>
                    <td><a class="money" href="{{ route('orders.show', $order) }}">#{{ $order->id }}</a></td>
                    <td>{{ $order->customer->customer_name }}<br><span class="muted">{{ $order->customer->phone ?? '-' }}</span></td>
                    <td>{{ $order->order_date->format('Y-m-d') }}</td>
                    <td>{{ Erp::money($order->grand_total) }}</td>
                    <td><span class="badge {{ Erp::badgeClass($order->order_status) }}">{{ $order->order_status }}</span></td>
                    <td><span class="badge {{ Erp::badgeClass($order->payment_status) }}">{{ $order->payment_status }}</span></td>
                    <td>
                        <div class="inline-actions">
                            <a class="btn ghost" href="{{ route('orders.show', $order) }}"><i class="ri-eye-line"></i> View</a>
                            <a class="btn ghost" href="{{ route('orders.edit', $order) }}"><i class="ri-edit-line"></i> Edit</a>
                            <a class="btn gold" href="{{ route('orders.invoice', $order) }}"><i class="ri-printer-line"></i> Bill</a>
                        </div>
                    </td>
                </tr>
            @empty
                <tr><td colspan="7">No orders found.</td></tr>
            @endforelse
            </tbody>
        </table>
        <div class="pagination">{{ $orders->links() }}</div>
    </div>
@endsection
