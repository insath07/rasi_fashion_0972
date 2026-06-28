<?php

namespace App\Http\Controllers;

use App\Models\Category;
use App\Models\Customer;
use App\Models\Order;
use App\Models\Payment;
use App\Models\Product;
use App\Services\OrderService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Schema;
use Illuminate\Validation\Rule;
use Illuminate\View\View;

class PosController extends Controller
{
    public function index(Request $request): View
    {
        $query = Product::query()->where('status', 'Active')->with('category');
        $hasBarcode = Schema::hasColumn('products', 'barcode');

        if ($request->filled('search')) {
            $search = trim($request->search);
            $query->where(function ($q) use ($search) {
                $q->where('product_name', 'like', "%{$search}%")
                    ->orWhere('brand', 'like', "%{$search}%");
            });
        }

        if ($hasBarcode && $request->filled('barcode')) {
            $query->where('barcode', $request->barcode);
        }

        if ($request->filled('category_id')) {
            $query->where('category_id', $request->category_id);
        }

        $products = $query->orderBy('product_name')->get();
        $categories = Category::orderBy('category_name')->get();
        $customers = Customer::orderBy('customer_name')->get();

        return view('pos.index', compact('products', 'categories', 'customers', 'hasBarcode'));
    }

    public function store(Request $request, OrderService $orders): RedirectResponse
    {
        $request->validate([
            'customer_id' => ['nullable', 'exists:customers,id'],
            'discount' => ['nullable', 'numeric', 'min:0'],
            'payment_method' => ['nullable', Rule::in(['Cash', 'Bank Transfer', 'Card', 'Online Payment'])],
            'cash_received' => ['nullable', 'numeric', 'min:0'],
            'tax_rate' => ['nullable', 'numeric', 'min:0', 'max:100'],
            'items.product_id' => ['required', 'array'],
            'items.product_id.*' => ['nullable', 'exists:products,id'],
            'items.quantity' => ['required', 'array'],
            'items.quantity.*' => ['nullable', 'integer', 'min:1'],
            'items.price' => ['required', 'array'],
            'items.price.*' => ['nullable', 'numeric', 'min:0'],
        ]);

        $items = $this->itemsFromRequest($request);
        $productIds = array_column($items, 'product_id');
        $products = Product::whereIn('id', $productIds)->get()->keyBy('id');

        foreach ($items as $item) {
            $product = $products->get($item['product_id']);
            if (!$product || $product->stock_quantity < $item['quantity']) {
                return back()->withInput()->withErrors(['items' => 'Insufficient stock for ' . ($product->product_name ?? 'selected product') . '.']);
            }
        }

        $taxRate = (float) ($request->input('tax_rate', 0) / 100);
        $discount = (float) ($request->input('discount', 0));
        $subtotal = array_sum(array_map(fn ($item) => (float) $item['price'] * (int) $item['quantity'], $items));
        $taxAmount = round($subtotal * $taxRate, 2);
        $grandTotal = max(0, $subtotal + $taxAmount - $discount);
        $cashReceived = (float) ($request->input('cash_received', 0));
        $paymentStatus = $cashReceived + 0.001 >= $grandTotal ? 'Paid' : 'Partially Paid';

        $customerId = $request->input('customer_id');
        if (empty($customerId)) {
            $customer = Customer::firstOrCreate(
                ['customer_name' => 'Walk-in Customer'],
                ['phone' => null, 'email' => null, 'address' => null, 'city' => null]
            );
            $customerId = $customer->id;
        }

        $order = $orders->create([
            'customer_id' => $customerId,
            'order_date' => now()->toDateString(),
            'discount' => $discount,
            'delivery_charge' => 0,
            'order_status' => 'Confirmed',
            'payment_status' => $paymentStatus,
            'payment_method' => $request->input('payment_method', 'Cash'),
            'notes' => 'POS sale. Tax ' . $taxRate * 100 . '% | Cash received ' . number_format($cashReceived, 2),
        ], $items);

        Payment::create([
            'order_id' => $order->id,
            'customer_id' => $customerId,
            'payment_date' => now()->toDateString(),
            'payment_method' => $request->input('payment_method', 'Cash'),
            'amount' => min($cashReceived, $grandTotal),
            'payment_status' => $paymentStatus,
            'note' => 'POS payment received.',
            'created_by' => auth()->id(),
        ]);

        return redirect()->route('pos.receipt', $order)->with('success', 'Sale completed successfully.');
    }

    public function receipt(Order $order): View
    {
        $order->load(['customer', 'items.product']);

        return view('pos.receipt', compact('order'));
    }

    private function itemsFromRequest(Request $request): array
    {
        $productIds = $request->input('items.product_id', []);
        $quantities = $request->input('items.quantity', []);
        $prices = $request->input('items.price', []);
        $items = [];

        foreach ($productIds as $index => $productId) {
            if (empty($productId) || empty($quantities[$index])) {
                continue;
            }

            $items[] = [
                'product_id' => $productId,
                'quantity' => (int) $quantities[$index],
                'price' => (float) ($prices[$index] ?? 0),
            ];
        }

        return $items;
    }
}
