import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/material_mutation_model.dart';

/// Service untuk Material Mutation API
///
/// Menangani:
/// - Submit material mutation (stock in/out)
/// - Get list materials untuk dropdown
/// - Error handling
class MaterialMutationService {
  final String baseUrl;
  String? _token;

  MaterialMutationService({required this.baseUrl});

  /// Set token untuk autentikasi
  void setToken(String token) {
    _token = token;
  }

  /// Headers untuk request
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

  /// Submit material mutation ke API
  ///
  /// [mutation] - Data material mutation (material_id, type, qty, description)
  ///
  /// Returns Map dengan 'success' boolean dan 'message' string
  Future<Map<String, dynamic>> submitMaterialMutation({
    required MaterialMutation mutation,
  }) async {
    try {
      // Validasi data
      if (!mutation.isValid()) {
        return {
          'success': false,
          'message':
              'Data tidak valid. Pastikan semua field terisi dengan benar.',
        };
      }

      final url = Uri.parse('$baseUrl/api/material-mutations');

      // DEBUG: Print request info
      print('=== DEBUG: Submit Material Mutation ===');
      print('URL: $url');
      print('Material ID: ${mutation.materialId}');
      print('Type: ${mutation.type}');
      print('Qty: ${mutation.qty}');
      print('Description: ${mutation.description}');
      print('=====================================');

      // Kirim request dengan timeout 30 detik
      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode(mutation.toJson()),
          )
          .timeout(
            const Duration(seconds: 30),
          );

      // Baca response
      final responseData = jsonDecode(response.body);

      // DEBUG: Print response
      print('=== DEBUG: Material Mutation Response ===');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('========================================');

      // Handle response
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message':
              responseData['message'] ?? 'Mutasi material berhasil disimpan',
          'data': responseData['data'],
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

  /// Get list semua materials untuk dropdown
  ///
  /// Returns List<MaterialModel> atau empty list jika gagal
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
        print('Error getting materials: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error getting materials: $e');
      return [];
    }
  }

  /// Get list material mutations
  ///
  /// Returns List<MaterialMutation> atau empty list jika gagal
  Future<List<MaterialMutation>> getMaterialMutations() async {
    try {
      final url = Uri.parse('$baseUrl/api/material-mutations');

      final response = await http
          .get(url, headers: _headers)
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final List<dynamic> data = responseData['data'] ?? responseData;
        return data.map((json) => MaterialMutation.fromJson(json)).toList();
      } else {
        print('Error getting material mutations: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error getting material mutations: $e');
      return [];
    }
  }
}
