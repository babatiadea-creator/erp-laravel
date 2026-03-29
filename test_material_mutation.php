<?php

require_once __DIR__ . '/vendor/autoload.php';

$app = require_once __DIR__ . '/bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

use App\Services\MaterialMutationService;
use App\Models\MaterialStock;
use App\Models\MaterialMutation;
use Illuminate\Support\Facades\DB;

$service = new MaterialMutationService();

echo "========================================\n";
echo "TEST MATERIAL MUTATION API\n";
echo "========================================\n\n";

// Reset stock for material_id 1 to 0
echo "📦 RESET: Setting stock for material_id 1 to 0\n";
MaterialStock::updateOrCreate(
    ['material_id' => 1],
    ['qty' => 0]
);
$stock = MaterialStock::where('material_id', 1)->first();
echo "   Current stock: {$stock->qty}\n\n";

// ========================================
// TEST 1 - IN
// ========================================
echo "========================================\n";
echo "✅ TEST 1 — IN\n";
echo "========================================\n";
echo "Input:\n";
echo "  material_id: 1\n";
echo "  type: in\n";
echo "  qty: 50\n\n";

try {
    $mutation1 = $service->store([
        'material_id' => 1,
        'type' => 'in',
        'qty' => 50,
        'description' => 'Test IN - Stock masuk 50 unit'
    ]);

    $stock1 = MaterialStock::where('material_id', 1)->first();
    echo "✅ BERHASIL!\n";
    echo "   Mutation ID: {$mutation1->id}\n";
    echo "   Type: {$mutation1->type}\n";
    echo "   Qty: {$mutation1->qty}\n";
    echo "   Stock sekarang: {$stock1->qty}\n";
    echo "   👉 Stok bertambah dari 0 ke 50 ✓\n\n";
} catch (Exception $e) {
    echo "❌ GAGAL: {$e->getMessage()}\n\n";
}

// ========================================
// TEST 2 - OUT (qty kecil)
// ========================================
echo "========================================\n";
echo "✅ TEST 2 — OUT (qty kecil)\n";
echo "========================================\n";
echo "Input:\n";
echo "  material_id: 1\n";
echo "  type: out\n";
echo "  qty: 10\n\n";

try {
    $mutation2 = $service->store([
        'material_id' => 1,
        'type' => 'out',
        'qty' => 10,
        'description' => 'Test OUT - Stock keluar 10 unit'
    ]);

    $stock2 = MaterialStock::where('material_id', 1)->first();
    echo "✅ BERHASIL!\n";
    echo "   Mutation ID: {$mutation2->id}\n";
    echo "   Type: {$mutation2->type}\n";
    echo "   Qty: {$mutation2->qty}\n";
    echo "   Stock sekarang: {$stock2->qty}\n";
    echo "   👉 Stok berkurang dari 50 ke 40 ✓\n\n";
} catch (Exception $e) {
    echo "❌ GAGAL: {$e->getMessage()}\n\n";
}

// ========================================
// TEST ERROR - qty > stok
// ========================================
echo "========================================\n";
echo "❌ TEST ERROR — qty > stok\n";
echo "========================================\n";
echo "Input:\n";
echo "  material_id: 1\n";
echo "  type: out\n";
echo "  qty: 100\n\n";
echo "Current stock: 40\n\n";

try {
    $mutation3 = $service->store([
        'material_id' => 1,
        'type' => 'out',
        'qty' => 100,
        'description' => 'Test ERROR - Mau keluar 100 padahal stock 40'
    ]);

    $stock3 = MaterialStock::where('material_id', 1)->first();
    echo "⚠️  TIDAK SEHARUSNYA BERHASIL!\n";
    echo "   Mutation ID: {$mutation3->id}\n";
    echo "   Stock: {$stock3->qty}\n\n";
} catch (Exception $e) {
    echo "✅ BERHASIL GAGAL (sesuai harapan)!\n";
    echo "   Error: {$e->getMessage()}\n";
    echo "   👉 Qty (100) > Stock (40), request ditolak ✓\n\n";
}

// ========================================
// SUMMARY
// ========================================
echo "========================================\n";
echo "📊 RINGKASAN MUTATIONS\n";
echo "========================================\n";

$mutations = MaterialMutation::with('material')->orderBy('id', 'desc')->take(5)->get();
foreach ($mutations as $m) {
    echo "ID: {$m->id} | Type: {$m->type} | Qty: {$m->qty} | Desc: {$m->description}\n";
}

echo "\n========================================\n";
echo "📊 FINAL STOCK\n";
echo "========================================\n";
$finalStock = MaterialStock::where('material_id', 1)->first();
echo "Material ID: 1\n";
echo "Final Stock: {$finalStock->qty}\n";
echo "========================================\n";
