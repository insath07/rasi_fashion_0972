@extends('layouts.app')

@section('title', 'Suppliers')

@section('content')
    @php use App\Support\Erp; @endphp
    <div class="page-head">
        <div>
            <h2>Supplier management</h2>
            <p>Track suppliers for clothes, cosmetics, accessories, and fashion stock.</p>
        </div>
    </div>

    <div class="form-panel">
        <form method="POST" action="{{ route('suppliers.store') }}" class="form-grid">
            @csrf
            <div class="field"><label>Supplier name</label><input class="input" name="supplier_name" required></div>
            <div class="field"><label>Company name</label><input class="input" name="company_name"></div>
            <div class="field"><label>Phone</label><input class="input" name="phone"></div>
            <div class="field"><label>Email</label><input class="input" type="email" name="email"></div>
            <div class="field"><label>Product type</label><input class="input" name="product_type"></div>
            <div class="field"><label>Status</label><select class="select" name="status"><option>Active</option><option>Inactive</option></select></div>
            <div class="field full"><label>Address</label><textarea class="textarea" name="address"></textarea></div>
            <div class="actions"><button class="btn primary" type="submit"><i class="ri-save-line"></i> Save Supplier</button></div>
        </form>
    </div>

    <div class="table-wrap" style="margin-top:18px;">
        <form class="filter-bar" method="GET">
            <input class="input" name="search" value="{{ request('search') }}" placeholder="Search suppliers">
            <button class="btn ghost" type="submit"><i class="ri-search-line"></i> Search</button>
            <a class="btn ghost" href="{{ route('suppliers.index') }}"><i class="ri-refresh-line"></i> Reset</a>
        </form>
        <table class="data-table">
            <thead><tr><th>Supplier</th><th>Contact</th><th>Product Type</th><th>Purchases</th><th>Status</th><th>Actions</th></tr></thead>
            <tbody>
            @forelse($suppliers as $supplier)
                <tr>
                    <td><strong>{{ $supplier->supplier_name }}</strong><br><span class="muted">{{ $supplier->company_name ?? '-' }}</span></td>
                    <td>{{ $supplier->phone ?? '-' }}<br><span class="muted">{{ $supplier->email ?? '-' }}</span></td>
                    <td>{{ $supplier->product_type ?? '-' }}</td>
                    <td>{{ $supplier->purchases_count }}</td>
                    <td><span class="badge {{ Erp::badgeClass($supplier->status) }}">{{ $supplier->status }}</span></td>
                    <td>
                        <details>
                            <summary>Edit</summary>
                            <form method="POST" action="{{ route('suppliers.update', $supplier) }}" class="compact-form">
                                @csrf
                                @method('PUT')
                                <div class="field"><label>Name</label><input class="input" name="supplier_name" value="{{ $supplier->supplier_name }}" required></div>
                                <div class="field"><label>Company</label><input class="input" name="company_name" value="{{ $supplier->company_name }}"></div>
                                <div class="field"><label>Phone</label><input class="input" name="phone" value="{{ $supplier->phone }}"></div>
                                <div class="field"><label>Email</label><input class="input" type="email" name="email" value="{{ $supplier->email }}"></div>
                                <div class="field"><label>Type</label><input class="input" name="product_type" value="{{ $supplier->product_type }}"></div>
                                <div class="field"><label>Status</label><select class="select" name="status"><option @selected($supplier->status === 'Active')>Active</option><option @selected($supplier->status === 'Inactive')>Inactive</option></select></div>
                                <div class="field full"><label>Address</label><textarea class="textarea" name="address">{{ $supplier->address }}</textarea></div>
                                <div class="actions"><button class="btn primary" type="submit"><i class="ri-save-line"></i> Update</button></div>
                            </form>
                        </details>
                        <form method="POST" action="{{ route('suppliers.destroy', $supplier) }}" data-confirm="Delete this supplier?" style="margin-top:8px;">
                            @csrf
                            @method('DELETE')
                            <button class="btn danger" type="submit"><i class="ri-delete-bin-line"></i> Delete</button>
                        </form>
                    </td>
                </tr>
            @empty
                <tr><td colspan="6">No suppliers found.</td></tr>
            @endforelse
            </tbody>
        </table>
        <div class="pagination">{{ $suppliers->links() }}</div>
    </div>
@endsection
