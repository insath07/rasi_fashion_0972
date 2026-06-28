<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Setting extends Model
{
    protected $fillable = [
        'shop_name',
        'shop_logo',
        'shop_address',
        'shop_phone',
        'shop_email',
        'currency',
        'low_stock_alert_limit',
        'invoice_footer_message',
        'theme_color',
    ];
}
