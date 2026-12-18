<?php

namespace App\Filament\Resources\CustomSmsTemplateResource\Pages;

use App\Filament\Resources\CustomSmsTemplateResource;
use Filament\Actions;
use Filament\Resources\Pages\ManageRecords;

class ManageCustomSmsTemplates extends ManageRecords
{
    protected static string $resource = CustomSmsTemplateResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Actions\CreateAction::make(),
        ];
    }
}
