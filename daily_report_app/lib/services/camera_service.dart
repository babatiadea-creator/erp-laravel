import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;

class CameraService {
  final ImagePicker _picker = ImagePicker();
  final String baseUrl;
  String? _token;

  CameraService({required this.baseUrl});

  // Set token for authentication
  void setToken(String token) {
    _token = token;
  }

  // Get headers with authentication
  Map<String, String> get _headers {
    final headers = {
      'Accept': 'application/json',
    };

    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }

    return headers;
  }

  /// Mengambil foto dari kamera
  /// Mengembalikan File foto atau null jika dibatalkan
  Future<File?> takePhotoFromCamera() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85, // Kompresi 85% untuk mengurangi ukuran file
        maxWidth: 1920, // Maksimal lebar 1920px
        maxHeight: 1080, // Maksimal tinggi 1080px
      );

      if (photo != null) {
        return File(photo.path);
      }
      return null;
    } catch (e) {
      print('Error saat mengambil foto: $e');
      return null;
    }
  }

  /// Mengambil foto dari galeri
  /// Mengembalikan File foto atau null jika dibatalkan
  Future<File?> pickPhotoFromGallery() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (photo != null) {
        return File(photo.path);
      }
      return null;
    } catch (e) {
      print('Error saat memilih foto: $e');
      return null;
    }
  }

  /// Upload foto ke API Laravel
  /// Mengembalikan response JSON dari server
  Future<Map<String, dynamic>> uploadPhoto({
    required File photoFile,
    required int dailyReportId,
    String? description,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/api/daily-report-photos');

      // Buat multipart request
      var request = http.MultipartRequest('POST', url);

      // Tambahkan headers
      request.headers.addAll(_headers);

      // Tambahkan file foto
      var stream = http.ByteStream(photoFile.openRead());
      var length = await photoFile.length();
      var multipartFile = http.MultipartFile(
        'photo',
        stream,
        length,
        filename: path.basename(photoFile.path),
      );
      request.files.add(multipartFile);

      // Tambahkan field data
      request.fields['daily_report_id'] = dailyReportId.toString();
      if (description != null) {
        request.fields['description'] = description;
      }

      // DEBUG: Print request info
      print('=== DEBUG: Upload Photo Request ===');
      print('URL: $url');
      print('Daily Report ID: $dailyReportId');
      print('File: ${path.basename(photoFile.path)}');
      print('==================================');

      // Kirim request
      var streamedResponse = await request.send().timeout(
            const Duration(seconds: 60),
          );

      // Baca response
      var response = await http.Response.fromStream(streamedResponse);
      final responseData = jsonDecode(response.body);

      // DEBUG: Print response
      print('=== DEBUG: Upload Photo Response ===');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('====================================');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': responseData,
          'message': 'Foto berhasil diupload',
        };
      } else {
        String errorMessage =
            responseData['message'] ?? 'Terjadi kesalahan saat upload foto';

        return {
          'success': false,
          'data': null,
          'message': errorMessage,
        };
      }
    } on http.ClientException catch (e) {
      return {
        'success': false,
        'data': null,
        'message': 'Tidak dapat terhubung ke server: ${e.message}',
      };
    } catch (e) {
      String errorMessage = 'Terjadi kesalahan';

      if (e.toString().contains('TimeoutException')) {
        errorMessage = 'Koneksi timeout saat upload foto';
      } else if (e.toString().contains('SocketException')) {
        errorMessage = 'Tidak dapat terhubung ke server';
      } else {
        errorMessage = 'Terjadi kesalahan: $e';
      }

      return {
        'success': false,
        'data': null,
        'message': errorMessage,
      };
    }
  }

  /// Mengambil foto dan langsung upload ke API
  /// Contoh penggunaan lengkap
  Future<Map<String, dynamic>> takeAndUploadPhoto({
    required int dailyReportId,
    String? description,
  }) async {
    // 1. Ambil foto dari kamera
    File? photo = await takePhotoFromCamera();

    if (photo == null) {
      return {
        'success': false,
        'data': null,
        'message': 'Foto tidak diambil',
      };
    }

    // 2. Upload foto ke API
    return await uploadPhoto(
      photoFile: photo,
      dailyReportId: dailyReportId,
      description: description,
    );
  }
}
