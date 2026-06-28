@extends('layouts.app')

@section('title', 'Categories')

@section('content')
    @php use App\Support\Erp; @endphp

    <div class="page-head">
        <div>
            <h2>Category management</h2>
            <p>Organize clothes, handbags, cosmetics, shoes, jewellery, and accessories.</p>
        </div>
    </div>

    <div class="form-panel">
        <form method="POST" action="{{ route('categories.store') }}" class="form-grid">
            @csrf
            <div class="field">
                <label>Category name</label>
                <input class="input" name="category_name" value="{{ old('category_name') }}" required>
            </div>
            <div class="field">
                <label>Status</label>
                <select class="select" name="status" required>
                    <option>Active</option>
                    <option>Inactive</option>
                </select>
            </div>
            <div class="field full">
                <label>Description</label>
                <textarea class="textarea" name="description">{{ old('description') }}</textarea>
            </div>
            <div class="actions">
                <button class="btn primary" type="submit"><i class="ri-save-line"></i> Save Category</button>
            </div>
        </form>
    </div>

    <div class="table-wrap" style="margin-top:18px;">
        <form class="filter-bar" method="GET">
            <input class="input" name="search" value="{{ request('search') }}" placeholder="Search categories">
            <button class="btn ghost" type="submit"><i class="ri-search-line"></i> Search</button>
            <a class="btn ghost" href="{{ route('categories.index') }}"><i class="ri-refresh-line"></i> Reset</a>
        </form>
        <table class="data-table">
            <thead><tr><th>Name</th><th>Description</th><th>Products</th><th>Status</th><th>Actions</th></tr></thead>
            <tbody>
            @forelse($categories as $category)
                <tr>
                    <td><strong>{{ $category->category_name }}</strong></td>
                    <td>{{ $category->description ?? '-' }}</td>
                    <td>{{ $category->products_count }}</td>
                    <td><span class="badge {{ Erp::badgeClass($category->status) }}">{{ $category->status }}</span></td>
                    <td>
                        <details>
                            <summary>Edit</summary>
                            <form method="POST" action="{{ route('categories.update', $category) }}" class="compact-form">
                                @csrf
                                @method('PUT')
                                <div class="field">
                                    <label>Name</label>
                                    <input class="input" name="category_name" value="{{ $category->category_name }}" required>
                                </div>
                                <div class="field">
                                    <label>Status</label>
                                    <select class="select" name="status">
                                        <option @selected($category->status === 'Active')>Active</option>
                                        <option @selected($category->status === 'Inactive')>Inactive</option>
                                    </select>
                                </div>
                                <div class="field full">
                                    <label>Description</label>
                                    <textarea class="textarea" name="description">{{ $category->description }}</textarea>
                                </div>
                                <div class="actions">
                                    <button class="btn primary" type="submit"><i class="ri-save-line"></i> Update</button>
                                </div>
                            </form>
                        </details>
                        <form method="POST" action="{{ route('categories.destroy', $category) }}" data-confirm="Delete this category?" style="margin-top:8px;">
                            @csrf
                            @method('DELETE')
                            <button class="btn danger" type="submit"><i class="ri-delete-bin-line"></i> Delete</button>
                        </form>
                    </td>
                </tr>
            @empty
                <tr><td colspan="5">No categories found.</td></tr>
            @endforelse
            </tbody>
        </table>
        <div class="pagination">{{ $categories->links() }}</div>
    </div>
@endsection
