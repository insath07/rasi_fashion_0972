# Rasi Fashion ERP

Premium Laravel-based business management ERP for Rasi Fashion World.

## Modules

- Secure login with admin/staff roles
- Dashboard with sales, order, customer, and inventory charts
- Product, category, customer, order, supplier, purchase, payment, inventory, report, invoice, and settings modules
- Automatic stock reduction for confirmed/packed/delivered orders
- Manual stock adjustment and inventory movement logs
- Printable invoice and downloadable invoice HTML layout
- CSV export and print support for reports

## Default Login

| Role | Email | Password |
| --- | --- | --- |
| Admin | `admin@rasi.com` | `password` |
| Staff | `staff@rasi.com` | `password` |

## Requirements

- PHP 8+
- Composer
- MySQL / MariaDB
- XAMPP or another local PHP/MySQL server

## XAMPP Setup

1. Copy the project folder to:

   ```text
   C:\xampp\htdocs\rasi-fashion-erp
   ```

2. Create the database in phpMyAdmin:

   ```text
   erp_0972
   ```

3. Import:

   ```text
   database.sql
   ```

4. Install dependencies if `vendor` is missing:

   ```bash
   composer install
   ```

5. Copy environment file if needed:

   ```bash
   copy .env.example .env
   php artisan key:generate
   ```

6. Make uploads available:

   ```bash
   php artisan storage:link
   ```

7. Open:

   ```text
   http://localhost/rasi-fashion-erp/
   ```

## Laravel Migration Setup

Instead of importing `database.sql`, you can run:

```bash
php artisan migrate:fresh --seed
php artisan storage:link
```

The `.env` file is already configured for:

```text
DB_DATABASE=erp_0972
DB_USERNAME=root
DB_PASSWORD=
```

## Notes

- Staff users can enter orders, manage customers, view products, update stock, and print bills.
- Admin users can access every module, including reports, suppliers, purchases, payments, categories, and settings.
- Product and logo uploads are stored on Laravel's `public` disk under `storage/app/public`.
