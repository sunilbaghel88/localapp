<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('shop_suppliers', function (Blueprint $table) {
            $table->id();
            $table->foreignId('shop_id')->constrained()->cascadeOnDelete();
            $table->string('name');
            $table->string('gstin', 15)->nullable();
            $table->decimal('default_margin_percent', 8, 2)->default(0);
            $table->timestamps();

            $table->index(['shop_id', 'name']);
            $table->unique(['shop_id', 'gstin']);
        });

        Schema::table('products', function (Blueprint $table) {
            $table->foreignId('supplier_id')
                ->nullable()
                ->after('brand_id')
                ->constrained('shop_suppliers')
                ->nullOnDelete();
            $table->decimal('margin_percent', 8, 2)
                ->default(0)
                ->after('hsn_code');
        });
    }

    public function down(): void
    {
        Schema::table('products', function (Blueprint $table) {
            $table->dropConstrainedForeignId('supplier_id');
            $table->dropColumn('margin_percent');
        });

        Schema::dropIfExists('shop_suppliers');
    }
};
