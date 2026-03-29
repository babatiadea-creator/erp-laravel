<?php

namespace App\Services;

use App\Models\Account;
use App\Models\JournalEntry;
use App\Models\JournalDetail;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Exception;

class FinanceService
{
    // Account codes for material usage journal
    private const ACCOUNT_CODE_BIAYA_MATERIAL_PROYEK = '501';
    private const ACCOUNT_CODE_PERSEDIAAN_MATERIAL = '102';

    /**
     * Create journal entry for material usage
     *
     * Creates a journal entry with double entry accounting:
     * - DEBIT: Biaya Material Proyek (Account 501)
     * - CREDIT: Persediaan Material (Account 102)
     *
     * @param string $date
     * @param string $description
     * @param float $amount
     * @return JournalEntry
     * @throws Exception
     */
    public function createMaterialUsageJournal(string $date, string $description, float $amount): JournalEntry
    {
        return DB::transaction(function () use ($date, $description, $amount) {
            try {
                // Validate amount
                $this->validateAmount($amount);

                // Create journal entry
                $journalEntry = $this->createJournalEntry($date, $description);

                // Create journal details (double entry)
                $this->createJournalDetails($journalEntry, $amount);

                Log::info('Material usage journal created successfully', [
                    'journal_entry_id' => $journalEntry->id,
                    'date' => $date,
                    'description' => $description,
                    'amount' => $amount
                ]);

                return $journalEntry;
            } catch (Exception $e) {
                Log::error('Failed to create material usage journal', [
                    'date' => $date,
                    'description' => $description,
                    'amount' => $amount,
                    'error' => $e->getMessage()
                ]);

                throw new Exception('Gagal membuat jurnal pemakaian material: ' . $e->getMessage());
            }
        });
    }

    /**
     * Validate amount is positive
     *
     * @param float $amount
     * @return void
     * @throws Exception
     */
    protected function validateAmount(float $amount): void
    {
        if ($amount <= 0) {
            throw new Exception('Amount harus lebih besar dari 0');
        }
    }

    /**
     * Create journal entry header
     *
     * @param string $date
     * @param string $description
     * @return JournalEntry
     */
    protected function createJournalEntry(string $date, string $description): JournalEntry
    {
        return JournalEntry::create([
            'date' => $date,
            'description' => $description,
        ]);
    }

    /**
     * Create journal details with double entry
     *
     * @param JournalEntry $journalEntry
     * @param float $amount
     * @return void
     * @throws Exception
     */
    protected function createJournalDetails(JournalEntry $journalEntry, float $amount): void
    {
        // Get account IDs by code
        $accountBiayaMaterial = $this->getAccountByCode(self::ACCOUNT_CODE_BIAYA_MATERIAL_PROYEK);
        $accountPersediaanMaterial = $this->getAccountByCode(self::ACCOUNT_CODE_PERSEDIAAN_MATERIAL);

        // DEBIT: Biaya Material Proyek (Expense account - increase expense)
        JournalDetail::create([
            'journal_entry_id' => $journalEntry->id,
            'account_id' => $accountBiayaMaterial->id,
            'debit' => $amount,
            'credit' => 0,
        ]);

        // CREDIT: Persediaan Material (Asset account - decrease asset)
        JournalDetail::create([
            'journal_entry_id' => $journalEntry->id,
            'account_id' => $accountPersediaanMaterial->id,
            'debit' => 0,
            'credit' => $amount,
        ]);
    }

    /**
     * Get account by code
     *
     * @param string $code
     * @return Account
     * @throws Exception
     */
    protected function getAccountByCode(string $code): Account
    {
        $account = Account::where('code', $code)->first();

        if (!$account) {
            throw new Exception("Account dengan code '{$code}' tidak ditemukan");
        }

        return $account;
    }
}
