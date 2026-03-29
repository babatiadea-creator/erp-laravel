import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/equipment_usage_model.dart';
import '../services/equipment_service.dart';
import '../services/camera_service.dart';

/// Widget Form Input Alat Berat (HM)
class EquipmentFormWidget extends StatefulWidget {
  final int dailyReportId;
  final EquipmentService equipmentService;
  final CameraService cameraService;
  final VoidCallback? onSubmitted;

  const EquipmentFormWidget({
    super.key,
    required this.dailyReportId,
    required this.equipmentService,
    required this.cameraService,
    this.onSubmitted,
  });

  @override
  State<EquipmentFormWidget> createState() => _EquipmentFormWidgetState();
}

class _EquipmentFormWidgetState extends State<EquipmentFormWidget> {
  final _formKey = GlobalKey<FormState>();
  final _equipmentNameController = TextEditingController();
  final _hmStartController = TextEditingController();
  final _hmEndController = TextEditingController();

  File? _selectedPhoto;
  bool _isLoading = false;
  bool _isTakingPhoto = false;

  @override
  void dispose() {
    _equipmentNameController.dispose();
    _hmStartController.dispose();
    _hmEndController.dispose();
    super.dispose();
  }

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
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              const Divider(height: 24),
              _buildEquipmentNameField(),
              const SizedBox(height: 16),
              _buildHmStartField(),
              const SizedBox(height: 16),
              _buildHmEndField(),
              const SizedBox(height: 16),
              _buildPhotoSection(),
              const SizedBox(height: 24),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.orange.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.precision_manufacturing,
            color: Colors.orange.shade700,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Input Alat Berat (HM)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                'Report ID: ${widget.dailyReportId}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEquipmentNameField() {
    return TextFormField(
      controller: _equipmentNameController,
      decoration: InputDecoration(
        labelText: 'Nama Alat',
        hintText: 'Contoh: Excavator CAT 320',
        prefixIcon: const Icon(Icons.construction),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      textCapitalization: TextCapitalization.words,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Nama alat tidak boleh kosong';
        }
        return null;
      },
    );
  }

  Widget _buildHmStartField() {
    return TextFormField(
      controller: _hmStartController,
      decoration: InputDecoration(
        labelText: 'HM Start (Hour Meter Awal)',
        hintText: 'Contoh: 12500',
        prefixIcon: const Icon(Icons.speed),
        suffixText: 'HM',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'HM Start tidak boleh kosong';
        }
        final number = int.tryParse(value);
        if (number == null || number < 0) {
          return 'HM Start harus berupa angka positif';
        }
        return null;
      },
    );
  }

  Widget _buildHmEndField() {
    return TextFormField(
      controller: _hmEndController,
      decoration: InputDecoration(
        labelText: 'HM End (Hour Meter Akhir)',
        hintText: 'Contoh: 12508',
        prefixIcon: const Icon(Icons.speed),
        suffixText: 'HM',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'HM End tidak boleh kosong';
        }
        final number = int.tryParse(value);
        if (number == null || number < 0) {
          return 'HM End harus berupa angka positif';
        }
        final hmStart = int.tryParse(_hmStartController.text) ?? 0;
        if (number < hmStart) {
          return 'HM End harus lebih besar atau sama dengan HM Start';
        }
        return null;
      },
    );
  }

  Widget _buildPhotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(Icons.camera_alt, size: 20, color: Colors.grey),
            const SizedBox(width: 8),
            const Text(
              'Foto Alat (Opsional)',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_selectedPhoto == null) ...[
          OutlinedButton.icon(
            onPressed: _isTakingPhoto ? null : _takePhoto,
            icon: _isTakingPhoto
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.add_a_photo),
            label: Text(_isTakingPhoto ? 'Membuka Kamera...' : 'Ambil Foto'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ] else ...[
          Container(
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(_selectedPhoto!,
                      width: double.infinity, height: 200, fit: BoxFit.cover),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.red,
                    child: IconButton(
                      icon: const Icon(Icons.close, size: 16),
                      color: Colors.white,
                      padding: EdgeInsets.zero,
                      onPressed: () => setState(() => _selectedPhoto = null),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(4)),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check, color: Colors.white, size: 14),
                        SizedBox(width: 4),
                        Text('Foto dipilih',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _isTakingPhoto ? null : _takePhoto,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Ambil Ulang Foto'),
          ),
        ],
      ],
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton.icon(
      onPressed: _isLoading ? null : _submitForm,
      icon: _isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
          : const Icon(Icons.save),
      label: Text(_isLoading ? 'Menyimpan...' : 'Simpan Data Alat',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 2,
      ),
    );
  }

  Future<void> _takePhoto() async {
    setState(() => _isTakingPhoto = true);
    try {
      final File? photo = await widget.cameraService.takePhotoFromCamera();
      if (photo != null) setState(() => _selectedPhoto = photo);
    } catch (e) {
      _showErrorSnackbar('Gagal mengambil foto: ${e.toString()}');
    } finally {
      setState(() => _isTakingPhoto = false);
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final equipment = EquipmentUsage(
        equipmentName: _equipmentNameController.text.trim(),
        hmStart: int.parse(_hmStartController.text.trim()),
        hmEnd: int.parse(_hmEndController.text.trim()),
      );
      final result = await widget.equipmentService.submitEquipmentUsage(
        dailyReportId: widget.dailyReportId,
        equipment: equipment,
        photo: _selectedPhoto,
      );
      if (result['success']) {
        _showSuccessSnackbar(result['message'] ?? 'Data berhasil disimpan');
        _clearForm();
        if (widget.onSubmitted != null) widget.onSubmitted!();
      } else {
        _showErrorSnackbar(result['message'] ?? 'Gagal menyimpan data');
      }
    } catch (e) {
      _showErrorSnackbar('Terjadi kesalahan: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSuccessSnackbar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          const Icon(Icons.check_circle, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(
              child: Text(message,
                  style: const TextStyle(fontWeight: FontWeight.w500)))
        ]),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          const Icon(Icons.error, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(
              child: Text(message,
                  style: const TextStyle(fontWeight: FontWeight.w500)))
        ]),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _clearForm() {
    _equipmentNameController.clear();
    _hmStartController.clear();
    _hmEndController.clear();
    setState(() => _selectedPhoto = null);
  }
}
