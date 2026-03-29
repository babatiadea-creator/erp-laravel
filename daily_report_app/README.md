# Daily Report App

Aplikasi Mobile Flutter untuk input Daily Report yang terhubung dengan API Laravel.

## Struktur Project

```
daily_report_app/
├── lib/
│   ├── main.dart                    # Entry point aplikasi
│   ├── models/
│   │   └── daily_report_model.dart  # Model data
│   ├── screens/
│   │   └── daily_report_screen.dart # Halaman form input
│   └── services/
│       └── api_service.dart         # Service untuk API call
├── pubspec.yaml                     # Dependencies
└── README.md
```

## Fitur

- Input Daily Report dengan:
    - Pilih Project (dropdown)
    - Pilih Tanggal (date picker)
    - Pilih Cuaca (dropdown)
    - Input Material (bisa multiple):
        - Material (dropdown)
        - Qty (number input)
        - RAP Item ID (number input)
- Kirim data ke API Laravel

## Cara Menjalankan

### 1. Install Flutter SDK

Pastikan Flutter sudah terinstall di sistem Anda.

- Download: https://docs.flutter.dev/get-started/install

### 2. Install Dependencies

```bash
cd daily_report_app
flutter pub get
```

### 3. Konfigurasi API URL

Buka file `lib/main.dart` dan ubah `baseUrl` sesuai dengan server Laravel Anda:

```dart
apiService: ApiService(
  baseUrl: "http://10.0.2.2:8000", // Android emulator (localhost)
  // baseUrl: "http://localhost:8000", // iOS simulator
  // baseUrl: "http://YOUR_IP:8000", // Real device
),
```

### 4. Jalankan Aplikasi

```bash
flutter run
```

## API Endpoint

Aplikasi ini mengirim data ke endpoint:

```
POST /api/daily-reports
```

**Request Body:**

```json
{
    "project_id": 1,
    "date": "2024-01-15",
    "weather": "Cerah",
    "materials": [
        {
            "material_id": 1,
            "qty": 10,
            "rap_item_id": 1
        }
    ]
}
```

## Dependencies

- `dio` - HTTP client untuk API call
- `intl` - Format tanggal
- `provider` - State management (opsional)
- `cupertino_icons` - iOS style icons

## Catatan

- Pastikan API Laravel sudah berjalan dan CORS sudah dikonfigurasi
- Untuk Android emulator, gunakan `10.0.2.2` untuk akses localhost
- Untuk real device, gunakan IP address server Laravel
