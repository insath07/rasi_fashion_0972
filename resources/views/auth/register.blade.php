@extends('layouts.guest')

@section('title', 'Register')

@section('content')
    <h1>Create staff account</h1>
    <p>New accounts are created with staff access for order entry and inventory updates.</p>

    <form method="POST" action="{{ route('register.store') }}" class="grid">
        @csrf
        <div class="field">
            <label>Name</label>
            <input class="input" type="text" name="name" value="{{ old('name') }}" required>
        </div>
        <div class="field">
            <label>Email</label>
            <input class="input" type="email" name="email" value="{{ old('email') }}" required>
        </div>
        <div class="field">
            <label>Password</label>
            <input class="input" type="password" name="password" required>
        </div>
        <div class="field">
            <label>Confirm Password</label>
            <input class="input" type="password" name="password_confirmation" required>
        </div>
        <button class="btn primary" type="submit"><i class="ri-user-add-line"></i> Register</button>
        <a class="btn ghost" href="{{ route('login') }}"><i class="ri-arrow-left-line"></i> Back to login</a>
    </form>
@endsection
