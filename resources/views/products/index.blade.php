@extends('layouts.app')

@section('title', 'Products')

@section('content')
    @php use App\Support\Erp; @endphp
    <div class="page-head">
        <div>
            <h2>Product Management</h2>
            <p>Manage fashion products, stock levels, pricing, and product details with a professional inventory workflow.</p>
        </div>
        @if(auth()->user()->role === 'admin')
            <a class="btn primary" href="{{ route('products.create') }}"><i class="ri-add-circle-line"></i> Add Product</a>
        @endif
    </div>

    <form class="filter-bar" method="GET">
        <input class="input" name="search" value="{{ request('search') }}" placeholder="Search products">
        <select class="select" name="category_id">
            <option value="">All categories</option>
            @foreach($categories as $category)
                <option value="{{ $category->id }}" @selected(request('category_id') == $category->id)>{{ $category->category_name }}</option>
            @endforeach
        </select>
        <select class="select" name="stock">
            <option value="">All stock</option>
            <option value="low" @selected(request('stock') === 'low')>Low stock</option>
            <option value="out" @selected(request('stock') === 'out')>Out of stock</option>
        </select>
        <select class="select" name="status">
            <option value="">All status</option>
            <option @selected(request('status') === 'Active')>Active</option>
            <option @selected(request('status') === 'Inactive')>Inactive</option>
        </select>
        <button class="btn ghost" type="submit"><i class="ri-filter-3-line"></i> Filter</button>
    </form>

    <div class="product-grid">
        @forelse($products as $product)
            <article class="product-card">
                <img src="{{ Erp::productImage($product->image) }}" alt="{{ $product->product_name }}">
                <div class="product-card-body">
                    <div>
                        <h3>{{ $product->product_name }}</h3>
                        <span class="muted">{{ $product->category?->category_name ?? 'No category' }} · {{ $product->brand ?? 'No brand' }}</span>
                    </div>
                    <div class="toolbar">
                        <span class="money">{{ Erp::money($product->price) }}</span>
                        <span class="badge {{ Erp::badgeClass(Erp::stockText($product->stock_quantity)) }}">{{ Erp::stockText($product->stock_quantity) }}</span>
                    </div>
                    <div class="muted">Size: {{ $product->size ?? '-' }} · Color: {{ $product->color ?? '-' }} · Stock: {{ $product->stock_quantity }}</div>
                    <span class="badge {{ Erp::badgeClass($product->status) }}">{{ $product->status }}</span>
                    @if(auth()->user()->role === 'admin')
                        <div class="inline-actions">
                            <a class="btn ghost" href="{{ route('products.edit', $product) }}"><i class="ri-edit-line"></i> Edit</a>
                            <form method="POST" action="{{ route('products.destroy', $product) }}" data-confirm="Delete this product?">
                                @csrf
                                @method('DELETE')
                                <button class="btn danger" type="submit"><i class="ri-delete-bin-line"></i> Delete</button>
                            </form>
                        </div>
                    @endif
                </div>
            </article>
        @empty
            <div class="card">No products found.</div>
        @endforelse
    </div>

    <div class="pagination">{{ $products->links() }}</div>
@endsection
