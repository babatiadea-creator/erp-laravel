# Material Mutation Form - Dokumentasi Penggunaan

## Overview

Form input mutasi material untuk mencatat stock in/out material dengan API integration.

## File Structure

```
daily_report_app/lib/
├── models/
│   └── material_mutation_model.dart          # Model data
├── services/
│   └── material_mutation_service.dart        # Service API
├── widgets/
│   └── material_mutation_form_widget.dart    # Widget form
└── screens/
    └── material_mutation_screen.dart         # Screen utama
```

## Cara Penggunaan

### 1. Basic Usage

```dart
import 'package:flutter/material.dart';
import 'screens/material_mutation_screen.dart';

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: MaterialMutationScreen(
        baseUrl: 'http://10.0.2.2:8000', // Ganti dengan URL API Anda
        authToken: 'your_auth_token',      // Optional: Token autentikasi
      ),
    );
  }
}
```

### 2. Dengan Navigator

```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => MaterialMutationScreen(
      baseUrl: 'http://10.0.2.2:8000',
      authToken: 'your_auth_token',
    ),
  ),
);
```

### 3. Dalam Bottom Navigation / Tab

```dart
class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    // Screen lainnya...
    MaterialMutationScreen(
      baseUrl: 'http://10.0.2.2:8000',
      authToken: 'your_token',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          // Items lainnya...
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2),
            label: 'Mutasi Material',
          ),
        ],
      ),
    );
  }
}
```

## Fitur

### Form Fields

| Field       | Tipe     | Required | Description                           |
| ----------- | -------- | -------- | ------------------------------------- |
| Material    | Dropdown | Ya       | Pilih material dari API               |
| Tipe Mutasi | Dropdown | Ya       | Stock In (Masuk) / Stock Out (Keluar) |
| Quantity    | Number   | Ya       | Jumlah material (decimal)             |
| Keterangan  | Text     | Tidak    | Catatan tambahan (opsional)           |

### UI Features

- **Loading Indicator**: Loading spinner saat submit
- **Snackbar Notifications**:
    - Hijau untuk sukses
    - Merah untuk error
- **Form Validation**: Validasi otomatis semua field
- **Stock Out Confirmation**: Konfirmasi sebelum stock out
- **Material Refresh**: Tombol refresh untuk update data material
- **Responsive Design**: Menyesuaikan ukuran layar

## API Endpoints

### Get Materials (untuk dropdown)

```
GET /api/materials
```

### Submit Material Mutation

```
POST /api/material-mutations

Body:
{
  "material_id": 1,
  "type": "in",
  "qty": 10.5,
  "description": "Optional description"
}
```

## Error Handling

Service menangani berbagai jenis error:

1. **Connection Error**: Tidak dapat terhubung ke server
2. **Timeout Error**: Koneksi timeout (30 detik)
3. **Validation Error**: Error validasi dari API
4. **Format Error**: Format response tidak valid
5. **Stock Error**: Stok tidak mencukupi (untuk stock out)

## Customization

### Mengubah Warna

```dart
// Di material_mutation_form_widget.dart
ElevatedButton.styleFrom(
  backgroundColor: Colors.blue, // Ganti warna utama
  foregroundColor: Colors.white,
)
```

### Menambah Field

1. Tambahkan controller di `_MaterialMutationFormWidgetState`
2. Tambahkan field widget di `build()` method
3. Update method `_clearForm()`
4. Update model `MaterialMutation` jika perlu

### Mengubah Base URL

```dart
MaterialMutationScreen(
  baseUrl: 'https://your-api-domain.com', // Ganti dengan URL Anda
)
```

## Contoh Response API

### Success Response (201)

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

### Error Response (400 - Stok tidak cukup)

```json
{
    "success": false,
    "message": "Stok tidak mencukupi. Stok tersedia: 5"
}
```

### Validation Error (422)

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

## Notes

- Pastikan API server sudah running sebelum menggunakan form
- Untuk Android Emulator, gunakan `http://10.0.2.2:8000` sebagai base URL
- Untuk iOS Simulator, gunakan `http://localhost:8000`
- Untuk device fisik, gunakan IP address komputer Anda
- Token autentikasi bersifat optional, sesuaikan dengan kebutuhan API Anda
