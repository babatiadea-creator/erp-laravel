# Contoh Penggunaan Camera Service

## 1. Dependency yang diperlukan (pubspec.yaml)

```yaml
dependencies:
    flutter:
        sdk: flutter
    http: ^1.2.0
    image_picker: ^1.0.7
    path: ^1.8.3
```

## 2. Cara Menggunakan Camera Service

### Import yang diperlukan

```dart
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../services/camera_service.dart';
```

### Inisialisasi Camera Service

```dart
// Buat instance CameraService
final cameraService = CameraService(
  baseUrl: 'https://your-api-domain.com',
);

// Set token untuk authentication
cameraService.setToken('your-auth-token');
```

### Mengambil Foto dari Kamera

```dart
// Cara 1: Ambil foto saja
File? photo = await cameraService.takePhotoFromCamera();

if (photo != null) {
  print('Foto berhasil diambil: ${photo.path}');

  // Gunakan file foto sesuai kebutuhan
  // Misalnya: tampilkan di Image.file(photo)
}
```

### Mengambil Foto dari Galeri

```dart
// Pilih foto dari galeri
File? photo = await cameraService.pickPhotoFromGallery();

if (photo != null) {
  print('Foto dipilih: ${photo.path}');
}
```

### Upload Foto ke API

```dart
// Upload foto yang sudah dipilih
final result = await cameraService.uploadPhoto(
  photoFile: photo,
  dailyReportId: 123,
  description: 'Foto dokumentasi',
);

if (result['success']) {
  print('Upload berhasil: ${result['message']}');
  print('Data: ${result['data']}');
} else {
  print('Upload gagal: ${result['message']}');
}
```

### Mengambil Foto dan Langsung Upload

```dart
// Cara 2: Ambil foto dan upload sekaligus
final result = await cameraService.takeAndUploadPhoto(
  dailyReportId: 123,
  description: 'Foto dari Daily Report',
);

if (result['success']) {
  print('Foto berhasil diambil dan diupload!');
} else {
  print('Gagal: ${result['message']}');
}
```

## 3. Contoh Widget Lengkap

Gunakan widget `PhotoUploadWidget` yang sudah dibuat:

```dart
import 'package:flutter/material.dart';
import '../services/camera_service.dart';
import '../widgets/photo_upload_widget.dart';

class MyScreen extends StatefulWidget {
  @override
  _MyScreenState createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen> {
  late CameraService _cameraService;

  @override
  void initState() {
    super.initState();
    _cameraService = CameraService(
      baseUrl: 'https://your-api-domain.com',
    );
    _cameraService.setToken('your-auth-token');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Upload Foto')),
      body: SingleChildScrollView(
        child: PhotoUploadWidget(
          dailyReportId: 123,
          cameraService: _cameraService,
        ),
      ),
    );
  }
}
```

## 4. Konfigurasi Android

Pastikan di file `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Permission untuk kamera -->
    <uses-permission android:name="android.permission.CAMERA"/>

    <!-- Permission untuk storage -->
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>

    <application>
        ...
    </application>
</manifest>
```

## 5. Konfigurasi iOS

Di file `ios/Runner/Info.plist`:

```xml
<dict>
    <!-- Permission untuk kamera -->
    <key>NSCameraUsageDescription</key>
    <string>Aplikasi ini membutuhkan akses kamera untuk mengambil foto</string>

    <!-- Permission untuk photo library -->
    <key>NSPhotoLibraryUsageDescription</key>
    <string>Aplikasi ini membutuhkan akses galeri untuk memilih foto</string>

    <!-- Permission untuk photo library (write) -->
    <key>NSPhotoLibraryAddUsageDescription</key>
    <string>Aplikasi ini membutuhkan akses untuk menyimpan foto</string>
</dict>
```

## 6. Struktur API Laravel

Endpoint yang digunakan: `POST /api/daily-report-photos`

Request format (multipart/form-data):

- `photo` (file): File foto
- `daily_report_id` (int): ID daily report
- `description` (string, optional): Deskripsi foto

Response format:

```json
{
    "success": true,
    "data": {
        "id": 1,
        "filename": "photo_123.jpg",
        "url": "https://storage.example.com/photos/photo_123.jpg"
    },
    "message": "Foto berhasil diupload"
}
```

## 7. Tips Penggunaan

1. **Kompresi Otomatis**: Foto dikompres otomatis dengan `imageQuality: 85`
2. **Ukuran Maksimal**: Foto di-resize maksimal 1920x1080 pixel
3. **Timeout**: Upload timeout setelah 60 detik
4. **Error Handling**: Semua error ditangani dan mengembalikan pesan yang jelas
5. **Debug**: Aktifkan print statement untuk melihat request/response di console
