<?php

namespace App\Http\Controllers;

use App\Models\Product;
use App\Models\PurchaseItem;
use App\Models\Supplier;
use App\Services\InventoryService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\View\View;

class PurchaseItemController extends Controller
{
    public function index(Request $request): View
    {
        $purchases = PurchaseItem::with(['supplier', 'product'])
            ->when($request->search, function ($query, $search) {
                $query->whereHas('supplier', fn ($inner) => $inner->where('supplier_name', 'like', "%{$search}%"))
                    ->orWhereHas('product', fn ($inner) => $inner->where('product_name', 'like', "%{$search}%"));
            })
            ->latest()
            ->paginate(10)
            ->withQueryString();

        $suppliers = Supplier::where('status', 'Active')->orderBy('supplier_name')->get();
        $products = Product::where('status', 'Active')->orderBy('product_name')->get();

        return view('purchases.index', compact('purchases', 'suppliers', 'products'));
    }

    public function store(Request $request, InventoryService $inventory): RedirectResponse
    {
        $data = $request->validate([
            'supplier_id' => ['required', 'exists:suppliers,id'],
            'product_id' => ['required', 'exists:products,id'],
            'purchase_quantity' => ['required', 'integer', 'min:1'],
            'purchase_cost' => ['required', 'numeric', 'min:0'],
            'purchase_date' => ['required', 'date'],
            'note' => ['nullable', 'string'],
        ]);

        DB::transaction(function () use ($data, $inventory) {
            $purchase = PurchaseItem::create([...$data, 'created_by' => Auth::id()]);
            $inventory->adjust(
                Product::findOrFail($data['product_id']),
                (int) $data['purchase_quantity'],
                'purchase',
                'purchase',
                $purchase->id,
                'Purchase #' . $purchase->id . ' stock increase.'
            );
        });

        return back()->with('success', 'Purchase saved and stock increased.');
    }

    public function destroy(PurchaseItem $purchaseItem, InventoryService $inventory): RedirectResponse
    {
        DB::transaction(function () use ($purchaseItem, $inventory) {
            $inventory->adjust(
                $purchaseItem->product,
                -1 * $purchaseItem->purchase_quantity,
                'adjustment',
                'purchase',
                $purchaseItem->id,
                'Purchase #' . $purchaseItem->id . ' reversed.'
            );
            $purchaseItem->delete();
        });

        return back()->with('success', 'Purchase deleted and stock reversed.');
    }
}
