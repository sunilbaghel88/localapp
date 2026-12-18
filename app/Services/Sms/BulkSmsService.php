<?php

namespace App\Services\Sms;

use App\Models\BulkSmsBatch;
use App\Models\BulkSmsRecipient;
use App\Models\SmsTemplate;
use App\Models\User;
use App\Services\Users\ShopOwnerPeopleService;
use Illuminate\Validation\ValidationException;

class BulkSmsService
{
    public function __construct(
        protected ShopOwnerPeopleService $people,
        protected SmsSender $sms,
    ) {
    }

    /**
     * @return list<array<string, mixed>>
     */
    public function templatesFor(string $audience): array
    {
        return SmsTemplate::query()
            ->active()
            ->forAudience($audience)
            ->orderBy('name')
            ->get(['id', 'name', 'audience', 'body'])
            ->map(fn (SmsTemplate $template) => [
                'id' => $template->id,
                'name' => $template->name,
                'audience' => $template->audience,
                'body' => $template->body,
            ])
            ->values()
            ->all();
    }

    /**
     * @param  list<int>  $userIds
     */
    public function send(
        User $actor,
        string $audience,
        array $userIds,
        int $templateId,
        ?int $userTypeId = null,
    ): BulkSmsBatch {
        $this->people->authorizeActor($actor);

        $template = SmsTemplate::query()->active()->find($templateId);
        if (! $template || ! in_array($template->audience, [SmsTemplate::AUDIENCE_BOTH, $audience], true)) {
            throw ValidationException::withMessages([
                'sms_template_id' => [__('Select an active SMS template.')],
            ]);
        }

        $ids = collect($userIds)->map(fn ($id) => (int) $id)->filter()->unique()->values();
        if ($ids->isEmpty()) {
            throw ValidationException::withMessages([
                'user_ids' => [__('Select at least one recipient.')],
            ]);
        }
        if ($ids->count() > 200) {
            throw ValidationException::withMessages([
                'user_ids' => [__('You can send to at most 200 people at once.')],
            ]);
        }

        $users = $this->people
            ->peopleQuery($actor, $audience, null, $audience === 'partner' ? $userTypeId : null)
            ->whereIn('users.id', $ids->all())
            ->get();

        if ($users->isEmpty()) {
            throw ValidationException::withMessages([
                'user_ids' => [__('None of the selected people can receive this SMS.')],
            ]);
        }

        $shopName = $actor->shops()->orderBy('name')->value('name') ?: 'shop';

        $batch = BulkSmsBatch::create([
            'user_id' => $actor->id,
            'audience' => $audience,
            'sms_template_id' => $template->id,
            'template_name' => $template->name,
            'message' => $template->body,
            'recipient_count' => $users->count(),
            'user_type_id' => $audience === 'partner' ? $userTypeId : null,
        ]);

        $sent = 0;
        $failed = 0;
        $skipped = 0;

        foreach ($users as $user) {
            $row = $this->deliver($batch, $user, $template->body, $shopName);
            if ($row === 'sent') {
                $sent++;
            } elseif ($row === 'skipped') {
                $skipped++;
            } else {
                $failed++;
            }
        }

        $batch->update([
            'sent_count' => $sent,
            'failed_count' => $failed,
            'skipped_count' => $skipped,
        ]);

        return $batch->fresh(['recipients']) ?? $batch;
    }

    public function history(User $actor)
    {
        $this->people->authorizeActor($actor);

        return BulkSmsBatch::query()
            ->where('user_id', $actor->id)
            ->orderByDesc('id');
    }

    public function show(User $actor, BulkSmsBatch $batch): BulkSmsBatch
    {
        $this->people->authorizeActor($actor);
        abort_unless($batch->user_id === $actor->id, 403);
        $batch->load('recipients');

        return $batch;
    }

    protected function deliver(BulkSmsBatch $batch, User $user, string $templateBody, string $shopName): string
    {
        $phone = trim((string) $user->phone);
        $name = trim((string) $user->name) ?: 'Customer';

        if ($phone === '') {
            BulkSmsRecipient::create([
                'bulk_sms_batch_id' => $batch->id,
                'user_id' => $user->id,
                'name' => $name,
                'phone' => null,
                'status' => 'skipped',
                'error' => 'No mobile number',
            ]);

            return 'skipped';
        }

        $message = strtr($templateBody, [
            '{{name}}' => $name,
            '{{mobile}}' => $phone,
            '{{shop}}' => $shopName,
        ]);

        try {
            $this->sms->sendCustom($phone, $message);
            BulkSmsRecipient::create([
                'bulk_sms_batch_id' => $batch->id,
                'user_id' => $user->id,
                'name' => $name,
                'phone' => $phone,
                'status' => 'sent',
                'sent_at' => now(),
            ]);

            return 'sent';
        } catch (\Throwable $e) {
            BulkSmsRecipient::create([
                'bulk_sms_batch_id' => $batch->id,
                'user_id' => $user->id,
                'name' => $name,
                'phone' => $phone,
                'status' => 'failed',
                'error' => \Illuminate\Support\Str::limit($e->getMessage(), 180, ''),
            ]);

            return 'failed';
        }
    }
}
