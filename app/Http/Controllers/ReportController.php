<?php

namespace App\Http\Controllers;

use App\Models\Customer;
use App\Models\Order;
use App\Models\Payment;
use App\Models\Product;
use App\Support\Erp;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\View\View;
use Symfony\Component\HttpFoundation\StreamedResponse;

class ReportController extends Controller
{
    public function index(Request $request): View
    {
        $report = $this->buildReport($request);

        return view('reports.index', $report);
    }

    public function export(Request $request): StreamedResponse
    {
        $report = $this->buildReport($request);
        $filename = 'rasi-' . $report['type'] . '-report-' . now()->format('Ymd-His') . '.csv';

        return response()->streamDownload(function () use ($report) {
            $handle = fopen('php://output', 'w');
            fputcsv($handle, $report['columns']);
            foreach ($report['rows'] as $row) {
                fputcsv($handle, $row);
            }
            fclose($handle);
        }, $filename, ['Content-Type' => 'text/csv']);
    }

    private function buildReport(Request $request): array
    {
        $type = $request->input('type', 'daily_sales');
        $start = $request->input('start_date', now()->startOfMonth()->toDateString());
        $end = $request->input('end_date', now()->toDateString());
        $search = trim((string) $request->input('search'));

        return match ($type) {
            'weekly_sales' => $this->salesReport($type, $start, $end, 'YEARWEEK(order_date, 1)', 'Week'),
            'monthly_sales' => $this->salesReport($type, $start, $end, "DATE_FORMAT(order_date, '%Y-%m')", 'Month'),
            'products' => $this->productsReport($search),
            'customers' => $this->customersReport($search),
            'stock' => $this->stockReport($search, false),
            'low_stock' => $this->stockReport($search, true),
            'orders' => $this->ordersReport($start, $end, $search),
            'payments' => $this->paymentsReport($start, $end, $search),
            default => $this->salesReport('daily_sales', $start, $end, 'DATE(order_date)', 'Date'),
        };
    }

    private function salesReport(string $type, string $start, string $end, string $groupExpression, string $firstColumn): array
    {
        $rows = Order::query()
            ->selectRaw("{$groupExpression} as period, COUNT(*) as orders_count, SUM(grand_total) as sales_total")
            ->whereBetween('order_date', [$start, $end])
            ->where('order_status', '!=', 'Cancelled')
            ->groupBy('period')
            ->orderBy('period')
            ->get()
            ->map(fn ($row) => [
                (string) $row->period,
                (int) $row->orders_count,
                Erp::money($row->sales_total),
            ])
            ->all();

        $rawTotals = Order::whereBetween('order_date', [$start, $end])->where('order_status', '!=', 'Cancelled');

        return [
            'type' => $type,
            'title' => str_replace('_', ' ', ucfirst($type)),
            'columns' => [$firstColumn, 'Orders', 'Sales'],
            'rows' => $rows,
            'summary' => [
                'Total Orders' => $rawTotals->count(),
                'Total Sales' => Erp::money((clone $rawTotals)->sum('grand_total')),
                'Date Range' => $start . ' to ' . $end,
            ],
            'chart' => [
                'labels' => array_column($rows, 0),
                'values' => array_map(fn ($row) => (float) str_replace([Erp::settings()->currency, ',', ' '], '', $row[2]), $rows),
            ],
            'start' => $start,
            'end' => $end,
            'search' => '',
        ];
    }

    private function productsReport(string $search): array
    {
        $products = Product::with('category')
            ->when($search, fn ($query) => $query->where('product_name', 'like', "%{$search}%")->orWhere('brand', 'like', "%{$search}%"))
            ->orderBy('product_name')
            ->get();

        $rows = $products->map(fn ($product) => [
            $product->product_name,
            $product->category?->category_name ?? '-',
            $product->brand ?? '-',
            Erp::money($product->price),
            $product->stock_quantity,
            $product->status,
        ])->all();

        return $this->standardReport('products', 'Product List Report', ['Product', 'Category', 'Brand', 'Price', 'Stock', 'Status'], $rows, [
            'Products' => $products->count(),
            'Inventory Units' => $products->sum('stock_quantity'),
            'Inventory Value' => Erp::money($products->sum(fn ($product) => $product->stock_quantity * (float) $product->price)),
        ], $search);
    }

