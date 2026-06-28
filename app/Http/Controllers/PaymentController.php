<?php

namespace App\Http\Controllers;

use App\Models\Order;
use App\Models\Payment;
use App\Services\OrderService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Validation\Rule;
use Illuminate\View\View;

class PaymentController extends Controller
{
    public function index(Request $request): View
    {
        $payments = Payment::with(['order.customer', 'customer'])
            ->when($request->search, function ($query, $search) {
                $query->where('payment_method', 'like', "%{$search}%")
                    ->orWhereHas('customer', fn ($inner) => $inner->where('customer_name', 'like', "%{$search}%"))
                    ->orWhereHas('order.customer', fn ($inner) => $inner->where('customer_name', 'like', "%{$search}%"));
            })
            ->latest()
            ->paginate(10)
            ->withQueryString();

        $orders = Order::with('customer')->latest()->limit(100)->get();

        return view('payments.index', compact('payments', 'orders'));
    }

    public function store(Request $request, OrderService $orders): RedirectResponse
    {
        $data = $request->validate([
            'order_id' => ['required', 'exists:orders,id'],
            'payment_date' => ['required', 'date'],
            'payment_method' => ['required', Rule::in(['Cash', 'Bank Transfer', 'Card', 'Online Payment'])],
            'amount' => ['required', 'numeric', 'min:0.01'],
            'payment_status' => ['required', Rule::in(['Paid', 'Partially Paid'])],
            'note' => ['nullable', 'string'],
        ]);

        $order = Order::findOrFail($data['order_id']);
        Payment::create([
            ...$data,
            'customer_id' => $order->customer_id,
            'created_by' => Auth::id(),
        ]);
        $orders->syncPaymentStatus($order->fresh('payments'));

        return back()->with('success', 'Payment recorded successfully.');
    }

    public function destroy(Payment $payment, OrderService $orders): RedirectResponse
    {
        $order = $payment->order;
        $payment->delete();

        if ($order) {
            $orders->syncPaymentStatus($order->fresh('payments'));
        }

        return back()->with('success', 'Payment deleted successfully.');
    }
}
