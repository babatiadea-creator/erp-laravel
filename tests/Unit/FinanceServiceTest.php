<?php

namespace Tests\Unit;

use App\Models\Account;
use App\Models\JournalEntry;
use App\Models\JournalDetail;
use App\Services\FinanceService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class FinanceServiceTest extends TestCase
{
    use RefreshDatabase;

    private FinanceService $financeService;
    private Account $accountBiayaMaterial;
    private Account $accountPersediaanMaterial;

    protected function setUp(): void
    {
        parent::setUp();

        $this->financeService = new FinanceService();

        // Create test accounts
        $this->accountBiayaMaterial = Account::create([
            'code' => '501',
            'name' => 'Biaya Material Proyek',
            'type' => 'expense'
        ]);

        $this->accountPersediaanMaterial = Account::create([
            'code' => '102',
            'name' => 'Persediaan Material',
            'type' => 'asset'
        ]);
    }

    /**
     * Test createMaterialUsageJournal creates journal entry correctly
     */
    public function test_create_material_usage_journal_creates_journal_entry(): void
    {
        $date = '2026-03-29';
        $description = 'Pemakaian material untuk proyek ABC';
        $amount = 1500000.00;

        $journalEntry = $this->financeService->createMaterialUsageJournal($date, $description, $amount);

        // Assert journal entry was created
        $this->assertInstanceOf(JournalEntry::class, $journalEntry);
        $this->assertDatabaseHas('journal_entries', [
            'id' => $journalEntry->id,
            'date' => $date . ' 00:00:00',
            'description' => $description
        ]);
    }

    /**
     * Test createMaterialUsageJournal creates correct debit entry
     */
    public function test_create_material_usage_journal_creates_debit_entry(): void
    {
        $date = '2026-03-29';
        $description = 'Pemakaian material untuk proyek ABC';
        $amount = 1500000.00;

        $journalEntry = $this->financeService->createMaterialUsageJournal($date, $description, $amount);

        // Assert debit entry (Biaya Material Proyek)
        $this->assertDatabaseHas('journal_details', [
            'journal_entry_id' => $journalEntry->id,
            'account_id' => $this->accountBiayaMaterial->id,
            'debit' => $amount,
            'credit' => 0
        ]);
    }

    /**
     * Test createMaterialUsageJournal creates correct credit entry
     */
    public function test_create_material_usage_journal_creates_credit_entry(): void
    {
        $date = '2026-03-29';
        $description = 'Pemakaian material untuk proyek ABC';
        $amount = 1500000.00;

        $journalEntry = $this->financeService->createMaterialUsageJournal($date, $description, $amount);

        // Assert credit entry (Persediaan Material)
        $this->assertDatabaseHas('journal_details', [
            'journal_entry_id' => $journalEntry->id,
            'account_id' => $this->accountPersediaanMaterial->id,
            'debit' => 0,
            'credit' => $amount
        ]);
    }

    /**
     * Test createMaterialUsageJournal maintains double entry balance
     */
    public function test_create_material_usage_journal_maintains_balance(): void
    {
        $date = '2026-03-29';
        $description = 'Pemakaian material untuk proyek ABC';
        $amount = 1500000.00;

        $journalEntry = $this->financeService->createMaterialUsageJournal($date, $description, $amount);

        // Get all details for this journal entry
        $details = JournalDetail::where('journal_entry_id', $journalEntry->id)->get();

        // Calculate total debit and credit
        $totalDebit = $details->sum('debit');
        $totalCredit = $details->sum('credit');

        // Assert double entry balance: debit = credit
        $this->assertEquals($totalDebit, $totalCredit);
        $this->assertEquals($amount, $totalDebit);
        $this->assertEquals($amount, $totalCredit);
    }

    /**
     * test createMaterialUsageJournal rejects invalid amount
     */
    public function test_create_material_usage_journal_rejects_invalid_amount(): void
    {
        $this->expectException(\Exception::class);
        $this->expectExceptionMessage('Amount harus lebih besar dari 0');

        $this->financeService->createMaterialUsageJournal(
            '2026-03-29',
            'Test description',
            -100
        );
    }

    /**
     * Test createMaterialUsageJournal rejects zero amount
     */
    public function test_create_material_usage_journal_rejects_zero_amount(): void
    {
        $this->expectException(\Exception::class);
        $this->expectExceptionMessage('Amount harus lebih besar dari 0');

        $this->financeService->createMaterialUsageJournal(
            '2026-03-29',
            'Test description',
            0
        );
    }
}
