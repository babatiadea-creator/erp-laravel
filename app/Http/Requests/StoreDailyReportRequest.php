<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\Validator;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Http\Exceptions\HttpResponseException;

class StoreDailyReportRequest extends FormRequest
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
            'project_id' => 'required|exists:projects,id',
            'date' => 'required|date',
            'weather' => 'required|string',
            'worker_count' => 'nullable|integer|min:0',
            'materials' => 'required|array|min:1',
            'materials.*.material_id' => 'required|exists:materials,id',
            'materials.*.rap_item_id' => 'required|exists:rap_items,id',
            'materials.*.qty' => 'required|numeric|min:1',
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
            'project_id.required' => 'Project ID harus diisi.',
            'project_id.exists' => 'Project tidak ditemukan.',
            'date.required' => 'Tanggal harus diisi.',
            'date.date' => 'Format tanggal tidak valid.',
            'weather.required' => 'Cuaca harus diisi.',
            'materials.required' => 'Material harus diisi.',
            'materials.min' => 'Minimal harus ada 1 material.',
            'materials.*.material_id.required' => 'Material ID harus diisi.',
            'materials.*.material_id.exists' => 'Material tidak ditemukan.',
            'materials.*.qty.required' => 'Quantity harus diisi.',
            'materials.*.qty.numeric' => 'Quantity harus berupa angka.',
            'materials.*.rap_item_id.required' => 'RAP Item harus dipilih.',
            'materials.*.rap_item_id.exists' => 'RAP Item tidak ditemukan.',
            'materials.*.qty.min' => 'Quantity minimal 1.',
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
