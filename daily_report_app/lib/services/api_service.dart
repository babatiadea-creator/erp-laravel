import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/daily_report_model.dart';

class ApiService {
  final String baseUrl;
  String? _token;

  ApiService({required this.baseUrl});

  // Set token for authentication
  void setToken(String token) {
    _token = token;
  }

  // Get headers with authentication
  Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }

    return headers;
  }

  // Submit daily report
  Future<Map<String, dynamic>> submitDailyReport(DailyReport report) async {
    try {
      final url = Uri.parse('$baseUrl/api/daily-reports');

      // DEBUG: Print data yang akan dikirim
      final requestData = report.toJson();
      print('=== DEBUG: Data yang dikirim ke API ===');
      print('URL: $url');
      print('Data: ${jsonEncode(requestData)}');
      print('Project ID: ${requestData['project_id']}');
      print('Date: ${requestData['date']}');
      print('Weather: ${requestData['weather']}');
      print('Materials:');
      for (var i = 0; i < (requestData['materials'] as List).length; i++) {
        final material = requestData['materials'][i];
        print(
            '  [$i] material_id: ${material['material_id']}, qty: ${material['qty']}, rap_item_id: ${material['rap_item_id']}');
      }
      print('==========================================');

      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode(requestData),
          )
          .timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);

      // DEBUG: Print response dari API
      print('=== DEBUG: Response dari API ===');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('================================');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': responseData,
          'message': 'Daily report berhasil disimpan',
        };
      } else {
        String errorMessage =
            responseData['message'] ?? 'Terjadi kesalahan saat menyimpan data';

        // DEBUG: Print error detail
        print('DEBUG Error: $errorMessage');
        if (responseData.containsKey('errors')) {
          print('DEBUG Validation Errors: ${responseData['errors']}');
        }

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
    } on FormatException catch (e) {
      return {
        'success': false,
        'data': null,
        'message': 'Format response tidak valid: ${e.message}',
      };
    } catch (e) {
      String errorMessage = 'Terjadi kesalahan';

      if (e.toString().contains('TimeoutException')) {
        errorMessage = 'Koneksi timeout';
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

  // Get list of projects
  Future<List<Project>> getProjects() async {
    try {
      final url = Uri.parse('$baseUrl/api/projects');

      final response = await http
          .get(url, headers: _headers)
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final List<dynamic> data = responseData['data'] ?? responseData;
        return data.map((json) => Project.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  // Get list of materials
  Future<List<MaterialModel>> getMaterials() async {
    try {
      final url = Uri.parse('$baseUrl/api/materials');

      final response = await http
          .get(url, headers: _headers)
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final List<dynamic> data = responseData['data'] ?? responseData;
        return data.map((json) => MaterialModel.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  /// Upload photo to daily report
  ///
  /// [file] - File foto yang akan diupload
  /// [type] - Tipe foto: 'before', 'progress', atau 'after'
  /// [reportId] - ID daily report
  Future<void> uploadPhoto(File file, String type, int reportId) async {
    try {
      // Validasi tipe foto
      final validTypes = ['before', 'progress', 'after'];
      if (!validTypes.contains(type)) {
        print(
            'Error: Tipe foto tidak valid. Gunakan: before, progress, atau after');
        return;
      }

      // Validasi file exists
      if (!await file.exists()) {
        print('Error: File tidak ditemukan');
        return;
      }

      final url = Uri.parse('$baseUrl/api/daily-reports/$reportId/photos');

      // Buat multipart request
      final request = http.MultipartRequest('POST', url);

      // Tambahkan headers untuk autentikasi
      if (_token != null) {
        request.headers['Authorization'] = 'Bearer $_token';
      }
      request.headers['Accept'] = 'application/json';

      // Tambahkan field type
      request.fields['type'] = type;

      // Tambahkan file photo
      final multipartFile = await http.MultipartFile.fromPath(
        'photo',
        file.path,
        filename: file.path.split('/').last,
      );
      request.files.add(multipartFile);

      print('=== DEBUG: Upload Photo ===');
      print('URL: $url');
      print('Type: $type');
      print('Report ID: $reportId');
      print('File: ${file.path}');
      print('==========================');

      // Kirim request
      final streamedResponse = await request.send().timeout(
            const Duration(seconds: 60),
          );

      // Baca response
      final response = await http.Response.fromStream(streamedResponse);
      final responseData = jsonDecode(response.body);

      print('=== DEBUG: Upload Response ===');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('=============================');

      // Handle response
      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Success: Foto berhasil diupload');
      } else {
        final errorMessage = responseData['message'] ?? 'Gagal mengupload foto';
        print('Error: $errorMessage');
      }
    } on http.ClientException catch (e) {
      print('Error: Tidak dapat terhubung ke server - ${e.message}');
    } on FormatException catch (e) {
      print('Error: Format response tidak valid - ${e.message}');
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        print('Error: Koneksi timeout saat mengupload foto');
      } else if (e.toString().contains('SocketException')) {
        print('Error: Tidak dapat terhubung ke server');
      } else {
        print('Error: Terjadi kesalahan - $e');
      }
    }
  }
}
