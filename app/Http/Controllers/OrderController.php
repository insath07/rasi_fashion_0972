<?php

namespace App\Http\Controllers;

use App\Models\Customer;
use App\Models\Order;
use App\Models\Product;
use App\Services\OrderService;
use App\Support\Erp;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Illuminate\View\View;

class OrderController extends Controller
{
    public function index(Request $request): View
    {
        $orders = Order::with('customer')
            ->when($request->search, function ($query, $search) {
                $query->where('id', $search)
                    ->orWhereHas('customer', fn ($inner) => $inner->where('customer_name', 'like', "%{$search}%")
                        ->orWhere('phone', 'like', "%{$search}%"));
            })
            ->when($request->order_status, fn ($query, $status) => $query->where('order_status', $status))
            ->when($request->payment_status, fn ($query, $status) => $query->where('payment_status', $status))
            ->latest()
            ->paginate(10)
            ->withQueryString();

        return view('orders.index', compact('orders'));
    }

    public function create(): View
    {
        return view('orders.form', $this->formData(new Order()));
    }

    public function store(Request $request, OrderService $orders): RedirectResponse
    {
        $data = $this->validated($request);
        $order = $orders->create($data, $this->itemsFromRequest($request));

        return redirect()->route('orders.show', $order)->with('success', 'Order saved successfully.');
    }

    public function show(Order $order): View
    {
        $order->load(['customer', 'items.product.category', 'payments']);

        return view('orders.show', compact('order'));
    }

    public function edit(Order $order): View
    {
        $order->load('items');

        return view('orders.form', $this->formData($order));
    }

    public function update(Request $request, Order $order, OrderService $orders): RedirectResponse
    {
        $data = $this->validated($request);
        $orders->update($order, $data, $this->itemsFromRequest($request));

        return redirect()->route('orders.show', $order)->with('success', 'Order updated successfully.');
    }

    public function invoice(Order $order): View
    {
        $order->load(['customer', 'items.product', 'payments']);
        $settings = Erp::settings();

        return view('orders.invoice', compact('order', 'settings'));
    }

    public function downloadInvoice(Order $order)
    {
        $html = $this->invoice($order)->render();

        return response($html, 200, [
            'Content-Type' => 'text/html',
            'Content-Disposition' => 'attachment; filename="rasi-invoice-' . $order->id . '.html"',
        ]);
    }

    private function formData(Order $order): array
    {
        return [
            'order' => $order,
            'customers' => Customer::orderBy('customer_name')->get(),
            'products' => Product::where('status', 'Active')->orderBy('product_name')->get(),
            'statuses' => ['Pending', 'Confirmed', 'Packed', 'Delivered', 'Cancelled'],
            'paymentStatuses' => ['Unpaid', 'Paid', 'Partially Paid'],
            'paymentMethods' => ['Cash', 'Bank Transfer', 'Card', 'Online Payment'],
        ];
    }

    private function validated(Request $request): array
    {
        return $request->validate([
            'customer_id' => ['required', 'exists:customers,id'],
            'order_date' => ['required', 'date'],
            'discount' => ['nullable', 'numeric', 'min:0'],
            'delivery_charge' => ['nullable', 'numeric', 'min:0'],
            'order_status' => ['required', Rule::in(['Pending', 'Confirmed', 'Packed', 'Delivered', 'Cancelled'])],
            'payment_status' => ['required', Rule::in(['Unpaid', 'Paid', 'Partially Paid'])],
            'payment_method' => ['nullable', Rule::in(['Cash', 'Bank Transfer', 'Card', 'Online Payment'])],
            'notes' => ['nullable', 'string'],
            'items.product_id' => ['required', 'array'],
            'items.product_id.*' => ['nullable', 'exists:products,id'],
            'items.quantity' => ['required', 'array'],
            'items.quantity.*' => ['nullable', 'integer', 'min:1'],
            'items.price' => ['required', 'array'],
            'items.price.*' => ['nullable', 'numeric', 'min:0'],
        ]);
    }

    private function itemsFromRequest(Request $request): array
    {
        $productIds = $request->input('items.product_id', []);
        $quantities = $request->input('items.quantity', []);
        $prices = $request->input('items.price', []);
        $items = [];

        foreach ($productIds as $index => $productId) {
            $items[] = [
                'product_id' => $productId,
                'quantity' => $quantities[$index] ?? null,
                'price' => $prices[$index] ?? null,
            ];
        }

        return $items;
    }
}
