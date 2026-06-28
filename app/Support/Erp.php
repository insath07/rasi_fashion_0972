<?php

namespace App\Support;

use App\Models\Setting;
use Illuminate\Support\Facades\DB;
use Throwable;

class Erp
{
    public static function settings(): object
    {
        try {
            return Setting::query()->first() ?: Setting::query()->create(self::defaultSettings());
        } catch (Throwable) {
            return (object) ['shop_logo' => null, ...self::defaultSettings()];
        }
    }

    public static function money(float|int|string|null $amount): string
    {
        $currency = self::settings()->currency ?? 'LKR';

        return $currency . ' ' . number_format((float) $amount, 2);
    }

    public static function lowStockLimit(): int
    {
        return (int) (self::settings()->low_stock_alert_limit ?? 5);
    }

    public static function badgeClass(string $status): string
    {
        return match (strtolower($status)) {
            'active', 'paid', 'delivered', 'confirmed', 'packed' => 'success',
            'pending', 'partially paid', 'low stock' => 'warning',
            'inactive', 'unpaid', 'cancelled', 'out of stock' => 'danger',
            default => 'neutral',
        };
    }

    public static function stockText(int $quantity): string
    {
        if ($quantity <= 0) {
            return 'Out of stock';
        }

        if ($quantity <= self::lowStockLimit()) {
            return 'Low stock';
        }

        return 'In stock';
    }

    public static function productImage(?string $path): string
    {
        return $path ? asset('storage/' . ltrim($path, '/')) : asset('assets/img/product-placeholder.svg');
    }

    public static function logoUrl(?string $path): ?string
    {
        return $path ? asset('storage/' . ltrim($path, '/')) : null;
    }

    public static function tableExists(string $table): bool
    {
        try {
            return DB::getSchemaBuilder()->hasTable($table);
        } catch (Throwable) {
            return false;
        }
    }

    public static function defaultSettings(): array
    {
        return [
            'shop_name' => 'Rasi Fashion World',
            'shop_address' => 'No. 27, Fashion Street, Colombo, Sri Lanka',
            'shop_phone' => '+94 77 123 4567',
            'shop_email' => 'info@rasi.com',
            'currency' => 'LKR',
            'low_stock_alert_limit' => 5,
            'invoice_footer_message' => 'Thank you for shopping with Rasi Fashion World.',
            'theme_color' => '#2563eb',
        ];
    }
}
