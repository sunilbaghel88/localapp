<?php

namespace App\Http\Controllers\Api\Shop;

use App\Http\Controllers\Controller;
use App\Models\BulkSmsBatch;
use App\Services\Sms\BulkSmsService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class ShopBulkSmsController extends Controller
{
    public function __construct(protected BulkSmsService $bulkSms)
    {
    }

    public function templates(Request $request): JsonResponse
    {
        $data = $request->validate([
            'audience' => ['required', Rule::in(['customer', 'partner'])],
        ]);

        return response()->json([
            'templates' => $this->bulkSms->templatesFor($data['audience']),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'kind' => ['required', Rule::in(['customer', 'partner'])],
            'sms_template_id' => ['required', 'integer', 'exists:sms_templates,id'],
            'user_ids' => ['required', 'array', 'min:1', 'max:200'],
            'user_ids.*' => ['integer', 'exists:users,id'],
            'user_type_id' => ['nullable', 'integer', 'exists:user_types,id'],
        ]);

        $batch = $this->bulkSms->send(
            $request->user(),
            $data['kind'],
            $data['user_ids'],
            (int) $data['sms_template_id'],
            isset($data['user_type_id']) ? (int) $data['user_type_id'] : null,
        );

        return response()->json([
            'batch' => $batch->toApiArray(),
            'message' => __('SMS sent to :count people.', ['count' => $batch->sent_count]),
        ], 201);
    }

    public function index(Request $request): JsonResponse
    {
        $paginator = $this->bulkSms
            ->history($request->user())
            ->paginate((int) $request->integer('per_page', 20));

        $paginator->getCollection()->transform(
            fn (BulkSmsBatch $batch) => $batch->toApiArray()
        );

        return response()->json([
            'batches' => $paginator,
        ]);
    }

    public function show(Request $request, BulkSmsBatch $batch): JsonResponse
    {
        $batch = $this->bulkSms->show($request->user(), $batch);

        return response()->json([
            'batch' => $batch->toApiArray(),
        ]);
    }
}
