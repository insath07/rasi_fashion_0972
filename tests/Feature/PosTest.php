<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class PosTest extends TestCase
{
    use RefreshDatabase;

    public function test_authenticated_user_can_view_pos_page(): void
    {
        $user = User::factory()->create([
            'role' => 'staff',
            'status' => 'active',
        ]);

        $response = $this->actingAs($user)->get(route('pos.index'));

        $response->assertOk();
        $response->assertViewIs('pos.index');
    }
}
