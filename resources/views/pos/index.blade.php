@extends('layouts.app')

@section('title', 'Point of Sale')

@section('content')
    @php use App\Support\Erp; @endphp

    <div class="page-head">
        <div>
            <div class="page-breadcrumb"><span>Operations</span><i class="ri-arrow-right-s-line"></i><span>Point of Sale</span></div>
            <h2>Point of Sale</h2>
            <p>Fast checkout, product search, and receipt-ready sales for cashier operations.</p>
        </div>
    </div>

    <div class="pos-layout">
        <div class="pos-catalog">
            <div class="card pos-toolbar">
                <form method="GET" action="{{ route('pos.index') }}" class="pos-filter-form">
                    <div class="field">
                        <label>Search products</label>
                        <input class="input" type="text" name="search" value="{{ request('search') }}" placeholder="Product name or brand">
                    </div>
                    <div class="field">
                        <label>Category</label>
                        <select class="select" name="category_id">
                            <option value="">All Categories</option>
                            @foreach($categories as $category)
                                <option value="{{ $category->id }}" {{ request('category_id') == $category->id ? 'selected' : '' }}>{{ $category->category_name }}</option>
                            @endforeach
                        </select>
                    </div>
                    @if($hasBarcode)
                        <div class="field">
                            <label>Barcode</label>
                            <input class="input" type="text" name="barcode" value="{{ request('barcode') }}" placeholder="Scan or enter SKU">
                        </div>
                    @endif
                    <div class="field field-actions">
                        <button class="btn primary" type="submit"><i class="ri-search-line"></i> Search</button>
                        <a class="btn ghost" href="{{ route('pos.index') }}"><i class="ri-refresh-line"></i> Reset</a>
                    </div>
                </form>
            </div>

            <div class="product-grid pos-products">
                @forelse($products as $product)
                    <article class="product-card pos-product-card">
                        <img src="{{ Erp::productImage($product->image) }}" alt="{{ $product->product_name }}">
                        <div class="product-card-body">
                            <div>
                                <h3>{{ $product->product_name }}</h3>
                                <span class="muted">{{ $product->category?->category_name ?? '-' }}</span>
                            </div>
                            <div class="toolbar">
                                <span class="money">{{ Erp::money($product->price) }}</span>
                                <span class="badge {{ Erp::badgeClass(Erp::stockText($product->stock_quantity)) }}">{{ $product->stock_quantity }} in stock</span>
                            </div>
                            <button class="btn primary" type="button" data-add-pos-item data-product-id="{{ $product->id }}" data-product-name="{{ $product->product_name }}" data-product-price="{{ $product->price }}"><i class="ri-add-circle-line"></i> Add</button>
                        </div>
                    </article>
                @empty
                    <div class="card">No products are currently available for checkout.</div>
                @endforelse
            </div>
        </div>

        <div class="pos-checkout card">
            <div class="pos-checkout-head">
                <div>
                    <h3>Current Sale</h3>
                    <p class="muted">Cashier checkout</p>
                </div>
                <span class="badge neutral">Live Cart</span>
            </div>

            <form method="POST" action="{{ route('pos.store') }}" id="posForm">
                @csrf
                <div class="field">
                    <label>Customer</label>
                    <select class="select" name="customer_id">
                        <option value="">Walk-in Customer</option>
                        @foreach($customers as $customer)
                            <option value="{{ $customer->id }}">{{ $customer->customer_name }}</option>
                        @endforeach
                    </select>
                </div>

                <div class="field">
                    <label>Payment Method</label>
                    <select class="select" name="payment_method">
                        <option value="Cash">Cash</option>
                        <option value="Card">Card</option>
                        <option value="Bank Transfer">Bank Transfer</option>
                        <option value="Online Payment">Online Payment</option>
                    </select>
                </div>

                <div class="pos-cart" id="posCart">
                    <div class="pos-empty">No items added yet.</div>
                </div>

                <div class="field">
                    <label>Discount</label>
                    <input class="input" type="number" name="discount" min="0" step="0.01" value="0">
                </div>
                <div class="field">
                    <label>Tax Rate (%)</label>
                    <input class="input" type="number" name="tax_rate" min="0" max="100" step="0.01" value="0">
                </div>
                <div class="field">
                    <label>Cash Received</label>
                    <input class="input" type="number" name="cash_received" min="0" step="0.01" value="0">
                </div>

                <div class="pos-summary">
                    <div class="total-row"><span>Subtotal</span><strong id="posSubtotal">0.00</strong></div>
                    <div class="total-row"><span>Tax</span><strong id="posTax">0.00</strong></div>
                    <div class="total-row"><span>Discount</span><strong id="posDiscount">0.00</strong></div>
                    <div class="total-row grand"><span>Grand Total</span><strong id="posGrandTotal">0.00</strong></div>
                    <div class="total-row"><span>Balance</span><strong id="posBalance">0.00</strong></div>
                </div>

                <div class="pos-actions">
                    <button class="btn primary" type="submit"><i class="ri-check-double-line"></i> Complete Sale</button>
                    <button class="btn ghost" type="reset" id="posReset"><i class="ri-refresh-line"></i> Reset</button>
                </div>
            </form>
        </div>
    </div>
