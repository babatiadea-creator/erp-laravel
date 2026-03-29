<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\Validator;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Http\Exceptions\HttpResponseException;

class StoreMaterialMutationRequest extends FormRequest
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
            'material_id' => 'required|integer|exists:materials,id',
            'type' => 'required|in:in,out',
            'qty' => 'required|numeric|min:0.01',
            'description' => 'nullable|string|max:1000',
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
            'material_id.required' => 'Material ID harus diisi.',
            'material_id.integer' => 'Material ID harus berupa angka.',
            'material_id.exists' => 'Material tidak ditemukan.',
            'type.required' => 'Tipe mutasi harus diisi.',
            'type.in' => 'Tipe mutasi harus "in" atau "out".',
            'qty.required' => 'Quantity harus diisi.',
            'qty.numeric' => 'Quantity harus berupa angka.',
            'qty.min' => 'Quantity harus lebih besar dari 0.',
            'description.string' => 'Deskripsi harus berupa teks.',
            'description.max' => 'Deskripsi maksimal 1000 karakter.',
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
