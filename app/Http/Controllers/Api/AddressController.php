<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Address;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Validation\ValidationException;

class AddressController extends Controller
{
    public function index(): JsonResponse
    {
        $addresses = Auth::user()->addresses()->orderBy('is_default', 'desc')->orderBy('created_at', 'desc')->get();
        return response()->json(['addresses' => $addresses]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $this->validatedAddress($request);

        if ($data['is_default'] ?? false) {
            Auth::user()->addresses()->update(['is_default' => false]);
        }

        $address = Address::create([
            'user_id' => Auth::id(),
            ...$this->addressAttributes($data),
        ]);

        if (Auth::user()->addresses()->count() === 1) {
            $address->update(['is_default' => true]);
        }

        return response()->json([
            'success' => true,
            'address' => $address,
            'message' => 'Address added successfully.',
        ]);
    }

    public function update(Request $request, Address $address): JsonResponse
    {
        if ($address->user_id !== Auth::id()) {
            return response()->json(['message' => 'Unauthorized.'], 403);
        }

        $data = $this->validatedAddress($request);

        if ($data['is_default'] ?? false) {
            Auth::user()->addresses()->where('id', '!=', $address->id)->update(['is_default' => false]);
        }

        $address->update([
            ...$this->addressAttributes($data),
            'is_default' => $data['is_default'] ?? $address->is_default,
        ]);

        return response()->json([
            'success' => true,
            'address' => $address,
            'message' => 'Address updated successfully.',
        ]);
    }

    public function destroy(Address $address): JsonResponse
    {
        if ($address->user_id !== Auth::id()) {
            return response()->json(['message' => 'Unauthorized.'], 403);
        }

        $address->delete();
        return response()->json(['message' => 'Address deleted successfully.']);
    }

    public function setDefault(Address $address): JsonResponse
    {
        if ($address->user_id !== Auth::id()) {
            return response()->json(['message' => 'Unauthorized.'], 403);
        }

        Auth::user()->addresses()->where('id', '!=', $address->id)->update(['is_default' => false]);
        $address->update(['is_default' => true]);

        return response()->json([
            'success' => true,
            'address' => $address,
            'message' => 'Default address updated.',
        ]);
    }

    /**
     * @return array<string, mixed>
     */
    protected function validatedAddress(Request $request): array
    {
        $data = $request->validate([
            'label' => 'nullable|string|max:255',
            'name' => 'required|string|max:255',
            'phone' => 'required|string|max:20',
            'address' => 'nullable|string|max:2000',
            'address_line1' => 'nullable|string|max:2000',
            'address_line2' => 'nullable|string|max:255',
            'city' => 'nullable|string|max:255',
            'state' => 'nullable|string|max:255',
            'country' => 'nullable|string|max:255',
            'postal_code' => 'nullable|string|max:20',
            'is_default' => 'nullable|boolean',
        ]);

        $line = trim((string) ($data['address'] ?? $data['address_line1'] ?? ''));
        if ($line === '') {
            throw ValidationException::withMessages([
                'address' => __('Address is required.'),
            ]);
        }
        $data['address_line1'] = $line;

        return $data;
    }

    /**
     * @param  array<string, mixed>  $data
     * @return array<string, mixed>
     */
    protected function addressAttributes(array $data): array
    {
        return [
            'label' => $data['label'] ?? null,
            'name' => $data['name'],
            'phone' => $data['phone'] ?? null,
            'address_line1' => $data['address_line1'],
            'address_line2' => null,
            'city' => $data['city'] ?? null,
            'state' => $data['state'] ?? null,
            'country' => $data['country'] ?? null,
            'postal_code' => $data['postal_code'] ?? null,
            'is_default' => $data['is_default'] ?? false,
        ];
    }
}
