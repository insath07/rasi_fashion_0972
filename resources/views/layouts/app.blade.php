@php
    use App\Support\Erp;
    $settings = Erp::settings();
    $user = auth()->user();
    $themeColor = $settings->theme_color ?? '#2563eb';
    $themeColor = strtolower($themeColor) === '#d9468f' ? '#2563eb' : $themeColor;
@endphp
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <title>@yield('title', 'Dashboard') | Rasi Business Suite ERP</title>
    <style>:root{--primary:{{ $themeColor }};--brand:{{ $themeColor }};}</style>
    <script>
        (function () {
            var theme = localStorage.getItem('rasi_theme') || localStorage.getItem('rasi-theme') || (window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light');
            document.documentElement.setAttribute('data-theme', theme === 'dark' ? 'dark' : 'light');
        })();
    </script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/remixicon@4.3.0/fonts/remixicon.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css" rel="stylesheet">
    <link href="{{ asset('assets/css/rasi.css') }}" rel="stylesheet">
</head>
<body>
<div class="app-shell">
    <aside class="sidebar" id="sidebar">
        <a class="brand" href="{{ route('dashboard') }}">
            @if(Erp::logoUrl($settings->shop_logo ?? null))
                <img src="{{ Erp::logoUrl($settings->shop_logo) }}" alt="{{ $settings->shop_name }}">
            @else
                <span class="brand-mark">RF</span>
            @endif
            <span>
                <strong>Rasi Business Suite</strong>
                <small>ERP Operations Platform</small>
            </span>
        </a>

        <nav class="nav-menu">
            <a class="{{ request()->routeIs('dashboard') ? 'active' : '' }}" href="{{ route('dashboard') }}"><i class="ri-dashboard-3-line"></i><span>Dashboard</span></a>
            <a class="{{ request()->routeIs('products.*') ? 'active' : '' }}" href="{{ route('products.index') }}"><i class="ri-shopping-bag-3-line"></i><span>Products</span></a>
            @if($user->role === 'admin')
                <a class="{{ request()->routeIs('categories.*') ? 'active' : '' }}" href="{{ route('categories.index') }}"><i class="ri-price-tag-3-line"></i><span>Categories</span></a>
            @endif
            <a class="{{ request()->routeIs('customers.*') ? 'active' : '' }}" href="{{ route('customers.index') }}"><i class="ri-user-heart-line"></i><span>Customers</span></a>
            <a class="{{ request()->routeIs('orders.*') ? 'active' : '' }}" href="{{ route('orders.index') }}"><i class="ri-file-list-3-line"></i><span>Orders</span></a>
            <a class="{{ request()->routeIs('pos.*') ? 'active' : '' }}" href="{{ route('pos.index') }}"><i class="ri-cash-line"></i><span>POS</span></a>
            <a class="{{ request()->routeIs('inventory.*') ? 'active' : '' }}" href="{{ route('inventory.index') }}"><i class="ri-archive-stack-line"></i><span>Inventory</span></a>
            @if($user->role === 'admin')
                <a class="{{ request()->routeIs('suppliers.*') ? 'active' : '' }}" href="{{ route('suppliers.index') }}"><i class="ri-truck-line"></i><span>Suppliers</span></a>
                <a class="{{ request()->routeIs('purchase-items.*') ? 'active' : '' }}" href="{{ route('purchase-items.index') }}"><i class="ri-shopping-cart-2-line"></i><span>Purchases</span></a>
                <a class="{{ request()->routeIs('payments.*') ? 'active' : '' }}" href="{{ route('payments.index') }}"><i class="ri-bank-card-line"></i><span>Payments</span></a>
                <a class="{{ request()->routeIs('reports.*') ? 'active' : '' }}" href="{{ route('reports.index') }}"><i class="ri-bar-chart-box-line"></i><span>Reports</span></a>
                <a class="{{ request()->routeIs('settings.*') ? 'active' : '' }}" href="{{ route('settings.edit') }}"><i class="ri-settings-4-line"></i><span>Settings</span></a>
            @endif
        </nav>

        <form method="POST" action="{{ route('logout') }}">
            @csrf
            <button class="logout-link" type="submit"><i class="ri-logout-box-r-line"></i><span>Logout</span></button>
        </form>
    </aside>

    <main class="main-panel">
        <header class="topbar">
            <button class="icon-btn sidebar-toggle" type="button" title="Toggle menu"><i class="ri-menu-2-line"></i></button>
            <div class="topbar-title">
                <p class="eyebrow">{{ $settings->shop_name ?? 'Rasi Fashion World' }}</p>
                <h1>@yield('title', 'Dashboard')</h1>
            </div>
            <div class="topbar-actions">
                <button class="icon-btn theme-toggle" type="button" title="Toggle theme" aria-label="Toggle theme"><i class="ri-moon-line"></i></button>
                <div class="user-chip">
                    <span>{{ $user->name }}</span>
                    <small>{{ ucfirst($user->role) }}</small>
                </div>
            </div>
        </header>

        <section class="content">
            @if ($errors->any())
                <div class="alert danger">
                    <strong>Please check the form.</strong>
                    <span>{{ $errors->first() }}</span>
                </div>
            @endif

            @yield('content')
        </section>
    </main>
</div>

<script>
    window.RASI_FLASH = @json(session('success') ? ['type' => 'success', 'message' => session('success')] : (session('error') ? ['type' => 'error', 'message' => session('error')] : null));
</script>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.3/dist/chart.umd.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
@stack('scripts')
<script src="{{ asset('assets/js/rasi.js') }}"></script>
</body>
</html>
