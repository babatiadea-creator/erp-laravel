<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rules\File;

class StoreDailyReportPhotoRequest extends FormRequest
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
     * @return array<string, \Illuminate\Contracts\Validation\ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            'photo' => [
                'required',
                'image',
                File::image()
                    ->max(2 * 1024) // 2MB max
                    ->types(['jpg', 'jpeg', 'png']),
            ],
            'type' => [
                'required',
                'string',
                'in:before,progress,after',
            ],
        ];
    }

    /**
     * Get custom error messages for validator errors.
     *
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'photo.required' => 'Foto wajib diupload.',
            'photo.image' => 'File harus berupa gambar.',
            'photo.max' => 'Ukuran file maksimal 2MB.',
            'type.required' => 'Tipe foto wajib dipilih.',
            'type.in' => 'Tipe foto harus salah satu dari: before, progress, after.',
        ];
    }
}
