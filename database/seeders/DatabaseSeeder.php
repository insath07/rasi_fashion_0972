<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        $now = now();

        $adminId = DB::table('users')->insertGetId([
            'name' => 'Rasi Fashion Owner',
            'email' => 'admin@rasi.com',
            'password' => Hash::make('password'),
            'role' => 'admin',
            'status' => 'active',
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        DB::table('users')->insert([
            'name' => 'Rasi Staff',
            'email' => 'staff@rasi.com',
            'password' => Hash::make('password'),
            'role' => 'staff',
            'status' => 'active',
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        DB::table('settings')->insert([
            'shop_name' => 'Rasi Fashion World',
            'shop_address' => 'No. 27, Fashion Street, Colombo, Sri Lanka',
            'shop_phone' => '+94 77 123 4567',
            'shop_email' => 'info@rasi.com',
            'currency' => 'LKR',
            'low_stock_alert_limit' => 5,
            'invoice_footer_message' => 'Thank you for shopping with Rasi Fashion World.',
            'theme_color' => '#2563eb',
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        $categories = [];
        foreach (['Clothes', 'Handbags', 'Cosmetics', 'Shoes', 'Jewellery', 'Accessories'] as $name) {
            $categories[$name] = DB::table('categories')->insertGetId([
                'category_name' => $name,
                'description' => $name . ' collection for online fashion orders.',
                'status' => 'Active',
                'created_at' => $now,
                'updated_at' => $now,
            ]);
        }

        $supplierId = DB::table('suppliers')->insertGetId([
            'supplier_name' => 'Luxe Style Imports',
            'phone' => '+94 11 456 7890',
            'email' => 'sales@luxestyle.test',
            'address' => 'Colombo wholesale district',
            'company_name' => 'Luxe Style Pvt Ltd',
            'product_type' => 'Fashion Goods',
            'status' => 'Active',
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        $dressId = DB::table('products')->insertGetId([
            'product_name' => 'Rose Satin Midi Dress',
            'category_id' => $categories['Clothes'],
            'brand' => 'Rasi Label',
            'size' => 'M',
            'color' => 'Rose Pink',
            'price' => 6850,
            'stock_quantity' => 14,
            'description' => 'Soft satin dress for premium evening styling.',
            'status' => 'Active',
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        $bagId = DB::table('products')->insertGetId([
            'product_name' => 'Gold Chain Mini Handbag',
            'category_id' => $categories['Handbags'],
            'brand' => 'Velour Edit',
            'size' => 'Small',
            'color' => 'Black',
            'price' => 5200,
            'stock_quantity' => 4,
            'description' => 'Compact handbag with gold chain detail.',
            'status' => 'Active',
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        DB::table('products')->insert([
            [
                'product_name' => 'Glow Tint Lip Set',
                'category_id' => $categories['Cosmetics'],
                'brand' => 'Bloom Beauty',
                'size' => '3 Pack',
                'color' => 'Nude Mix',
                'price' => 3100,
                'stock_quantity' => 22,
                'description' => 'Everyday lip tint set.',
                'status' => 'Active',
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'product_name' => 'Crystal Drop Earrings',
                'category_id' => $categories['Jewellery'],
                'brand' => 'Rasi Luxe',
                'size' => 'One Size',
                'color' => 'Gold',
                'price' => 2450,
                'stock_quantity' => 0,
                'description' => 'Statement earrings for occasion wear.',
                'status' => 'Active',
                'created_at' => $now,
                'updated_at' => $now,
            ],
        ]);

        $customerId = DB::table('customers')->insertGetId([
            'customer_name' => 'Ayesha Perera',
            'phone' => '+94 77 888 1234',
            'email' => 'ayesha@example.com',
            'address' => '45 Lake Road',
            'city' => 'Colombo',
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        $orderId = DB::table('orders')->insertGetId([
            'customer_id' => $customerId,
            'order_date' => today(),
            'total_amount' => 6850,
            'discount' => 350,
            'delivery_charge' => 450,
            'grand_total' => 6950,
            'order_status' => 'Delivered',
            'payment_status' => 'Paid',
            'payment_method' => 'Online Payment',
            'notes' => 'Instagram order with same-day delivery.',
            'created_by' => $adminId,
            'stock_reduced' => true,
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        DB::table('order_items')->insert([
            'order_id' => $orderId,
            'product_id' => $dressId,
            'quantity' => 1,
            'price' => 6850,
            'subtotal' => 6850,
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        DB::table('products')->where('id', $dressId)->decrement('stock_quantity');

        DB::table('payments')->insert([
            'order_id' => $orderId,
            'customer_id' => $customerId,
            'payment_date' => today(),
            'payment_method' => 'Online Payment',
            'amount' => 6950,
            'payment_status' => 'Paid',
            'note' => 'Seed payment for dashboard data.',
            'created_by' => $adminId,
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        DB::table('inventory_logs')->insert([
            [
                'product_id' => $dressId,
                'movement_type' => 'sale',
                'quantity_change' => -1,
                'stock_after' => 13,
                'reference_type' => 'order',
                'reference_id' => $orderId,
                'note' => 'Seed order stock reduction.',
                'created_by' => $adminId,
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'product_id' => $bagId,
                'movement_type' => 'purchase',
                'quantity_change' => 4,
                'stock_after' => 4,
                'reference_type' => 'purchase',
                'reference_id' => $supplierId,
                'note' => 'Opening handbag stock.',
                'created_by' => $adminId,
                'created_at' => $now,
                'updated_at' => $now,
            ],
        ]);
    }
}
