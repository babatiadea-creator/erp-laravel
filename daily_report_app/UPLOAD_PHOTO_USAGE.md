# Cara Menggunakan Function uploadPhoto

## Import yang Diperlukan

```dart
import 'dart:io';
import 'package:daily_report_app/services/api_service.dart';
```

## Inisialisasi ApiService

```dart
// Buat instance ApiService
final apiService = ApiService(baseUrl: 'http://10.0.2.2:8000');

// Set token jika menggunakan autentikasi
apiService.setToken('YOUR_AUTH_TOKEN');
```

## Cara Upload Foto

### Contoh 1: Upload foto "Before"

```dart
// Asumsikan Anda sudah mendapat file dari image_picker
File imageFile = File('/path/to/photo.jpg');

await apiService.uploadPhoto(
  imageFile,
  'before',  // Tipe foto: before, progress, atau after
  123,       // ID daily report
);
```

### Contoh 2: Upload foto "Progress"

```dart
await apiService.uploadPhoto(
  imageFile,
  'progress',
  reportId,
);
```

### Contoh 3: Upload foto "After"

```dart
await apiService.uploadPhoto(
  imageFile,
  'after',
  reportId,
);
```

## Contoh Lengkap dengan Image Picker

```dart
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:daily_report_app/services/api_service.dart';

class PhotoUploadExample {
  final ApiService _apiService = ApiService(baseUrl: 'http://10.0.2.2:8000');
  final ImagePicker _picker = ImagePicker();

  // Method untuk pick dan upload foto
  Future<void> pickAndUploadPhoto(int reportId, String type) async {
    try {
      // Pick foto dari galeri
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80, // Kompresi 80%
      );

      if (pickedFile != null) {
        // Convert XFile ke File
        File imageFile = File(pickedFile.path);

        // Upload foto
        await _apiService.uploadPhoto(imageFile, type, reportId);
      } else {
        print('Tidak ada foto yang dipilih');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  // Method untuk ambil foto dari kamera dan upload
  Future<void> takePhotoAndUpload(int reportId, String type) async {
    try {
      // Ambil foto dari kamera
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        File imageFile = File(pickedFile.path);
        await _apiService.uploadPhoto(imageFile, type, reportId);
      }
    } catch (e) {
      print('Error: $e');
    }
  }
}
```

## Contoh di Widget

```dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:daily_report_app/services/api_service.dart';

class PhotoUploadWidget extends StatefulWidget {
  final int reportId;

  const PhotoUploadWidget({Key? key, required this.reportId}) : super(key: key);

  @override
  _PhotoUploadWidgetState createState() => _PhotoUploadWidgetState();
}

class _PhotoUploadWidgetState extends State<PhotoUploadWidget> {
  final ApiService _apiService = ApiService(baseUrl: 'http://10.0.2.2:8000');
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  Future<void> _uploadPhoto(String type) async {
    setState(() {
      _isUploading = true;
    });

    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        File imageFile = File(pickedFile.path);
        await _apiService.uploadPhoto(imageFile, type, widget.reportId);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Foto berhasil diupload')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengupload foto: $e')),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: _isUploading ? null : () => _uploadPhoto('before'),
          child: _isUploading
            ? CircularProgressIndicator()
            : Text('Upload Foto Before'),
        ),
        ElevatedButton(
          onPressed: _isUploading ? null : () => _uploadPhoto('progress'),
          child: _isUploading
            ? CircularProgressIndicator()
            : Text('Upload Foto Progress'),
        ),
        ElevatedButton(
          onPressed: _isUploading ? null : () => _uploadPhoto('after'),
          child: _isUploading
            ? CircularProgressIndicator()
            : Text('Upload Foto After'),
        ),
      ],
    );
  }
}
```

## Notes

- Endpoint: `POST http://10.0.2.2:8000/api/daily-reports/{id}/photos`
- Field yang dikirim:
    - `type`: String dengan nilai 'before', 'progress', atau 'after'
    - `photo`: File foto
- Timeout: 60 detik untuk upload
- Format response: JSON dengan statusCode 200/201 untuk success
