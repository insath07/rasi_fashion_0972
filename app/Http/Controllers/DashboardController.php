<?php

namespace App\Http\Controllers;

use App\Models\Customer;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Product;
use App\Support\Erp;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\View\View;

class DashboardController extends Controller
{
    public function index(): View
    {
        $today = today();
        $monthStart = now()->startOfMonth();
        $lowLimit = Erp::lowStockLimit();

        $stats = [
            'totalProducts' => Product::count(),
            'totalCustomers' => Customer::count(),
            'totalOrders' => Order::count(),
            'todayOrders' => Order::whereDate('order_date', $today)->count(),
            'todaySales' => Order::whereDate('order_date', $today)->where('payment_status', 'Paid')->sum('grand_total'),
            'monthlySales' => Order::whereDate('order_date', '>=', $monthStart)->where('payment_status', 'Paid')->sum('grand_total'),
            'lowStock' => Product::where('stock_quantity', '>', 0)->where('stock_quantity', '<=', $lowLimit)->count(),
            'outOfStock' => Product::where('stock_quantity', '<=', 0)->count(),
            'pendingOrders' => Order::where('order_status', 'Pending')->count(),
            'completedOrders' => Order::where('order_status', 'Delivered')->count(),
        ];

        $recentOrders = Order::with('customer')->latest()->limit(6)->get();
        $recentCustomers = Customer::latest()->limit(5)->get();
        $topProducts = OrderItem::query()
            ->select('products.product_name', DB::raw('SUM(order_items.quantity) as sold'))
            ->join('products', 'products.id', '=', 'order_items.product_id')
            ->groupBy('products.product_name')
            ->orderByDesc('sold')
            ->limit(5)
            ->get();

        $salesLabels = [];
        $salesValues = [];
        for ($i = 5; $i >= 0; $i--) {
            $month = Carbon::now()->subMonths($i);
            $salesLabels[] = $month->format('M Y');
            $salesValues[] = (float) Order::whereYear('order_date', $month->year)
                ->whereMonth('order_date', $month->month)
                ->where('payment_status', 'Paid')
                ->sum('grand_total');
        }

        $statusRows = Order::select('order_status', DB::raw('COUNT(*) as total'))
            ->groupBy('order_status')
            ->pluck('total', 'order_status');

        $charts = [
            'sales' => ['labels' => $salesLabels, 'values' => $salesValues],
            'statuses' => [
                'labels' => ['Pending', 'Confirmed', 'Packed', 'Delivered', 'Cancelled'],
                'values' => [
                    (int) ($statusRows['Pending'] ?? 0),
                    (int) ($statusRows['Confirmed'] ?? 0),
                    (int) ($statusRows['Packed'] ?? 0),
                    (int) ($statusRows['Delivered'] ?? 0),
                    (int) ($statusRows['Cancelled'] ?? 0),
                ],
            ],
            'inventory' => [
                'labels' => ['Healthy', 'Low Stock', 'Out of Stock'],
                'values' => [
                    Product::where('stock_quantity', '>', $lowLimit)->count(),
                    $stats['lowStock'],
                    $stats['outOfStock'],
                ],
            ],
        ];

        return view('dashboard', compact('stats', 'recentOrders', 'recentCustomers', 'topProducts', 'charts'));
    }
}
