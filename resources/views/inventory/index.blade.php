@extends('layouts.app')

@section('title', 'Inventory')

@section('content')
    @php use App\Support\Erp; @endphp
    <div class="page-head">
        <div>
            <h2>Inventory Control</h2>
            <p>Monitor stock levels, low stock items, stock movement, and warehouse adjustments with clarity.</p>
        </div>
    </div>

    <div class="form-panel">
        <form method="POST" action="{{ route('inventory.adjust') }}" class="form-grid">
            @csrf
            <div class="field">
                <label>Product</label>
                <select class="select" name="product_id" required>
                    <option value="">Select product</option>
                    @foreach($allProducts as $product)
                        <option value="{{ $product->id }}">{{ $product->product_name }} - stock {{ $product->stock_quantity }}</option>
                    @endforeach
                </select>
            </div>
            <div class="field">
                <label>Quantity change</label>
                <input class="input" type="number" name="quantity_change" placeholder="Example: 5 or -2" required>
            </div>
            <div class="field full">
                <label>Adjustment note</label>
                <textarea class="textarea" name="note" placeholder="Reason for stock adjustment"></textarea>
            </div>
            <div class="actions">
                <button class="btn primary" type="submit"><i class="ri-save-line"></i> Update Stock</button>
            </div>
        </form>
    </div>

    <div class="table-wrap" style="margin-top:18px;">
        <form class="filter-bar" method="GET">
            <input class="input" name="search" value="{{ request('search') }}" placeholder="Search products">
            <select class="select" name="stock">
                <option value="">All stock</option>
                <option value="low" @selected(request('stock') === 'low')>Low stock</option>
                <option value="out" @selected(request('stock') === 'out')>Out of stock</option>
            </select>
            <button class="btn ghost" type="submit"><i class="ri-search-line"></i> Search</button>
            <a class="btn ghost" href="{{ route('inventory.index') }}"><i class="ri-refresh-line"></i> Reset</a>
        </form>
        <table class="data-table">
            <thead><tr><th>Product</th><th>Category</th><th>Stock</th><th>Alert</th><th>Status</th></tr></thead>
            <tbody>
            @forelse($products as $product)
                <tr>
                    <td><strong>{{ $product->product_name }}</strong><br><span class="muted">{{ $product->brand ?? '-' }}</span></td>
                    <td>{{ $product->category?->category_name ?? '-' }}</td>
                    <td>{{ $product->stock_quantity }}</td>
                    <td><span class="badge {{ Erp::badgeClass(Erp::stockText($product->stock_quantity)) }}">{{ Erp::stockText($product->stock_quantity) }}</span></td>
                    <td><span class="badge {{ Erp::badgeClass($product->status) }}">{{ $product->status }}</span></td>
                </tr>
            @empty
                <tr><td colspan="5">No products found.</td></tr>
            @endforelse
            </tbody>
        </table>
        <div class="pagination">{{ $products->links() }}</div>
    </div>

    <div class="table-wrap" style="margin-top:18px;">
        <h3 class="section-title">Inventory movement log</h3>
        <table class="data-table">
            <thead><tr><th>Date</th><th>Product</th><th>Type</th><th>Change</th><th>Stock After</th><th>Note</th></tr></thead>
            <tbody>
            @forelse($logs as $log)
                <tr>
                    <td>{{ $log->created_at->format('Y-m-d H:i') }}</td>
                    <td>{{ $log->product->product_name }}</td>
                    <td><span class="badge neutral">{{ ucfirst($log->movement_type) }}</span></td>
                    <td>{{ $log->quantity_change }}</td>
                    <td>{{ $log->stock_after }}</td>
                    <td>{{ $log->note ?? '-' }}</td>
                </tr>
            @empty
                <tr><td colspan="6">No inventory logs yet.</td></tr>
            @endforelse
            </tbody>
        </table>
    </div>
@endsection
