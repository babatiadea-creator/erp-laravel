<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\Validator;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Http\Exceptions\HttpResponseException;

class StoreEquipmentUsageRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, \Illuminate\Contracts\Validation\ValidationRule|array|string>
     */
    public function rules(): array
    {
        return [
            'equipment_name' => 'required|string|max:255',
            'hm_start' => 'required|numeric|min:0',
            'hm_end' => 'required|numeric|min:0|gte:hm_start',
            'photo' => 'nullable|image|mimes:jpeg,png,jpg,gif|max:2048',
        ];
    }

    /**
     * Get custom messages for validation errors.
     *
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'equipment_name.required' => 'Nama equipment harus diisi.',
            'equipment_name.string' => 'Nama equipment harus berupa teks.',
            'equipment_name.max' => 'Nama equipment maksimal 255 karakter.',
            'hm_start.required' => 'HM Start harus diisi.',
            'hm_start.numeric' => 'HM Start harus berupa angka.',
            'hm_start.min' => 'HM Start minimal 0.',
            'hm_end.required' => 'HM End harus diisi.',
            'hm_end.numeric' => 'HM End harus berupa angka.',
            'hm_end.min' => 'HM End minimal 0.',
            'hm_end.gte' => 'HM End harus lebih besar atau sama dengan HM Start.',
            'photo.image' => 'File harus berupa gambar.',
            'photo.mimes' => 'Format gambar harus jpeg, png, jpg, atau gif.',
            'photo.max' => 'Ukuran gambar maksimal 2MB.',
        ];
    }

    /**
     * Handle a failed validation attempt.
     *
     * @param Validator $validator
     * @throws HttpResponseException
     */
    protected function failedValidation(Validator $validator): void
    {
        throw new HttpResponseException(
            response()->json([
                'success' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors(),
            ], 422)
        );
    }
}
