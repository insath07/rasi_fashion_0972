@extends('layouts.app')

@section('title', 'Purchase Items')

@section('content')
    @php use App\Support\Erp; @endphp
    <div class="page-head">
        <div>
            <h2>Purchase items</h2>
            <p>Record supplier purchases and automatically increase stock.</p>
        </div>
    </div>

    <div class="form-panel">
        <form method="POST" action="{{ route('purchase-items.store') }}" class="form-grid">
            @csrf
            <div class="field">
                <label>Supplier</label>
                <select class="select" name="supplier_id" required>
                    <option value="">Select supplier</option>
                    @foreach($suppliers as $supplier)
                        <option value="{{ $supplier->id }}">{{ $supplier->supplier_name }}</option>
                    @endforeach
                </select>
            </div>
            <div class="field">
                <label>Product</label>
                <select class="select" name="product_id" required>
                    <option value="">Select product</option>
                    @foreach($products as $product)
                        <option value="{{ $product->id }}">{{ $product->product_name }}</option>
                    @endforeach
                </select>
            </div>
            <div class="field"><label>Quantity</label><input class="input" type="number" min="1" name="purchase_quantity" required></div>
            <div class="field"><label>Purchase cost</label><input class="input" type="number" min="0" step="0.01" name="purchase_cost" required></div>
            <div class="field"><label>Purchase date</label><input class="input" type="date" name="purchase_date" value="{{ now()->toDateString() }}" required></div>
            <div class="field full"><label>Note</label><textarea class="textarea" name="note"></textarea></div>
            <div class="actions"><button class="btn primary" type="submit"><i class="ri-save-line"></i> Save Purchase</button></div>
        </form>
    </div>

    <div class="table-wrap" style="margin-top:18px;">
        <form class="filter-bar" method="GET">
            <input class="input" name="search" value="{{ request('search') }}" placeholder="Search supplier or product">
            <button class="btn ghost" type="submit"><i class="ri-search-line"></i> Search</button>
            <a class="btn ghost" href="{{ route('purchase-items.index') }}"><i class="ri-refresh-line"></i> Reset</a>
        </form>
        <table class="data-table">
            <thead><tr><th>Date</th><th>Supplier</th><th>Product</th><th>Qty</th><th>Cost</th><th>Actions</th></tr></thead>
            <tbody>
            @forelse($purchases as $purchase)
                <tr>
                    <td>{{ $purchase->purchase_date->format('Y-m-d') }}</td>
                    <td>{{ $purchase->supplier->supplier_name }}</td>
                    <td>{{ $purchase->product->product_name }}</td>
                    <td>{{ $purchase->purchase_quantity }}</td>
                    <td>{{ Erp::money($purchase->purchase_cost) }}</td>
                    <td>
                        <form method="POST" action="{{ route('purchase-items.destroy', $purchase) }}" data-confirm="Delete this purchase and reverse stock?">
                            @csrf
                            @method('DELETE')
                            <button class="btn danger" type="submit"><i class="ri-delete-bin-line"></i> Delete</button>
                        </form>
                    </td>
                </tr>
            @empty
                <tr><td colspan="6">No purchases found.</td></tr>
            @endforelse
            </tbody>
        </table>
        <div class="pagination">{{ $purchases->links() }}</div>
    </div>
@endsection
