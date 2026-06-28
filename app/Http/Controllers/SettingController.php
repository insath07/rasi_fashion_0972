<?php

namespace App\Http\Controllers;

use App\Models\Setting;
use App\Support\Erp;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\View\View;

class SettingController extends Controller
{
    public function edit(): View
    {
        $settings = Setting::first() ?: Setting::create(Erp::defaultSettings());

        return view('settings.edit', compact('settings'));
    }

    public function update(Request $request): RedirectResponse
    {
        $settings = Setting::first() ?: Setting::create(Erp::defaultSettings());
        $data = $request->validate([
            'shop_name' => ['required', 'string', 'max:255'],
            'shop_logo' => ['nullable', 'image', 'mimes:jpg,jpeg,png,webp,gif', 'max:2048'],
            'shop_address' => ['nullable', 'string'],
            'shop_phone' => ['nullable', 'string', 'max:40'],
            'shop_email' => ['nullable', 'email', 'max:255'],
            'currency' => ['required', 'string', 'max:10'],
            'low_stock_alert_limit' => ['required', 'integer', 'min:1'],
            'invoice_footer_message' => ['nullable', 'string'],
            'theme_color' => ['required', 'string', 'max:30'],
        ]);

        if ($request->hasFile('shop_logo')) {
            if ($settings->shop_logo) {
                Storage::disk('public')->delete($settings->shop_logo);
            }
            $data['shop_logo'] = $request->file('shop_logo')->store('logo', 'public');
        }

        $settings->update($data);

        return back()->with('success', 'Settings updated successfully.');
    }
}
