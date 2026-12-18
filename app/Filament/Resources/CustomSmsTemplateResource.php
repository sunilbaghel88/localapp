<?php

namespace App\Filament\Resources;

use App\Filament\Resources\CustomSmsTemplateResource\Pages;
use App\Models\SmsTemplate;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class CustomSmsTemplateResource extends Resource
{
    protected static ?string $model = SmsTemplate::class;

    protected static ?string $navigationIcon = 'heroicon-o-chat-bubble-bottom-center-text';

    protected static ?string $navigationGroup = 'Settings';

    protected static ?string $navigationLabel = 'Custom SMS Templates';

    protected static ?string $modelLabel = 'custom SMS template';

    protected static ?string $pluralModelLabel = 'custom SMS templates';

    protected static ?int $navigationSort = 91;

    public static function form(Form $form): Form
    {
        return $form
            ->schema([
                Forms\Components\TextInput::make('name')
                    ->required()
                    ->maxLength(255)
                    ->helperText('Shown to shop owners in the bulk SMS dropdown.'),
                Forms\Components\Select::make('audience')
                    ->required()
                    ->options([
                        SmsTemplate::AUDIENCE_BOTH => 'Customers and partners',
                        SmsTemplate::AUDIENCE_CUSTOMER => 'Customers only',
                        SmsTemplate::AUDIENCE_PARTNER => 'Partners only',
                    ])
                    ->default(SmsTemplate::AUDIENCE_BOTH),
                Forms\Components\Textarea::make('body')
                    ->required()
                    ->rows(6)
                    ->helperText('Placeholders: {{name}}, {{mobile}}, {{shop}}'),
                Forms\Components\Toggle::make('is_active')
                    ->label('Active')
                    ->default(true),
            ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('name')
                    ->searchable()
                    ->sortable(),
                Tables\Columns\TextColumn::make('audience')
                    ->badge()
                    ->formatStateUsing(fn (string $state): string => match ($state) {
                        SmsTemplate::AUDIENCE_CUSTOMER => 'Customers',
                        SmsTemplate::AUDIENCE_PARTNER => 'Partners',
                        default => 'Both',
                    }),
                Tables\Columns\IconColumn::make('is_active')
                    ->boolean()
                    ->label('Active'),
                Tables\Columns\TextColumn::make('updated_at')
                    ->dateTime()
                    ->sortable(),
            ])
            ->defaultSort('name')
            ->filters([
                Tables\Filters\SelectFilter::make('audience')
                    ->options([
                        SmsTemplate::AUDIENCE_BOTH => 'Both',
                        SmsTemplate::AUDIENCE_CUSTOMER => 'Customers',
                        SmsTemplate::AUDIENCE_PARTNER => 'Partners',
                    ]),
            ])
            ->actions([
                Tables\Actions\EditAction::make(),
                Tables\Actions\DeleteAction::make(),
            ])
            ->bulkActions([
                Tables\Actions\BulkActionGroup::make([
                    Tables\Actions\DeleteBulkAction::make(),
                ]),
            ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ManageCustomSmsTemplates::route('/'),
        ];
    }
}
