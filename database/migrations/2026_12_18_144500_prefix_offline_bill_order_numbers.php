<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        $shopIds = DB::table('offline_bills')
            ->where('type', 'debit')
            ->distinct()
            ->pluck('shop_id');

        foreach ($shopIds as $shopId) {
            $ids = DB::table('offline_bills')
                ->where('shop_id', $shopId)
                ->where('type', 'debit')
                ->orderBy('id')
                ->pluck('id');

            $seq = 1;
            foreach ($ids as $id) {
                DB::table('offline_bills')
                    ->where('id', $id)
                    ->update(['bill_number' => sprintf('S%d-%04d', $shopId, $seq)]);
                $seq++;
            }
        }

        Schema::table('offline_bills', function (Blueprint $table) {
            $table->unique('bill_number');
        });
    }

    public function down(): void
    {
        Schema::table('offline_bills', function (Blueprint $table) {
            $table->dropUnique(['bill_number']);
        });
    }
};
