<?php

namespace App\Http\Controllers;

use App\Models\InventoryLog;
use App\Models\Product;
use App\Services\InventoryService;
use App\Support\Erp;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Illuminate\View\View;

class InventoryController extends Controller
{
    public function index(Request $request): View
    {
        $lowLimit = Erp::lowStockLimit();
        $products = Product::with('category')
            ->when($request->search, function ($query, $search) {
                $query->where('product_name', 'like', "%{$search}%")
                    ->orWhere('brand', 'like', "%{$search}%");
            })
            ->when($request->stock === 'low', fn ($query) => $query->where('stock_quantity', '>', 0)->where('stock_quantity', '<=', $lowLimit))
            ->when($request->stock === 'out', fn ($query) => $query->where('stock_quantity', '<=', 0))
            ->orderBy('stock_quantity')
            ->paginate(10)
            ->withQueryString();

        $logs = InventoryLog::with('product')->latest()->limit(25)->get();
        $allProducts = Product::orderBy('product_name')->get();

        return view('inventory.index', compact('products', 'logs', 'allProducts'));
    }

    public function adjust(Request $request, InventoryService $inventory): RedirectResponse
    {
        $data = $request->validate([
            'product_id' => ['required', 'exists:products,id'],
            'quantity_change' => ['required', 'integer', Rule::notIn([0])],
            'note' => ['nullable', 'string'],
        ]);

        $product = Product::findOrFail($data['product_id']);
        $inventory->adjust(
            $product,
            (int) $data['quantity_change'],
            'adjustment',
            'manual',
            null,
            $data['note'] ?? 'Manual stock adjustment'
        );

        return back()->with('success', 'Stock adjusted successfully.');
    }
}
