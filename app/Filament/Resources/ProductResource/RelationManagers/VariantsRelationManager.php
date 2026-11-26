<?php

namespace App\Filament\Resources\ProductResource\RelationManagers;

use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Model;

class VariantsRelationManager extends RelationManager
{
    protected static string $relationship = 'variants';

    public function getDefaultAttributesForVariant(): array
    {
        $product = $this->getOwnerRecord();
        $product->loadMissing('shop.shopType.fields');
        $shopType = $product->shop?->shopType;
        if (! $shopType) {
            return [];
        }
        $defaults = [];
        foreach ($shopType->fields as $field) {
            $defaults[$field->key] = '';
        }
        return $defaults;
    }

    public function form(Form $form): Form
    {
        return $form
            ->schema([
                Forms\Components\TextInput::make('sku')
                    ->required()
                    ->unique(ignoreRecord: true)
                    ->maxLength(255),
                Forms\Components\TextInput::make('name')
                    ->label('Variant Name')
                    ->maxLength(255),
                Forms\Components\Textarea::make('goods_description')
                    ->label('Invoice description')
                    ->helperText('Original Description of Goods from the purchase invoice.')
                    ->rows(2)
                    ->columnSpanFull(),
                Forms\Components\TextInput::make('item_code')
                    ->label('Item code')
                    ->helperText('Supplier item code from the purchase invoice. Used to detect duplicates on later uploads.')
                    ->maxLength(64),
                Forms\Components\TextInput::make('price')
                    ->numeric()
                    ->required()
                    ->prefix('₹'),
                Forms\Components\TextInput::make('cost_price')
                    ->label('Last purchase rate')
                    ->numeric()
                    ->prefix('₹'),
                Forms\Components\TextInput::make('compare_at_price')
                    ->label('Compare at Price')
                    ->numeric()
                    ->prefix('₹'),
                Forms\Components\Toggle::make('is_active')
                    ->label('Active')
                    ->inline(false)
                    ->default(true),
                Forms\Components\TextInput::make('stock')
                    ->numeric()
                    ->required()
                    ->default(0),
                Forms\Components\KeyValue::make('attributes')
                    ->columnSpanFull()
                    ->keyLabel('Attribute')
                    ->valueLabel('Value')
                    ->addButtonLabel('Add attribute')
                    ->default(fn () => $this->getDefaultAttributesForVariant())
                    ->afterStateHydrated(function (Forms\Components\KeyValue $component, $state): void {
                        $livewire = $component->getContainer()->getLivewire();

                        if (! method_exists($livewire, 'getDefaultAttributesForVariant')) {
                            return;
                        }

                        $defaults = $livewire->getDefaultAttributesForVariant();

                        if (empty($defaults)) {
                            return;
                        }

                        $current = is_array($state) ? $state : [];

                        foreach ($defaults as $key => $defaultValue) {
                            if (! array_key_exists($key, $current)) {
                                $current[$key] = $defaultValue;
                            }
                        }

                        $component->state($current);
                    })
                    ->helperText('Attributes from your shop type are listed above. Fill in values per variant; they will be shown on the storefront product page.'),
            ]);
    }

    public function table(Table $table): Table
    {
        return $table
            ->recordTitleAttribute('sku')
            ->columns([
                Tables\Columns\TextColumn::make('sku')
                    ->searchable()
                    ->sortable(),
                Tables\Columns\TextColumn::make('name')
                    ->label('Variant Name')
                    ->searchable(),
                Tables\Columns\TextColumn::make('goods_description')
                    ->label('Invoice description')
                    ->searchable()
                    ->wrap()
                    ->toggleable(),
                Tables\Columns\TextColumn::make('item_code')
                    ->label('Item code')
                    ->searchable()
                    ->toggleable(),
                Tables\Columns\TextColumn::make('price')
                    ->money('inr', divideBy: 1)
                    ->sortable(),
                Tables\Columns\TextColumn::make('compare_at_price')
                    ->label('Compare Price')
                    ->money('inr', divideBy: 1)
                    ->sortable(),
                Tables\Columns\TextColumn::make('stock')
                    ->sortable()
                    ->color(fn ($record) => $record->stock < 10 ? 'danger' : 'success'),
                Tables\Columns\IconColumn::make('is_active')
                    ->label('Active')
                    ->boolean(),
                Tables\Columns\TextColumn::make('updated_at')
                    ->dateTime()
                    ->sortable(),
            ])
            ->filters([
                Tables\Filters\TernaryFilter::make('is_active')
                    ->label('Active')
                    ->placeholder('All')
                    ->trueLabel('Active only')
                    ->falseLabel('Inactive only'),
            ])
            ->headerActions([
                Tables\Actions\CreateAction::make(),
            ])
            ->actions([
                Tables\Actions\EditAction::make(),
                Tables\Actions\DeleteAction::make(),
            ])
            ->bulkActions([
                Tables\Actions\BulkActionGroup::make([
                    Tables\Actions\BulkAction::make('update_stock')
                        ->label('Update Stock')
                        ->icon('heroicon-m-archive-box')
                        ->form([
                            Forms\Components\TextInput::make('stock')
                                ->label('New Stock Quantity')
                                ->numeric()
                                ->required(),
                        ])
                        ->action(function ($records, array $data) {
                            $records->each(function ($record) use ($data) {
                                $record->update(['stock' => $data['stock']]);
                            });
                            \Filament\Notifications\Notification::make()
                                ->title('Stock updated for ' . $records->count() . ' variant(s)')
                                ->success()
                                ->send();
                        }),
                    Tables\Actions\BulkAction::make('activate')
                        ->label('Activate')
                        ->icon('heroicon-m-check-circle')
                        ->action(function ($records) {
                            $records->each->update(['is_active' => true]);
                            \Filament\Notifications\Notification::make()
                                ->title('Activated ' . $records->count() . ' variant(s)')
                                ->success()
                                ->send();
                        }),
                    Tables\Actions\BulkAction::make('deactivate')
                        ->label('Deactivate')
                        ->icon('heroicon-m-x-circle')
                        ->action(function ($records) {
                            $records->each->update(['is_active' => false]);
                            \Filament\Notifications\Notification::make()
                                ->title('Deactivated ' . $records->count() . ' variant(s)')
                                ->success()
                                ->send();
                        }),
                    Tables\Actions\DeleteBulkAction::make(),
                ]),
            ])
            ->defaultSort('sku');
    }

    public static function getBadge(Model $ownerRecord, string $pageClass): ?string
    {
        return (string) $ownerRecord->{static::$relationship}()->count();
    }
}

