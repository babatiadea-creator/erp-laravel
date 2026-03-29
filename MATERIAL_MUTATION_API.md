# Material Mutation API

## Overview

API untuk mengelola mutasi material (stock in/out) dengan otomatis update stock.

## Endpoints

### 1. Create Material Mutation

**POST** `/api/material-mutations`

**Request Body:**

```json
{
    "material_id": 1,
    "type": "in",
    "qty": 10.5,
    "description": "Optional description"
}
```

**Response (201):**

```json
{
    "success": true,
    "message": "Material mutation berhasil ditambahkan.",
    "data": {
        "id": 1,
        "material_id": 1,
        "type": "in",
        "qty": 10.5,
        "description": "Optional description",
        "created_at": "2026-03-29T11:56:00.000000Z",
        "updated_at": "2026-03-29T11:56:00.000000Z",
        "material": {
            "id": 1,
            "name": "Semen",
            "unit": "sak",
            "price": "55000.00"
        }
    }
}
```

**Error Response (400) - Stok tidak cukup:**

```json
{
    "success": false,
    "message": "Stok tidak mencukupi. Stok tersedia: 5"
}
```

**Error Response (422) - Validasi gagal:**

```json
{
    "success": false,
    "message": "Validasi gagal.",
    "errors": {
        "material_id": ["Material tidak ditemukan."],
        "type": ["Tipe mutasi harus \"in\" atau \"out\"."],
        "qty": ["Quantity harus lebih besar dari 0."]
    }
}
```

### 2. Get All Mutations

**GET** `/api/material-mutations`

### 3. Get Mutation by ID

**GET** `/api/material-mutations/{id}`

### 4. Get Mutations by Material ID

**GET** `/api/materials/{materialId}/mutations`

## Business Logic

**Stock In:** Menambah quantity ke stock material
**Stock Out:** Mengurangi quantity dengan validasi stok mencukupi
**Transaction:** Semua operasi dalam database transaction

## Validation Rules

| Field       | Rules                                  |
| ----------- | -------------------------------------- |
| material_id | Required, integer, exists in materials |
| type        | Required, in:in,out                    |
| qty         | Required, numeric, min:0.01            |
| description | Optional, string, max:1000             |

## Files Created

1. `app/Models/MaterialMutation.php`
2. `app/Http/Controllers/MaterialMutationController.php`
3. `app/Services/MaterialMutationService.php`
4. `app/Http/Requests/StoreMaterialMutationRequest.php`
5. Updated `routes/api.php`
