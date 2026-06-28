<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Supplier extends Model
{
    protected $fillable = ['supplier_name', 'phone', 'email', 'address', 'company_name', 'product_type', 'status'];

    public function purchases(): HasMany
    {
        return $this->hasMany(PurchaseItem::class);
    }
}
