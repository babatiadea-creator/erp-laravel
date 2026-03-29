import 'package:flutter/material.dart';
import '../widgets/equipment_form_widget.dart';
import '../services/equipment_service.dart';
import '../services/camera_service.dart';

/// Contoh Screen untuk Input Alat Berat
///
/// Cara penggunaan:
/// 1. Inisialisasi services dengan baseUrl
/// 2. Set token autentikasi
/// 3. Tampilkan EquipmentFormWidget dengan dailyReportId
class EquipmentInputScreen extends StatefulWidget {
  final int dailyReportId;
  final String baseUrl;
  final String? authToken;

  const EquipmentInputScreen({
    super.key,
    required this.dailyReportId,
    required this.baseUrl,
    this.authToken,
  });

  @override
  State<EquipmentInputScreen> createState() => _EquipmentInputScreenState();
}

class _EquipmentInputScreenState extends State<EquipmentInputScreen> {
  late EquipmentService _equipmentService;
  late CameraService _cameraService;

  @override
  void initState() {
    super.initState();

    // Inisialisasi services
    _equipmentService = EquipmentService(baseUrl: widget.baseUrl);
    _cameraService = CameraService(baseUrl: widget.baseUrl);

    // Set token jika ada
    if (widget.authToken != null) {
      _equipmentService.setToken(widget.authToken!);
      _cameraService.setToken(widget.authToken!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Input Alat Berat'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Info Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.orange.shade50,
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.orange),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Masukkan data alat berat dan hour meter (HM). Foto bersifat opsional.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.orange.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Equipment Form Widget
            EquipmentFormWidget(
              dailyReportId: widget.dailyReportId,
              equipmentService: _equipmentService,
              cameraService: _cameraService,
              onSubmitted: () {
                // Callback setelah berhasil submit
                // Bisa digunakan untuk refresh list atau navigasi
                print('Equipment berhasil disimpan!');
              },
            ),

            // Info tambahan
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.lightbulb_outline,
                              color: Colors.blue.shade700),
                          const SizedBox(width: 8),
                          Text(
                            'Tips Pengisian',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildTipItem(
                          'HM Start adalah angka hour meter sebelum alat digunakan'),
                      _buildTipItem(
                          'HM End adalah angka hour meter setelah alat digunakan'),
                      _buildTipItem(
                          'HM End harus lebih besar atau sama dengan HM Start'),
                      _buildTipItem(
                          'Foto alat bersifat opsional tapi disarankan'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 24, top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 12)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
