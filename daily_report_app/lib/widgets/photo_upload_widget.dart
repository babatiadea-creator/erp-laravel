import 'dart:io';
import 'package:flutter/material.dart';
import '../services/camera_service.dart';
import '../services/api_service.dart';

/// Widget untuk upload foto Before, Progress, dan After
///
/// Fitur:
/// - 3 tombol: Foto Before, Foto Progress, Foto After
/// - Ambil foto dari kamera langsung
/// - Upload otomatis ke API setelah foto diambil
/// - Loading indicator saat upload
/// - Snackbar sukses / gagal
class PhotoUploadWidget extends StatefulWidget {
  final int dailyReportId;
  final CameraService cameraService;
  final ApiService apiService;

  const PhotoUploadWidget({
    super.key,
    required this.dailyReportId,
    required this.cameraService,
    required this.apiService,
  });

  @override
  State<PhotoUploadWidget> createState() => _PhotoUploadWidgetState();
}

class _PhotoUploadWidgetState extends State<PhotoUploadWidget> {
  // State untuk masing-masing tipe foto
  bool _isUploadingBefore = false;
  bool _isUploadingProgress = false;
  bool _isUploadingAfter = false;

  // Status upload untuk setiap tipe
  String? _statusBefore;
  String? _statusProgress;
  String? _statusAfter;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            const Row(
              children: [
                Icon(Icons.camera_alt, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'Upload Foto Progress',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Report ID: ${widget.dailyReportId}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            const Divider(height: 24),

            // Tombol Foto Before
            _buildPhotoButton(
              label: 'Foto Before',
              icon: Icons.fiber_manual_record,
              color: Colors.orange,
              isUploading: _isUploadingBefore,
              status: _statusBefore,
              onPressed: () => _captureAndUpload('before'),
            ),
            const SizedBox(height: 12),

            // Tombol Foto Progress
            _buildPhotoButton(
              label: 'Foto Progress',
              icon: Icons.fiber_manual_record,
              color: Colors.blue,
              isUploading: _isUploadingProgress,
              status: _statusProgress,
              onPressed: () => _captureAndUpload('progress'),
            ),
            const SizedBox(height: 12),

            // Tombol Foto After
            _buildPhotoButton(
              label: 'Foto After',
              icon: Icons.fiber_manual_record,
              color: Colors.green,
              isUploading: _isUploadingAfter,
              status: _statusAfter,
              onPressed: () => _captureAndUpload('after'),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget untuk tombol foto
  Widget _buildPhotoButton({
    required String label,
    required IconData icon,
    required Color color,
    required bool isUploading,
    String? status,
    required VoidCallback onPressed,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          onPressed: isUploading ? null : onPressed,
          icon: isUploading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                )
              : Icon(icon, color: color),
          label: Text(
            isUploading ? 'Mengupload...' : label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: color.withOpacity(0.1),
            foregroundColor: color,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: color, width: 2),
            ),
            elevation: 0,
          ),
        ),

        // Status indicator
        if (status != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: status.contains('berhasil')
                  ? Colors.green.shade50
                  : Colors.red.shade50,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Icon(
                  status.contains('berhasil')
                      ? Icons.check_circle
                      : Icons.error,
                  size: 16,
                  color: status.contains('berhasil')
                      ? Colors.green.shade700
                      : Colors.red.shade700,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 12,
                      color: status.contains('berhasil')
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// Ambil foto dari kamera dan langsung upload ke API
  Future<void> _captureAndUpload(String type) async {
    // 1. Set state loading
    setState(() {
      _setLoadingState(type, true);
      _clearStatus(type);
    });

    // 2. Ambil foto dari kamera
    final File? photo = await widget.cameraService.takePhotoFromCamera();

    // Jika user batal ambil foto
    if (photo == null) {
      setState(() {
        _setLoadingState(type, false);
      });
      return;
    }

    // 3. Upload foto ke API
    try {
      await widget.apiService.uploadPhoto(
        photo,
        type,
        widget.dailyReportId,
      );

      // 4. Tampilkan snackbar sukses
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Foto $type berhasil diupload!',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }

      // 5. Update status lokal
      setState(() {
        _setLoadingState(type, false);
        _setStatus(type, 'Foto berhasil diupload');
      });
    } catch (e) {
      // 6. Tampilkan snackbar gagal
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Gagal upload foto: ${e.toString()}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }

      // 7. Update status lokal
      setState(() {
        _setLoadingState(type, false);
        _setStatus(type, 'Gagal upload: ${e.toString()}');
      });
    }
  }

  /// Helper: Set loading state berdasarkan tipe
  void _setLoadingState(String type, bool isLoading) {
    switch (type) {
      case 'before':
        _isUploadingBefore = isLoading;
        break;
      case 'progress':
        _isUploadingProgress = isLoading;
        break;
      case 'after':
        _isUploadingAfter = isLoading;
        break;
    }
  }

  /// Helper: Set status berdasarkan tipe
  void _setStatus(String type, String status) {
    switch (type) {
      case 'before':
        _statusBefore = status;
        break;
      case 'progress':
        _statusProgress = status;
        break;
      case 'after':
        _statusAfter = status;
        break;
    }
  }

  /// Helper: Clear status berdasarkan tipe
  void _clearStatus(String type) {
    switch (type) {
      case 'before':
        _statusBefore = null;
        break;
      case 'progress':
        _statusProgress = null;
        break;
      case 'after':
        _statusAfter = null;
        break;
    }
  }
}
