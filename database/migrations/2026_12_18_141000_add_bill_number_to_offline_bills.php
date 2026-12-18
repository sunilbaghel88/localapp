<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('offline_bills', function (Blueprint $table) {
            $table->string('bill_number', 40)->nullable()->after('type');
        });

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
                    ->update(['bill_number' => sprintf('BILL-%04d', $seq)]);
                $seq++;
            }
        }

        Schema::table('offline_bills', function (Blueprint $table) {
            $table->unique(['shop_id', 'bill_number']);
        });
    }

    public function down(): void
    {
        Schema::table('offline_bills', function (Blueprint $table) {
            $table->dropUnique(['shop_id', 'bill_number']);
            $table->dropColumn('bill_number');
        });
    }
};
