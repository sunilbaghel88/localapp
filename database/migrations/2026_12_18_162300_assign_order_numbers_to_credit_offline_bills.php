<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        $shopIds = DB::table('offline_bills')
            ->distinct()
            ->pluck('shop_id');

        foreach ($shopIds as $shopId) {
            $last = DB::table('offline_bills')
                ->where('shop_id', $shopId)
                ->whereNotNull('bill_number')
                ->orderByDesc('id')
                ->value('bill_number');

            $seq = 1;
            if (is_string($last) && preg_match('/(\d+)\s*$/', $last, $matches) === 1) {
                $seq = ((int) $matches[1]) + 1;
            }

            $ids = DB::table('offline_bills')
                ->where('shop_id', $shopId)
                ->whereNull('bill_number')
                ->orderBy('id')
                ->pluck('id');

            foreach ($ids as $id) {
                DB::table('offline_bills')
                    ->where('id', $id)
                    ->update(['bill_number' => sprintf('S%d-%04d', $shopId, $seq)]);
                $seq++;
            }
        }
    }

    public function down(): void
    {
        DB::table('offline_bills')
            ->where('type', 'credit')
            ->update(['bill_number' => null]);
    }
};
