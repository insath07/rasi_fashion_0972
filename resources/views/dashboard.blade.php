@extends('layouts.app')

@section('title', 'Dashboard')

@section('content')
    @php use App\Support\Erp; @endphp

    <div class="page-head">
        <div>
            <div class="page-breadcrumb"><span>Home</span><i class="ri-arrow-right-s-line"></i><span>Operations</span></div>
            <h2>Business Overview</h2>
            <p>Monitor sales, orders, customers, and inventory conditions from one professional workspace.</p>
        </div>
        <div class="toolbar">
            <a class="btn primary" href="{{ route('orders.create') }}"><i class="ri-add-circle-line"></i> New Order</a>
            @if(auth()->user()->role === 'admin')
                <a class="btn ghost" href="{{ route('reports.index') }}"><i class="ri-bar-chart-line"></i> Reports</a>
            @endif
        </div>
    </div>

    <div class="grid grid-4">
        <div class="stat-card"><i class="ri-shopping-bag-3-line"></i><span>Total Products</span><strong>{{ $stats['totalProducts'] }}</strong></div>
        <div class="stat-card"><i class="ri-user-heart-line"></i><span>Total Customers</span><strong>{{ $stats['totalCustomers'] }}</strong></div>
        <div class="stat-card"><i class="ri-file-list-3-line"></i><span>Total Orders</span><strong>{{ $stats['totalOrders'] }}</strong></div>
        <div class="stat-card"><i class="ri-calendar-check-line"></i><span>Today Orders</span><strong>{{ $stats['todayOrders'] }}</strong></div>
        <div class="stat-card"><i class="ri-money-dollar-circle-line"></i><span>Today Sales</span><strong>{{ Erp::money($stats['todaySales']) }}</strong></div>
        <div class="stat-card"><i class="ri-line-chart-line"></i><span>Monthly Sales</span><strong>{{ Erp::money($stats['monthlySales']) }}</strong></div>
        <div class="stat-card"><i class="ri-alert-line"></i><span>Low Stock Items</span><strong>{{ $stats['lowStock'] }}</strong></div>
        <div class="stat-card"><i class="ri-close-circle-line"></i><span>Out of Stock</span><strong>{{ $stats['outOfStock'] }}</strong></div>
    </div>

    <div class="quick-actions" style="margin-top:18px;">
        <a class="btn primary" href="{{ route('orders.create') }}"><i class="ri-add-line"></i> Enter Order</a>
        <a class="btn ghost" href="{{ route('inventory.index') }}"><i class="ri-archive-line"></i> Update Stock</a>
        <a class="btn ghost" href="{{ route('customers.index') }}"><i class="ri-user-add-line"></i> Add Customer</a>
        <a class="btn gold" href="{{ route('products.index') }}"><i class="ri-shopping-bag-line"></i> View Products</a>
    </div>

    <div class="dashboard-charts" style="margin-top:18px;">
        <div class="chart-card chart-card-large">
            <div class="chart-header">
                <div>
                    <h3 class="section-title">Sales trend</h3>
                    <p class="chart-caption">Daily performance overview</p>
                </div>
            </div>
            <div class="chart-wrapper">
                <canvas id="salesChart"></canvas>
            </div>
        </div>
        <div class="chart-card">
            <div class="chart-header">
                <div>
                    <h3 class="section-title">Order status</h3>
                    <p class="chart-caption">Current mix</p>
                </div>
            </div>
            <div class="chart-wrapper small">
                <canvas id="statusChart"></canvas>
            </div>
        </div>
        <div class="chart-card">
            <div class="chart-header">
                <div>
                    <h3 class="section-title">Inventory summary</h3>
                    <p class="chart-caption">Stock position</p>
                </div>
            </div>
            <div class="chart-wrapper small">
                <canvas id="inventoryChart"></canvas>
            </div>
        </div>
    </div>

    <div class="grid grid-2" style="margin-top:18px;">
        <div class="table-wrap">
            <h3 class="section-title">Recent orders</h3>
            <table class="data-table">
                <thead><tr><th>Invoice</th><th>Customer</th><th>Total</th><th>Status</th></tr></thead>
                <tbody>
                @forelse($recentOrders as $order)
                    <tr>
                        <td><a class="money" href="{{ route('orders.show', $order) }}">#{{ $order->id }}</a></td>
                        <td>{{ $order->customer->customer_name }}</td>
                        <td>{{ Erp::money($order->grand_total) }}</td>
                        <td><span class="badge {{ Erp::badgeClass($order->order_status) }}">{{ $order->order_status }}</span></td>
                    </tr>
                @empty
                    <tr><td colspan="4">No orders yet.</td></tr>
                @endforelse
                </tbody>
            </table>
        </div>
        <div class="table-wrap">
            <h3 class="section-title">Top selling products</h3>
            <table class="data-table">
                <thead><tr><th>Product</th><th>Sold</th></tr></thead>
                <tbody>
                @forelse($topProducts as $product)
                    <tr><td>{{ $product->product_name }}</td><td>{{ $product->sold }}</td></tr>
                @empty
                    <tr><td colspan="2">No sales yet.</td></tr>
                @endforelse
                </tbody>
            </table>
        </div>
    </div>

    <div class="table-wrap" style="margin-top:18px;">
        <h3 class="section-title">Recent customers</h3>
        <table class="data-table">
            <thead><tr><th>Name</th><th>Phone</th><th>City</th><th>Joined</th></tr></thead>
            <tbody>
            @forelse($recentCustomers as $customer)
                <tr>
                    <td><a class="money" href="{{ route('customers.show', $customer) }}">{{ $customer->customer_name }}</a></td>
                    <td>{{ $customer->phone ?? '-' }}</td>
                    <td>{{ $customer->city ?? '-' }}</td>
                    <td>{{ $customer->created_at->format('Y-m-d') }}</td>
                </tr>
            @empty
                <tr><td colspan="4">No customers yet.</td></tr>
            @endforelse
            </tbody>
        </table>
    </div>
@endsection

@push('scripts')
    <script>
        window.RASI_CHARTS = @json($charts);
    </script>
@endpush
