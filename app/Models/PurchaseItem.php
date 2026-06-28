<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class PurchaseItem extends Model
{
    protected $fillable = ['supplier_id', 'product_id', 'purchase_quantity', 'purchase_cost', 'purchase_date', 'note', 'created_by'];

    protected function casts(): array
    {
        return [
            'purchase_date' => 'date',
            'purchase_quantity' => 'integer',
            'purchase_cost' => 'decimal:2',
        ];
    }

    public function supplier(): BelongsTo
    {
        return $this->belongsTo(Supplier::class);
    }

    public function product(): BelongsTo
    {
        return $this->belongsTo(Product::class);
    }
}
