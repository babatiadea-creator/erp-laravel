<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\RAPItem;

class RAPItemSeeder extends Seeder
{
    public function run(): void
    {
        RAPItem::create([
            'project_id' => 1,
            'name' => 'Test RAP Item',
        ]);
    }
}
