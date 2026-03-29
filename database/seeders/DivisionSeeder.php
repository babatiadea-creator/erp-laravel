<?php

namespace Database\Seeders;

use App\Models\Division;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DivisionSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $divisions = [
            [
                'name' => 'Project',
                'code' => 'PRJ',
                'description' => 'Project division for construction and development projects',
                'is_active' => true,
            ],
            [
                'name' => 'Quarry',
                'code' => 'QRY',
                'description' => 'Quarry division for mining and material extraction',
                'is_active' => true,
            ],
            [
                'name' => 'Equipment',
                'code' => 'EQP',
                'description' => 'Equipment division for heavy machinery and equipment management',
                'is_active' => true,
            ],
        ];

        foreach ($divisions as $division) {
            Division::updateOrCreate(
                ['code' => $division['code']],
                $division
            );
        }
    }
}
