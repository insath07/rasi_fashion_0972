@extends('layouts.app')

@section('title', $product->exists ? 'Edit Product' : 'Add Product')

@section('content')
    @php use App\Support\Erp; @endphp
    <div class="page-head">
        <div>
            <h2>{{ $product->exists ? 'Edit product' : 'Add new product' }}</h2>
            <p>Upload a product image and keep catalogue, price, and stock details accurate.</p>
        </div>
        <a class="btn ghost" href="{{ route('products.index') }}"><i class="ri-arrow-left-line"></i> Products</a>
    </div>

    <div class="form-panel">
        <form method="POST" action="{{ $product->exists ? route('products.update', $product) : route('products.store') }}" enctype="multipart/form-data" class="form-grid">
            @csrf
            @if($product->exists)
                @method('PUT')
            @endif

            <div class="field">
                <label>Product name</label>
                <input class="input" name="product_name" value="{{ old('product_name', $product->product_name) }}" required>
            </div>
            <div class="field">
                <label>Category</label>
                <select class="select" name="category_id">
                    <option value="">No category</option>
                    @foreach($categories as $category)
                        <option value="{{ $category->id }}" @selected(old('category_id', $product->category_id) == $category->id)>{{ $category->category_name }}</option>
                    @endforeach
                </select>
            </div>
            <div class="field"><label>Brand</label><input class="input" name="brand" value="{{ old('brand', $product->brand) }}"></div>
            <div class="field"><label>Size</label><input class="input" name="size" value="{{ old('size', $product->size) }}"></div>
            <div class="field"><label>Color</label><input class="input" name="color" value="{{ old('color', $product->color) }}"></div>
            <div class="field"><label>Price</label><input class="input" type="number" step="0.01" min="0" name="price" value="{{ old('price', $product->price ?? 0) }}" required></div>
            <div class="field"><label>Stock quantity</label><input class="input" type="number" min="0" name="stock_quantity" value="{{ old('stock_quantity', $product->stock_quantity ?? 0) }}" required></div>
            <div class="field">
                <label>Status</label>
                <select class="select" name="status">
                    <option @selected(old('status', $product->status ?: 'Active') === 'Active')>Active</option>
                    <option @selected(old('status', $product->status) === 'Inactive')>Inactive</option>
                </select>
            </div>
            <div class="field">
                <label>Product image</label>
                <input class="input" type="file" name="image" accept="image/*">
            </div>
            <div class="field">
                <label>Current image</label>
                <img src="{{ Erp::productImage($product->image) }}" alt="Product image" style="width:120px;height:90px;object-fit:cover;border-radius:8px;border:1px solid var(--line);">
            </div>
            <div class="field full">
                <label>Description</label>
                <textarea class="textarea" name="description">{{ old('description', $product->description) }}</textarea>
            </div>
            <div class="actions">
                <button class="btn primary" type="submit"><i class="ri-save-line"></i> Save Product</button>
                <a class="btn ghost" href="{{ route('products.index') }}">Cancel</a>
            </div>
        </form>
    </div>
@endsection
