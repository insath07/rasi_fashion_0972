@extends('layouts.app')

@section('title', 'Customers')

@section('content')
    <div class="page-head">
        <div>
            <h2>Customer Management</h2>
            <p>Store customer contact information, purchase history, and communication details in a structured business view.</p>
        </div>
    </div>

    <div class="form-panel">
        <form method="POST" action="{{ route('customers.store') }}" class="form-grid">
            @csrf
            <div class="field"><label>Customer name</label><input class="input" name="customer_name" value="{{ old('customer_name') }}" required></div>
            <div class="field"><label>Phone</label><input class="input" name="phone" value="{{ old('phone') }}"></div>
            <div class="field"><label>Email</label><input class="input" type="email" name="email" value="{{ old('email') }}"></div>
            <div class="field"><label>City</label><input class="input" name="city" value="{{ old('city') }}"></div>
            <div class="field full"><label>Address</label><textarea class="textarea" name="address">{{ old('address') }}</textarea></div>
            <div class="actions"><button class="btn primary" type="submit"><i class="ri-save-line"></i> Save Customer</button></div>
        </form>
    </div>

    <div class="table-wrap" style="margin-top:18px;">
        <form class="filter-bar" method="GET">
            <input class="input" name="search" value="{{ request('search') }}" placeholder="Search name, phone, city">
            <button class="btn ghost" type="submit"><i class="ri-search-line"></i> Search</button>
            <a class="btn ghost" href="{{ route('customers.index') }}"><i class="ri-refresh-line"></i> Reset</a>
        </form>
        <table class="data-table">
            <thead><tr><th>Customer</th><th>Contact</th><th>Address</th><th>Orders</th><th>Actions</th></tr></thead>
            <tbody>
            @forelse($customers as $customer)
                <tr>
                    <td><strong>{{ $customer->customer_name }}</strong><br><span class="muted">{{ $customer->city ?? '-' }}</span></td>
                    <td>{{ $customer->phone ?? '-' }}<br><span class="muted">{{ $customer->email ?? '-' }}</span></td>
                    <td>{{ $customer->address ?? '-' }}</td>
                    <td>{{ $customer->orders_count }}</td>
                    <td>
                        <div class="inline-actions">
                            <a class="btn ghost" href="{{ route('customers.show', $customer) }}"><i class="ri-eye-line"></i> History</a>
                        </div>
                        <details style="margin-top:8px;">
                            <summary>Edit</summary>
                            <form method="POST" action="{{ route('customers.update', $customer) }}" class="compact-form">
                                @csrf
                                @method('PUT')
                                <div class="field"><label>Name</label><input class="input" name="customer_name" value="{{ $customer->customer_name }}" required></div>
                                <div class="field"><label>Phone</label><input class="input" name="phone" value="{{ $customer->phone }}"></div>
                                <div class="field"><label>Email</label><input class="input" type="email" name="email" value="{{ $customer->email }}"></div>
                                <div class="field"><label>City</label><input class="input" name="city" value="{{ $customer->city }}"></div>
                                <div class="field full"><label>Address</label><textarea class="textarea" name="address">{{ $customer->address }}</textarea></div>
                                <div class="actions"><button class="btn primary" type="submit"><i class="ri-save-line"></i> Update</button></div>
                            </form>
                        </details>
                        @if(auth()->user()->role === 'admin')
                            <form method="POST" action="{{ route('customers.destroy', $customer) }}" data-confirm="Delete this customer?" style="margin-top:8px;">
                                @csrf
                                @method('DELETE')
                                <button class="btn danger" type="submit"><i class="ri-delete-bin-line"></i> Delete</button>
                            </form>
                        @endif
                    </td>
                </tr>
            @empty
                <tr><td colspan="5">No customers found.</td></tr>
            @endforelse
            </tbody>
        </table>
        <div class="pagination">{{ $customers->links() }}</div>
    </div>
@endsection
