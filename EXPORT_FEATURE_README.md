# Export Feature Documentation

Dokumentasi lengkap untuk fitur export PDF dan Excel di Laravel.

## Packages Installed

### 1. barryvdh/laravel-dompdf (v3.1)

- **Purpose:** Generate PDF files from Blade views
- **Documentation:** https://github.com/barryvdh/laravel-dompdf

### 2. maatwebsite/excel (v3.1)

- **Purpose:** Export/Import Excel & CSV files
- **Documentation:** https://laravel-excel.com/

---

## Configuration Files

### config/dompdf.php

Konfigurasi untuk DomPDF:

- `default_paper_size` - Ukuran kertas default (A4, Letter, dll)
- `default_font` - Font default
- `isHtml5ParserEnabled` - Enable HTML5 parser
- `isRemoteEnabled` - Enable remote images/CSS

### config/excel.php

Konfigurasi untuk Excel:

- `exports` - Pengaturan export
- `imports` - Pengaturan import
- `default_generator` - Generator default (Xlsx, Csv, dll)

---

## File Structure

```
app/
├── Exports/
│   └── ExampleExport.php          # Export class untuk Excel/CSV
├── Http/
│   └── Controllers/
│       └── ExportController.php   # Controller untuk export
resources/
└── views/
    └── exports/
        └── users-pdf.blade.php    # Template untuk PDF
routes/
└── web.php                        # Export routes
```

---

## Usage

### Routes

| Method | URL                   | Description            |
| ------ | --------------------- | ---------------------- |
| GET    | `/export/excel`       | Download Excel file    |
| GET    | `/export/csv`         | Download CSV file      |
| GET    | `/export/pdf`         | Download PDF file      |
| GET    | `/export/pdf/preview` | Preview PDF in browser |

### Route Names

```php
route("export.excel")
route("export.csv")
route("export.pdf")
route("export.pdf.preview")
```

---

## Excel Export

### Basic Export Class

```php
<?php

namespace App\Exports;

use Maatwebsite\Excel\Concerns\FromCollection;
use Maatwebsite\Excel\Concerns\WithHeadings;

class UsersExport implements FromCollection, WithHeadings
{
    protected $data;

    public function __construct($data)
    {
        $this->data = $data;
    }

    public function collection()
    {
        return $this->data;
    }

    public function headings(): array
    {
        return ["No", "Nama", "Email"];
    }
}
```

### Available Interfaces

```php
// FromCollection - Export dari Collection
use Maatwebsite\Excel\Concerns\FromCollection;

// FromQuery - Export dari Query Builder
use Maatwebsite\Excel\Concerns\FromQuery;

// FromArray - Export dari Array
use Maatwebsite\Excel\Concerns\FromArray;

// WithHeadings - Tambah header
use Maatwebsite\Excel\Concerns\WithHeadings;

// WithMapping - Transform data per row
use Maatwebsite\Excel\Concerns\WithMapping;

// WithStyles - Styling Excel
use Maatwebsite\Excel\Concerns\WithStyles;
```

### Controller Usage

```php
use App\Exports\UsersExport;
use Maatwebsite\Excel\Facades\Excel;

// Download Excel
return Excel::download(new UsersExport($data), "users.xlsx");

// Download CSV
return Excel::download(new UsersExport($data), "users.csv", Excel::CSV);
```

---

## PDF Export

### Basic Usage

```php
use Barryvdh\DomPDF\Facade\Pdf;

// Download PDF
$pdf = Pdf::loadView("exports.users-pdf", [
    "users" => $users,
    "title" => "Daftar Users",
]);
return $pdf->download("users.pdf");

// Stream/Preview PDF
return $pdf->stream("users.pdf");

// Set paper size
$pdf->setPaper("a4", "landscape");
```

### Available Methods

```php
// Load dari view
Pdf::loadView("view.name", $data);

// Load dari HTML string
Pdf::loadHtml("<h1>Hello World</h1>");

// Set paper
$pdf->setPaper("a4", "portrait");
$pdf->setPaper("letter", "landscape");

// Download
$pdf->download("filename.pdf");

// Stream (preview di browser)
$pdf->stream("filename.pdf");

// Save ke storage
$pdf->save(storage_path("app/public/file.pdf"));
```

### Blade Template Tips

```html
<!-- Gunakan font DejaVu Sans untuk karakter Indonesia -->
<style>
    body {
        font-family: "DejaVu Sans", Arial, sans-serif;
    }
</style>

<!-- Break page -->
<div style="page-break-after: always;"></div>
```

---

## Troubleshooting

### Issue: PDF tidak menampilkan karakter Indonesia

**Solution:** Gunakan font DejaVu Sans

```css
body {
    font-family: "DejaVu Sans", Arial, sans-serif;
}
```

### Issue: Remote images tidak muncul di PDF

**Solution:** Enable remote di config

```php
// config/dompdf.php
"isRemoteEnabled" => true,
```

---

## Quick Reference

### Facades

```php
use Maatwebsite\Excel\Facades\Excel;
use Barryvdh\DomPDF\Facade\Pdf;
```

### Common Patterns

```php
// Pattern 1: Simple Export
return Excel::download(new Export($data), "file.xlsx");

// Pattern 2: With Filter
$data = Model::where("status", "active")->get();
return Excel::download(new Export($data), "file.xlsx");

// Pattern 3: PDF dari Blade
$pdf = Pdf::loadView("exports.template", $data);
return $pdf->download("file.pdf");
```

---

## Checklist Implementasi

- [x] Install `barryvdh/laravel-dompdf`
- [x] Install `maatwebsite/excel`
- [x] Publish config dompdf
- [x] Publish config excel
- [x] Create Export class (`app/Exports/ExampleExport.php`)
- [x] Create ExportController (`app/Http/Controllers/ExportController.php`)
- [x] Create PDF template (`resources/views/exports/users-pdf.blade.php`)
- [x] Add export routes (`routes/web.php`)

---

**Last Updated:** 29 Maret 2026
**Version:** 1.0.0
