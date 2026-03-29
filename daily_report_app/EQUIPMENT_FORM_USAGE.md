# Equipment Form - Cara Penggunaan

Dokumentasi lengkap untuk form input alat berat (HM) dengan fitur ambil foto.

## 📁 File yang Dibuat

### 1. Model (`lib/models/equipment_usage_model.dart`)

```dart
class EquipmentUsage {
  final String equipmentName;
  final int hmStart;
  final int hmEnd;

  // Methods: toJson(), fromJson(), isValid()
}
```

### 2. Service (`lib/services/equipment_service.dart`)

```dart
class EquipmentService {
  final String baseUrl;

  Future<Map<String, dynamic>> submitEquipmentUsage({
    required int dailyReportId,
    required EquipmentUsage equipment,
    File? photo,
  });
}
```

### 3. Widget (`lib/widgets/equipment_form_widget.dart`)

```dart
EquipmentFormWidget({
  required int dailyReportId,
  required EquipmentService equipmentService,
  required CameraService cameraService,
  VoidCallback? onSubmitted,
})
```

### 4. Screen (`lib/screens/equipment_input_screen.dart`)

```dart
EquipmentInputScreen({
  required int dailyReportId,
  required String baseUrl,
  String? authToken,
})
```

## 🚀 Cara Penggunaan

### Cara 1: Menggunakan Screen (Paling Mudah)

```dart
import 'screens/equipment_input_screen.dart';

// Navigasi ke screen input equipment
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => EquipmentInputScreen(
      dailyReportId: 123,
      baseUrl: 'http://10.0.2.2:8000',
      authToken: 'your_token_here', // Opsional
    ),
  ),
);
```

### Cara 2: Menggunakan Widget (Lebih Fleksibel)

```dart
import 'widgets/equipment_form_widget.dart';
import 'services/equipment_service.dart';
import 'services/camera_service.dart';

class MyScreen extends StatefulWidget {
  @override
  _MyScreenState createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen> {
  late EquipmentService _equipmentService;
  late CameraService _cameraService;

  @override
  void initState() {
    super.initState();

    // Inisialisasi services
    _equipmentService = EquipmentService(baseUrl: 'http://10.0.2.2:8000');
    _cameraService = CameraService(baseUrl: 'http://10.0.2.2:8000');

    // Set token jika perlu autentikasi
    _equipmentService.setToken('your_token_here');
    _cameraService.setToken('your_token_here');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: EquipmentFormWidget(
        dailyReportId: 123,
        equipmentService: _equipmentService,
        cameraService: _cameraService,
        onSubmitted: () {
          // Callback setelah berhasil submit
          print('Data berhasil disimpan!');
          // Refresh data atau navigasi ke halaman lain
        },
      ),
    );
  }
}
```

## 📋 Fitur yang Tersedia

### ✅ Form Input

- **Equipment Name**: Input text untuk nama alat
- **HM Start**: Input angka untuk hour meter awal
- **HM End**: Input angka untuk hour meter akhir

### ✅ Validasi

- Semua field wajib diisi
- HM End harus >= HM Start
- Angka harus positif

### ✅ Foto (Opsional)

- Tombol "Ambil Foto" untuk membuka kamera
- Preview foto yang diambil
- Tombol hapus foto
- Tombol ambil ulang

### ✅ Loading Indicator

- Loading saat mengambil foto
- Loading saat submit data
- Button disabled saat loading

### ✅ Snackbar Feedback

- Snackbar hijau untuk sukses
- Snackbar merah untuk error
- Ikon dan styling yang menarik

## 🔌 API Integration

### Endpoint

```
POST http://10.0.2.2:8000/api/daily-reports/{id}/equipment
```

### Request (Multipart Form Data)

```
equipment_name: "Excavator CAT 320"
hm_start: 12500
hm_end: 12508
photo: [FILE] (opsional)
```

### Response Success

```json
{
  "success": true,
  "message": "Data alat berat berhasil disimpan",
  "data": { ... }
}
```

### Response Error

```json
{
    "success": false,
    "message": "Terjadi kesalahan saat menyimpan data"
}
```

## 📱 Dependencies

Pastikan `pubspec.yaml` memiliki dependencies:

```yaml
dependencies:
    flutter:
        sdk: flutter
    http: ^1.1.0
    image_picker: ^1.0.4
    path: ^1.8.3
```

Jalankan:

```bash
flutter pub get
```

## 🔧 Konfigurasi Android

Pastikan di `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest>
  <!-- Camera Permission -->
  <uses-permission android:name="android.permission.CAMERA"/>

  <application>
    <!-- ... -->
  </application>
</manifest>
```

## 🔧 Konfigurasi iOS

Pastikan di `ios/Runner/Info.plist`:

```xml
<dict>
  <key>NSCameraUsageDescription</key>
  <string>Aplikasi membutuhkan akses kamera untuk foto alat berat</string>
  <key>NSPhotoLibraryUsageDescription</key>
  <string>Aplikasi membutuhkan akses galeri untuk memilih foto</string>
</dict>
```

## 📊 Contoh Data

### Contoh 1: Excavator

```dart
EquipmentUsage(
  equipmentName: 'Excavator CAT 320',
  hmStart: 12500,
  hmEnd: 12508,
)
```

### Contoh 2: Bulldozer

```dart
EquipmentUsage(
  equipmentName: 'Bulldozer D6R',
  hmStart: 8500,
  hmEnd: 8512,
)
```

### Contoh 3: Crane

```dart
EquipmentUsage(
  equipmentName: 'Crane Liebherr LTM 1100',
  hmStart: 5200,
  hmEnd: 5215,
)
```

## 🐛 Troubleshooting

### Error: "Tidak dapat terhubung ke server"

- Pastikan server berjalan di `http://10.0.2.2:8000`
- Untuk emulator Android, gunakan `10.0.2.2` (bukan `localhost`)
- Untuk device fisik, gunakan IP server yang sesuai

### Error: "Koneksi timeout"

- Periksa koneksi internet
- Pastikan server tidak down
- Coba increase timeout di service

### Foto tidak muncul

- Pastikan permission kamera sudah diberikan
- Cek `pubspec.yaml` sudah ada `image_picker`
- Restart app setelah update permission

### Validasi gagal

- Pastikan semua field terisi
- HM End harus >= HM Start
- Angka harus integer positif

## 💡 Tips

1. **Selalu set token** sebelum menggunakan service jika API membutuhkan autentikasi
2. **Handle callback** di `onSubmitted` untuk navigasi atau refresh data
3. **Foto opsional** - form tetap bisa submit tanpa foto
4. **Loading state** - jangan disable button terlalu lama
5. **Error handling** - selalu tampilkan snackbar untuk feedback user

## 🎨 Customisasi

### Ubah Warna Theme

Di `equipment_form_widget.dart`, ubah:

```dart
backgroundColor: Colors.orange, // Ubah warna utama
```

### Ubah Validasi

Di `_buildHmEndField()`, tambahkan rules:

```dart
validator: (value) {
  // Tambahkan validasi custom
  return null;
}
```

### Ubah Timeout

Di `equipment_service.dart`:

```dart
.timeout(const Duration(seconds: 60)) // Ubah timeout
```

## 📞 Support

Jika ada masalah, cek:

1. File sudah ter-create dengan benar
2. Dependencies sudah di-install
3. Permission sudah diberikan
4. Server API berjalan dengan baik
5. Token autentikasi valid

---

**Dibuat untuk sistem ERP Daily Report**
