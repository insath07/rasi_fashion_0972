<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>@yield('title', 'Login') | Rasi Business Suite ERP</title>
    <script>
        (function () {
            var theme = localStorage.getItem('rasi_theme') || localStorage.getItem('rasi-theme') || 'light';
            document.documentElement.setAttribute('data-theme', theme === 'dark' ? 'dark' : 'light');
        })();
    </script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/remixicon@4.3.0/fonts/remixicon.css" rel="stylesheet">
    <link href="{{ asset('assets/css/rasi.css') }}" rel="stylesheet">
</head>
<body class="guest-body">
<main class="guest-shell">
    <section class="guest-visual">
        <div class="brand-large">
            <span class="brand-mark">RF</span>
            <div>
                <strong>Rasi Business Suite ERP</strong>
                <small>Smart Fashion Retail Management Platform for sales, inventory, customers, payments, and business reporting.</small>
            </div>
        </div>
        <div class="login-metrics">
            <div class="login-metric">
                <i class="ri-file-list-3-line"></i>
                <strong>Order Desk</strong>
                <span>Enter, confirm, bill, and track customer orders.</span>
            </div>
            <div class="login-metric">
                <i class="ri-archive-stack-line"></i>
                <strong>Stock Control</strong>
                <span>Low stock alerts and movement history stay visible.</span>
            </div>
            <div class="login-metric">
                <i class="ri-user-heart-line"></i>
                <strong>Customer CRM</strong>
                <span>Contact records and purchase history in one place.</span>
            </div>
            <div class="login-metric">
                <i class="ri-bar-chart-box-line"></i>
                <strong>Reports</strong>
                <span>Sales, payment, product, and inventory summaries.</span>
            </div>
        </div>
    </section>
    <section class="auth-card">
        @if ($errors->any())
            <div class="alert danger">{{ $errors->first() }}</div>
        @endif
        @if (session('success'))
            <div class="alert success">{{ session('success') }}</div>
        @endif
        @yield('content')
    </section>
</main>
</body>
</html>
