@extends('layouts.app')

@section('title', 'Settings')

@section('content')
    @php use App\Support\Erp; @endphp
    <div class="page-head">
        <div>
            <h2>System Settings</h2>
            <p>Configure shop details, invoice branding, theme preferences, and operational defaults.</p>
        </div>
    </div>

    <div class="form-panel">
        <form method="POST" action="{{ route('settings.update') }}" enctype="multipart/form-data" class="form-grid">
            @csrf
            @method('PUT')
            <div class="field"><label>Shop name</label><input class="input" name="shop_name" value="{{ old('shop_name', $settings->shop_name) }}" required></div>
            <div class="field"><label>Shop phone</label><input class="input" name="shop_phone" value="{{ old('shop_phone', $settings->shop_phone) }}"></div>
            <div class="field"><label>Shop email</label><input class="input" type="email" name="shop_email" value="{{ old('shop_email', $settings->shop_email) }}"></div>
            <div class="field"><label>Currency</label><input class="input" name="currency" value="{{ old('currency', $settings->currency) }}" required></div>
            <div class="field"><label>Low stock alert limit</label><input class="input" type="number" min="1" name="low_stock_alert_limit" value="{{ old('low_stock_alert_limit', $settings->low_stock_alert_limit) }}" required></div>
            <div class="field"><label>Theme color</label><input class="input" type="color" name="theme_color" value="{{ old('theme_color', $settings->theme_color) }}" required></div>
            <div class="field">
                <label>Shop logo</label>
                <input class="input" type="file" name="shop_logo" accept="image/*">
            </div>
            <div class="field">
                <label>Current logo</label>
                @if(Erp::logoUrl($settings->shop_logo))
                    <img src="{{ Erp::logoUrl($settings->shop_logo) }}" alt="Shop logo" style="width:90px;height:90px;object-fit:cover;border-radius:8px;border:1px solid var(--line);">
                @else
                    <span class="brand-mark">RF</span>
                @endif
            </div>
            <div class="field full"><label>Shop address</label><textarea class="textarea" name="shop_address">{{ old('shop_address', $settings->shop_address) }}</textarea></div>
            <div class="field full"><label>Invoice footer message</label><textarea class="textarea" name="invoice_footer_message">{{ old('invoice_footer_message', $settings->invoice_footer_message) }}</textarea></div>
            <div class="actions"><button class="btn primary" type="submit"><i class="ri-save-line"></i> Save Settings</button></div>
        </form>
    </div>
@endsection