@endsection

@push('scripts')
<script>
    (function () {
        const cart = document.getElementById('posCart');
        const form = document.getElementById('posForm');
        const subtotalEl = document.getElementById('posSubtotal');
        const taxEl = document.getElementById('posTax');
        const discountEl = document.getElementById('posDiscount');
        const grandEl = document.getElementById('posGrandTotal');
        const balanceEl = document.getElementById('posBalance');
        const discountInput = form.querySelector('input[name="discount"]');
        const taxInput = form.querySelector('input[name="tax_rate"]');
        const cashInput = form.querySelector('input[name="cash_received"]');
        const state = [];

        function formatCurrency(value) {
            return Number(value).toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });
        }

        function renderCart() {
            if (!state.length) {
                cart.innerHTML = '<div class="pos-empty">No items added yet.</div>';
            } else {
                cart.innerHTML = state.map((item) => `
                    <div class="pos-cart-item">
                        <div>
                            <strong>${item.name}</strong>
                            <p class="muted">${formatCurrency(item.price)} each</p>
                        </div>
                        <div class="pos-cart-controls">
                            <button type="button" class="icon-btn" data-decrease-item data-item-id="${item.id}" title="Decrease quantity"><i class="ri-subtract-line"></i></button>
                            <span>${item.quantity}</span>
                            <button type="button" class="icon-btn" data-increase-item data-item-id="${item.id}" title="Increase quantity"><i class="ri-add-line"></i></button>
                        </div>
                        <div class="pos-cart-total">${formatCurrency(item.price * item.quantity)}</div>
                        <button type="button" class="icon-btn danger" data-remove-item data-item-id="${item.id}" title="Remove"><i class="ri-close-line"></i></button>
                        <input type="hidden" name="items[product_id][]" value="${item.id}">
                        <input type="hidden" name="items[quantity][]" value="${item.quantity}">
                        <input type="hidden" name="items[price][]" value="${item.price}">
                    </div>
                `).join('');
            }
            updateSummary();
        }

        function updateSummary() {
            const subtotal = state.reduce((sum, item) => sum + (item.price * item.quantity), 0);
            const tax = subtotal * (Number(taxInput.value || 0) / 100);
            const discount = Number(discountInput.value || 0);
            const grand = Math.max(0, subtotal + tax - discount);
            const balance = Number(cashInput.value || 0) - grand;
            subtotalEl.textContent = formatCurrency(subtotal);
            taxEl.textContent = formatCurrency(tax);
            discountEl.textContent = formatCurrency(discount);
            grandEl.textContent = formatCurrency(grand);
            balanceEl.textContent = formatCurrency(balance);
        }

        document.querySelectorAll('[data-add-pos-item]').forEach((button) => {
            button.addEventListener('click', function () {
                const id = this.dataset.productId;
                const name = this.dataset.productName;
                const price = Number(this.dataset.productPrice || 0);
                const existing = state.find((item) => item.id === id);
                if (existing) {
                    existing.quantity += 1;
                } else {
                    state.push({ id, name, price, quantity: 1 });
                }
                renderCart();
            });
        });

        cart.addEventListener('click', function (event) {
            const target = event.target.closest('button');
            if (!target) return;
            const id = target.dataset.itemId;
            if (target.dataset.removeItem) {
                const index = state.findIndex((item) => item.id === id);
                if (index > -1) state.splice(index, 1);
            } else if (target.dataset.increaseItem) {
                const item = state.find((entry) => entry.id === id);
                if (item) item.quantity += 1;
            } else if (target.dataset.decreaseItem) {
                const item = state.find((entry) => entry.id === id);
                if (item) {
                    item.quantity -= 1;
                    if (item.quantity <= 0) {
                        const index = state.findIndex((entry) => entry.id === id);
                        if (index > -1) state.splice(index, 1);
                    }
                }
            }
            renderCart();
        });

        [discountInput, taxInput, cashInput].forEach((input) => input.addEventListener('input', updateSummary));

        form.addEventListener('submit', function (event) {
            if (!state.length) {
                event.preventDefault();
                alert('Please add at least one product before completing the sale.');
            }
        });

        document.getElementById('posReset').addEventListener('click', function () {
            state.splice(0, state.length);
            renderCart();
        });

        renderCart();
    })();
</script>
@endpush
