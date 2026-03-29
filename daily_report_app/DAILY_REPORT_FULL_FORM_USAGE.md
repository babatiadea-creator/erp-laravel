# Daily Report Full Form - Penggunaan

## Deskripsi

`DailyReportFullFormScreen` adalah halaman form lengkap untuk input Daily Report konstruksi yang mencakup semua section:

- **A. Header**: Project, Date, Weather
- **B. Material**: Dynamic list material dengan Qty dan RAP Item ID
- **C. Tenaga Kerja**: Jumlah pekerja
- **D. Alat Berat**: Dynamic list alat dengan HM Start, HM End, dan foto
- **E. Foto Progress**: Before, Progress, After
- **F. Mutasi Material**: Dynamic list mutasi (Stock In/Out)

## Cara Penggunaan

### 1. Import Screen

```dart
import 'screens/daily_report_full_form_screen.dart';
```

### 2. Navigasi ke Screen

```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => DailyReportFullFormScreen(
      baseUrl: 'http://your-api-url.com',
      token: 'your-auth-token', // Opsional
    ),
  ),
);
```

### 3. Contoh Lengkap dengan Tombol

```dart
import 'package:flutter/material.dart';
import 'screens/daily_report_full_form_screen.dart';

class HomeScreen extends StatelessWidget {
  final String baseUrl = 'http://192.168.1.100:8000';
  final String? token = 'your-auth-token';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ERP Konstruksi'),
      ),
      body: Center(
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DailyReportFullFormScreen(
                  baseUrl: baseUrl,
                  token: token,
                ),
              ),
            );
          },
          icon: Icon(Icons.add),
          label: Text('Buat Daily Report'),
        ),
      ),
    );
  }
}
```

## Parameter

| Parameter | Tipe      | Required | Deskripsi                        |
| --------- | --------- | -------- | -------------------------------- |
| `baseUrl` | `String`  | Ya       | URL base API backend             |
| `token`   | `String?` | Tidak    | Token autentikasi (Bearer token) |

## Alur Kerja

### 1. Load Data Awal

Screen akan otomatis memuat:

- List project dari API `/api/projects`
- List material dari API `/api/materials`

### 2. Input Data

User mengisi semua section:

- Pilih project, tanggal, dan cuaca
- Tambah material satu per satu (bisa multiple)
- Input jumlah tenaga kerja
- Tambah alat berat (bisa multiple) + foto
- Ambil foto Before, Progress, After
- Tambah mutasi material (bisa multiple)

### 3. Submit

Saat tombol **SUBMIT** ditekan:

1. Validasi semua field wajib
2. Kirim data ke API `/api/daily-reports`
3. Dapatkan `reportId` dari response
4. Submit equipment usage ke `/api/daily-reports/{id}/equipment`
5. Submit material mutations ke `/api/material-mutations`
6. Upload foto ke `/api/daily-reports/{id}/photos`
7. Tampilkan notifikasi sukses/gagal

## API Endpoints yang Digunakan

| Method | Endpoint                            | Digunakan untuk           |
| ------ | ----------------------------------- | ------------------------- |
| GET    | `/api/projects`                     | Load list project         |
| GET    | `/api/materials`                    | Load list material        |
| POST   | `/api/daily-reports`                | Submit daily report utama |
| POST   | `/api/daily-reports/{id}/equipment` | Submit data alat          |
| POST   | `/api/material-mutations`           | Submit mutasi material    |
| POST   | `/api/daily-reports/{id}/photos`    | Upload foto               |

## Fitur

### ✅ Dynamic List

- Material: Bisa tambah/hapus material
- Equipment: Bisa tambah/hapus alat
- Mutation: Bisa tambah/hapus mutasi

### ✅ Validasi

- Semua field wajib divalidasi
- HM End harus >= HM Start
- Qty harus > 0
- RAP Item ID harus > 0

### ✅ Foto

- Kamera langsung (bukan gallery)
- Preview foto setelah diambil
- Hapus dan ambil ulang foto

### ✅ Loading State

- Loading indicator saat submit
- Disable button saat processing
- Snackbar untuk feedback

### ✅ Error Handling

- Timeout handling
- Network error handling
- Validation error handling

## Contoh Response API

### Daily Report Response

```json
{
    "success": true,
    "data": {
        "id": 123,
        "project_id": 1,
        "date": "2026-03-29",
        "weather": "Cerah",
        "created_at": "2026-03-29T12:00:00.000000Z"
    },
    "message": "Daily report berhasil disimpan"
}
```

## Tips Penggunaan

1. **Token Auth**: Pastikan token valid sebelum membuka form
2. **Koneksi Internet**: Pastikan koneksi stabil saat submit
3. **Foto**: Gunakan pencahayaan yang baik untuk foto alat
4. **Validasi**: Periksa kembali data sebelum submit
5. **Multiple Items**: Manfaatkan fitur dynamic list untuk input banyak data sekaligus

## Troubleshooting

### Error: "Project harus dipilih"

- Pastikan API `/api/projects` mengembalikan data

### Error: "Material harus dipilih"

- Pastikan API `/api/materials` mengembalikan data

### Error: "Koneksi timeout"

- Periksa URL base API
- Pastikan server backend berjalan
- Cek koneksi internet

### Error: "Gagal menyimpan daily report"

- Periksa format data yang dikirim
- Cek log di backend untuk detail error

## Customization

### Mengubah Opsi Cuaca

Edit `_weatherOptions` di dalam class:

```dart
final List<String> _weatherOptions = [
  'Cerah',
  'Berawan',
  'Mendung',
  'Hujan Ringan',
  'Hujan Deras',
  // Tambah opsi lain di sini
];
```

### Mengubah Warna Section

Setiap section memiliki warna berbeda:

- Header: Blue
- Material: Green
- Tenaga Kerja: Purple
- Alat: Orange
- Foto: Teal
- Mutasi: Indigo

Ubah warna dengan mengganti `Colors.[color]` di method `_build[Section]Section()`.

## Dependencies

Pastikan dependencies berikut ada di `pubspec.yaml`:

```yaml
dependencies:
    flutter:
        sdk: flutter
    http: ^1.1.0
    image_picker: ^1.0.4
```

## File Structure

```
daily_report_app/
├── lib/
│   ├── models/
│   │   ├── daily_report_model.dart
│   │   ├── equipment_usage_model.dart
│   │   └── material_mutation_model.dart
│   ├── services/
│   │   ├── api_service.dart
│   │   ├── equipment_service.dart
│   │   ├── material_mutation_service.dart
│   │   └── camera_service.dart
│   └── screens/
│       └── daily_report_full_form_screen.dart  ← File ini
└── DAILY_REPORT_FULL_FORM_USAGE.md  ← Dokumentasi
```
