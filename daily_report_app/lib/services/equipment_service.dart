import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/equipment_usage_model.dart';

/// Service untuk Equipment Usage API
///
/// Menangani:
/// - Submit equipment usage dengan multipart request
/// - Upload foto opsional
/// - Error handling
class EquipmentService {
  final String baseUrl;
  String? _token;

  EquipmentService({required this.baseUrl});

  /// Set token untuk autentikasi
  void setToken(String token) {
    _token = token;
  }

  /// Headers untuk request
  Map<String, String> get _headers {
    final headers = {
      'Accept': 'application/json',
    };

    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }

    return headers;
  }

  /// Submit equipment usage ke API
  ///
  /// [dailyReportId] - ID daily report
  /// [equipment] - Data equipment usage (equipment_name, hm_start, hm_end)
  /// [photo] - File foto opsional
  ///
  /// Returns Map dengan 'success' boolean dan 'message' string
  Future<Map<String, dynamic>> submitEquipmentUsage({
    required int dailyReportId,
    required EquipmentUsage equipment,
    File? photo,
  }) async {
    try {
      // Validasi data
      if (!equipment.isValid()) {
        return {
          'success': false,
          'message':
              'Data tidak valid. Pastikan semua field terisi dengan benar.',
        };
      }

      final url =
          Uri.parse('$baseUrl/api/daily-reports/$dailyReportId/equipment');

      // Buat multipart request
      var request = http.MultipartRequest('POST', url);

      // Tambahkan headers
      request.headers.addAll(_headers);

      // Tambahkan field data
      request.fields['equipment_name'] = equipment.equipmentName;
      request.fields['hm_start'] = equipment.hmStart.toString();
      request.fields['hm_end'] = equipment.hmEnd.toString();

      // Tambahkan file foto jika ada
      if (photo != null) {
        if (await photo.exists()) {
          var stream = http.ByteStream(photo.openRead());
          var length = await photo.length();
          var multipartFile = http.MultipartFile(
            'photo',
            stream,
            length,
            filename: photo.path.split('/').last,
          );
          request.files.add(multipartFile);
        }
      }

      // DEBUG: Print request info
      print('=== DEBUG: Submit Equipment Usage ===');
      print('URL: $url');
      print('Daily Report ID: $dailyReportId');
      print('Equipment Name: ${equipment.equipmentName}');
      print('HM Start: ${equipment.hmStart}');
      print('HM End: ${equipment.hmEnd}');
      print('Has Photo: ${photo != null}');
      print('====================================');

      // Kirim request dengan timeout 60 detik
      final streamedResponse = await request.send().timeout(
            const Duration(seconds: 60),
          );

      // Baca response
      final response = await http.Response.fromStream(streamedResponse);
      final responseData = jsonDecode(response.body);

      // DEBUG: Print response
      print('=== DEBUG: Equipment Usage Response ===');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('======================================');

      // Handle response
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': 'Data alat berat berhasil disimpan',
          'data': responseData,
        };
      } else {
        String errorMessage =
            responseData['message'] ?? 'Terjadi kesalahan saat menyimpan data';

        // Handle validation errors
        if (responseData.containsKey('errors')) {
          final errors = responseData['errors'] as Map<String, dynamic>;
          final errorMessages =
              errors.values.expand((e) => e is List ? e : [e]).join(', ');
          errorMessage = 'Validasi gagal: $errorMessages';
        }

        return {
          'success': false,
          'message': errorMessage,
        };
      }
    } on http.ClientException catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server: ${e.message}',
      };
    } on FormatException catch (e) {
      return {
        'success': false,
        'message': 'Format response tidak valid: ${e.message}',
      };
    } catch (e) {
      String errorMessage = 'Terjadi kesalahan';

      if (e.toString().contains('TimeoutException')) {
        errorMessage = 'Koneksi timeout. Silakan coba lagi.';
      } else if (e.toString().contains('SocketException')) {
        errorMessage =
            'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
      } else {
        errorMessage = 'Terjadi kesalahan: ${e.toString()}';
      }

      return {
        'success': false,
        'message': errorMessage,
      };
    }
  }

  /// Get list equipment untuk daily report tertentu
  ///
  /// [dailyReportId] - ID daily report
  Future<List<EquipmentUsage>> getEquipmentUsages(int dailyReportId) async {
    try {
      final url =
          Uri.parse('$baseUrl/api/daily-reports/$dailyReportId/equipment');

      final response = await http
          .get(url, headers: _headers)
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final List<dynamic> data = responseData['data'] ?? responseData;
        return data.map((json) => EquipmentUsage.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error getting equipment usages: $e');
      return [];
    }
  }
}