    private function customersReport(string $search): array
    {
        $customers = Customer::withCount('orders')
            ->when($search, fn ($query) => $query->where('customer_name', 'like', "%{$search}%")->orWhere('phone', 'like', "%{$search}%"))
            ->orderBy('customer_name')
            ->get();

        $rows = $customers->map(fn ($customer) => [
            $customer->customer_name,
            $customer->phone ?? '-',
            $customer->email ?? '-',
            $customer->city ?? '-',
            $customer->orders_count,
        ])->all();

        return $this->standardReport('customers', 'Customer List Report', ['Customer', 'Phone', 'Email', 'City', 'Orders'], $rows, [
            'Customers' => $customers->count(),
            'With Orders' => $customers->where('orders_count', '>', 0)->count(),
            'Search' => $search ?: 'All',
        ], $search);
    }

    private function stockReport(string $search, bool $lowOnly): array
    {
        $lowLimit = Erp::lowStockLimit();
        $products = Product::with('category')
            ->when($search, fn ($query) => $query->where('product_name', 'like', "%{$search}%")->orWhere('brand', 'like', "%{$search}%"))
            ->when($lowOnly, fn ($query) => $query->where('stock_quantity', '<=', $lowLimit))
            ->orderBy('stock_quantity')
            ->get();

        $rows = $products->map(fn ($product) => [
            $product->product_name,
            $product->category?->category_name ?? '-',
            $product->stock_quantity,
            Erp::stockText($product->stock_quantity),
            Erp::money($product->price),
        ])->all();

        return $this->standardReport($lowOnly ? 'low_stock' : 'stock', $lowOnly ? 'Low Stock Report' : 'Stock Availability Report', ['Product', 'Category', 'Stock', 'Stock Status', 'Selling Price'], $rows, [
            'Items' => $products->count(),
            'Low Stock Limit' => $lowLimit,
            'Out of Stock' => $products->where('stock_quantity', '<=', 0)->count(),
        ], $search);
    }

    private function ordersReport(string $start, string $end, string $search): array
    {
        $orders = Order::with('customer')
            ->whereBetween('order_date', [$start, $end])
            ->when($search, fn ($query) => $query->whereHas('customer', fn ($inner) => $inner->where('customer_name', 'like', "%{$search}%")))
            ->latest()
            ->get();

        $rows = $orders->map(fn ($order) => [
            '#' . $order->id,
            $order->order_date->format('Y-m-d'),
            $order->customer->customer_name,
            Erp::money($order->grand_total),
            $order->order_status,
            $order->payment_status,
        ])->all();

        return $this->standardReport('orders', 'Order Report', ['Invoice', 'Date', 'Customer', 'Grand Total', 'Order Status', 'Payment Status'], $rows, [
            'Orders' => $orders->count(),
            'Grand Total' => Erp::money($orders->sum('grand_total')),
            'Pending' => $orders->where('order_status', 'Pending')->count(),
        ], $search, $start, $end);
    }

    private function paymentsReport(string $start, string $end, string $search): array
    {
        $payments = Payment::with('customer')
            ->whereBetween('payment_date', [$start, $end])
            ->when($search, fn ($query) => $query->whereHas('customer', fn ($inner) => $inner->where('customer_name', 'like', "%{$search}%")))
            ->latest()
            ->get();

        $rows = $payments->map(fn ($payment) => [
            '#' . $payment->id,
            $payment->payment_date->format('Y-m-d'),
            $payment->customer?->customer_name ?? '-',
            $payment->payment_method,
            Erp::money($payment->amount),
            $payment->payment_status,
        ])->all();

        return $this->standardReport('payments', 'Payment Report', ['Payment ID', 'Date', 'Customer', 'Method', 'Amount', 'Status'], $rows, [
            'Payments' => $payments->count(),
            'Total Paid' => Erp::money($payments->sum('amount')),
            'Date Range' => $start . ' to ' . $end,
        ], $search, $start, $end);
    }

    private function standardReport(string $type, string $title, array $columns, array $rows, array $summary, string $search, ?string $start = null, ?string $end = null): array
    {
        return [
            'type' => $type,
            'title' => $title,
            'columns' => $columns,
            'rows' => $rows,
            'summary' => $summary,
            'chart' => [
                'labels' => array_slice(array_map(fn ($row) => (string) $row[0], $rows), 0, 8),
                'values' => array_slice(array_map(fn ($row) => is_numeric($row[count($row) - 1]) ? (float) $row[count($row) - 1] : 1, $rows), 0, 8),
            ],
            'start' => $start ?? now()->startOfMonth()->toDateString(),
            'end' => $end ?? now()->toDateString(),
            'search' => $search,
        ];
    }
}
