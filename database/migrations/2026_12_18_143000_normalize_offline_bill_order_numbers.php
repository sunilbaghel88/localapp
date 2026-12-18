<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        $rows = DB::table('offline_bills')
            ->whereNotNull('bill_number')
            ->orderBy('id')
            ->get(['id', 'bill_number']);

        foreach ($rows as $row) {
            $value = (string) $row->bill_number;
            if (preg_match('/(\d+)\s*$/', $value, $matches) !== 1) {
                continue;
            }

            $number = sprintf('%04d', (int) $matches[1]);
            if ($number === $value) {
                continue;
            }

            DB::table('offline_bills')
                ->where('id', $row->id)
                ->update(['bill_number' => $number]);
        }
    }

    public function down(): void
    {
        $rows = DB::table('offline_bills')
            ->whereNotNull('bill_number')
            ->orderBy('id')
            ->get(['id', 'bill_number']);

        foreach ($rows as $row) {
            $value = (string) $row->bill_number;
            if (str_starts_with($value, 'BILL-')) {
                continue;
            }
            if (preg_match('/^(\d+)$/', $value, $matches) !== 1) {
                continue;
            }

            DB::table('offline_bills')
                ->where('id', $row->id)
                ->update(['bill_number' => sprintf('BILL-%04d', (int) $matches[1])]);
        }
    }
};
