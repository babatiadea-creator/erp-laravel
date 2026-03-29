# Daily Report Approval System

## Overview

Sistem approval untuk daily reports memungkinkan workflow persetujuan sebelum data dapat diproses lebih lanjut. Setiap daily report memiliki status yang menunjukkan tahap approval-nya.

## Status Flow

```
draft → submitted → approved
   ↓         ↓
   └───→ rejected ←──┘
```

### Status Values

- **draft**: Laporan baru dibuat, belum disubmit untuk approval
- **submitted**: Laporan sudah disubmit menunggu review admin
- **approved**: Laporan sudah diapprove oleh admin
- **rejected**: Laporan ditolak oleh admin, dapat diedit dan disubmit ulang

## Database Changes

### Migration

File: `database/migrations/2026_03_29_140000_add_status_to_daily_reports_table.php`

```php
$table->enum('status', ['draft', 'submitted', 'approved', 'rejected'])->default('draft')->after('worker_count');
```

## Model Changes

### DailyReport Model

File: `app/Models/DailyReport.php`

**Constants:**

```php
const STATUS_DRAFT = 'draft';
const STATUS_SUBMITTED = 'submitted';
const STATUS_APPROVED = 'approved';
const STATUS_REJECTED = 'rejected';
```

**Helper Methods:**

- `isDraft()`: Cek apakah status draft
- `isSubmitted()`: Cek apakah status submitted
- `isApproved()`: Cek apakah status approved
- `isRejected()`: Cek apakah status rejected
- `canBeSubmitted()`: Cek apakah bisa disubmit (draft atau rejected)
- `canBeReviewed()`: Cek apakah bisa direview (submitted)

## API Endpoints

### Base URL: `/api/daily-reports`

| Method | Endpoint        | Description                              |
| ------ | --------------- | ---------------------------------------- |
| GET    | `/`             | Get list daily reports dengan filter     |
| POST   | `/`             | Create daily report baru (status: draft) |
| GET    | `/{id}`         | Get detail daily report                  |
| POST   | `/{id}/submit`  | Submit untuk approval                    |
| POST   | `/{id}/approve` | Approve laporan                          |
| POST   | `/{id}/reject`  | Reject laporan                           |

## Validation Rules

### ApproveDailyReportRequest

```php
'notes' => 'nullable|string|max:1000'
```

### RejectDailyReportRequest

```php
'reason' => 'required|string|max:1000'
```

## Business Logic

### DailyReportService Methods

1. **submit(int $id)**
    - Validasi: Status harus draft atau rejected
    - Action: Update status ke submitted
    - Log: Record perubahan status

2. **approve(int $id, ?string $notes = null)**
    - Validasi: Status harus submitted
    - Action: Update status ke approved
    - Log: Record approval dengan notes

3. **reject(int $id, string $reason)**
    - Validasi: Status harus submitted
    - Action: Update status ke rejected
    - Log: Record rejection dengan reason

4. **getPaginated(array $filters)**
    - Filter: project_id, status, date_from, date_to
    - Pagination: Default 15 items per page
    - Relations: Load project dan materialUsages.material

## Implementation Files

### New Files Created:

1. `database/migrations/2026_03_29_140000_add_status_to_daily_reports_table.php`
2. `app/Http/Requests/SubmitDailyReportRequest.php`
3. `app/Http/Requests/ApproveDailyReportRequest.php`
4. `app/Http/Requests/RejectDailyReportRequest.php`
5. `DAILY_REPORT_APPROVAL_SYSTEM.md`

### Modified Files:

1. `app/Models/DailyReport.php` - Added status constants dan helper methods
2. `app/Services/DailyReportService.php` - Added approval methods
3. `app/Http/Controllers/DailyReportController.php` - Added approval endpoints
4. `routes/api.php` - Added new routes

## Notes

- Semua response menggunakan Bahasa Indonesia untuk message
- Logging dilakukan untuk setiap perubahan status (audit trail)
- Status default adalah 'draft' saat create
- User bisa submit ulang setelah direject
- Admin bisa menambahkan notes saat approve
- Admin wajib memberikan reason saat reject
