@extends('layouts.guest')

@section('title', 'Login')

@section('content')
    <div class="login-brand" style="margin-bottom:22px;">
        <span class="brand-mark">RF</span>
        <div>
            <strong>Rasi Business Suite ERP</strong>
            <small style="color:var(--muted);">Secure business management portal</small>
        </div>
    </div>

    <h1>Welcome Back</h1>
    <p>Sign in to manage your business operations, sales, inventory, and reporting.</p>

    <form method="POST" action="{{ route('login.store') }}" class="login-form">
        @csrf
        <div class="field">
            <label>Email Address</label>
            <input class="input" type="email" name="email" value="{{ old('email', 'admin@rasi.com') }}" required autofocus>
        </div>
        <div class="field">
            <label>Password</label>
            <div class="password-field">
                <input class="input" type="password" name="password" id="passwordField" value="password" required>
                <button class="password-toggle" type="button" onclick="const field=document.getElementById('passwordField'); field.type=field.type==='password'?'text':'password';"><i class="ri-eye-line"></i></button>
            </div>
        </div>
        <label class="toolbar">
            <input type="checkbox" name="remember" value="1">
            <span class="muted">Remember this device</span>
        </label>
        <button class="btn primary" type="submit"><i class="ri-login-circle-line"></i> Sign In</button>
        <a class="btn ghost" href="{{ route('register') }}"><i class="ri-user-add-line"></i> Create staff account</a>
    </form>

    <div class="login-help" style="margin-top:18px;">
        <strong>Demo Access</strong>
        <div class="login-help-row"><span>Admin</span><code>admin@rasi.com / password</code></div>
        <div class="login-help-row"><span>Staff</span><code>staff@rasi.com / password</code></div>
    </div>
@endsection
