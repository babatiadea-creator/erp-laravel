import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/material_mutation_model.dart';
import '../services/material_mutation_service.dart';

/// Widget Form Input Mutasi Material
class MaterialMutationFormWidget extends StatefulWidget {
  final MaterialMutationService materialMutationService;
  final VoidCallback? onSubmitted;

  const MaterialMutationFormWidget({
    super.key,
    required this.materialMutationService,
    this.onSubmitted,
  });

  @override
  State<MaterialMutationFormWidget> createState() =>
      _MaterialMutationFormWidgetState();
}

class _MaterialMutationFormWidgetState
    extends State<MaterialMutationFormWidget> {
  final _formKey = GlobalKey<FormState>();
  final _qtyController = TextEditingController();
  final _descriptionController = TextEditingController();

  MaterialModel? _selectedMaterial;
  String? _selectedType;
  List<MaterialModel> _materials = [];
  bool _isLoading = false;
  bool _isLoadingMaterials = true;

  final List<Map<String, String>> _typeOptions = [
    {'value': 'in', 'label': 'Stock In (Masuk)'},
    {'value': 'out', 'label': 'Stock Out (Keluar)'},
  ];

  @override
  void initState() {
    super.initState();
    _loadMaterials();
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadMaterials() async {
    setState(() => _isLoadingMaterials = true);
    try {
      final materials = await widget.materialMutationService.getMaterials();
      setState(() {
        _materials = materials;
        _isLoadingMaterials = false;
      });
    } catch (e) {
      setState(() => _isLoadingMaterials = false);
      _showErrorSnackbar('Gagal memuat data material: ${e.toString()}');
    }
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
              _buildMaterialDropdown(),
              const SizedBox(height: 16),
              _buildTypeDropdown(),
              const SizedBox(height: 16),
              _buildQtyField(),
              const SizedBox(height: 16),
              _buildDescriptionField(),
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
            color: Colors.blue.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.inventory_2,
            color: Colors.blue.shade700,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Input Mutasi Material',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                'Stock In / Stock Out',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _isLoadingMaterials ? null : _loadMaterials,
          tooltip: 'Refresh Material',
        ),
      ],
    );
  }

  Widget _buildMaterialDropdown() {
    return DropdownButtonFormField<MaterialModel>(
      value: _selectedMaterial,
      decoration: InputDecoration(
        labelText: 'Material',
        hintText: _isLoadingMaterials ? 'Memuat material...' : 'Pilih material',
        prefixIcon: const Icon(Icons.category),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      items: _materials.map((material) {
        return DropdownMenuItem<MaterialModel>(
          value: material,
          child: Text(material.displayName),
        );
      }).toList(),
      onChanged: _isLoadingMaterials
          ? null
          : (MaterialModel? value) {
              setState(() => _selectedMaterial = value);
            },
      validator: (value) {
        if (value == null) {
          return 'Material harus dipilih';
        }
        return null;
      },
    );
  }

  Widget _buildTypeDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedType,
      decoration: InputDecoration(
        labelText: 'Tipe Mutasi',
        hintText: 'Pilih tipe mutasi',
        prefixIcon: const Icon(Icons.swap_horiz),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      items: _typeOptions.map((type) {
        return DropdownMenuItem<String>(
          value: type['value'],
          child: Row(
            children: [
              Icon(
                type['value'] == 'in'
                    ? Icons.arrow_downward
                    : Icons.arrow_upward,
                color: type['value'] == 'in' ? Colors.green : Colors.red,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(type['label']!),
            ],
          ),
        );
      }).toList(),
      onChanged: (String? value) {
        setState(() => _selectedType = value);
      },
      validator: (value) {
        if (value == null) {
          return 'Tipe mutasi harus dipilih';
        }
        return null;
      },
    );
  }

  Widget _buildQtyField() {
    return TextFormField(
      controller: _qtyController,
      decoration: InputDecoration(
        labelText: 'Quantity',
        hintText: 'Masukkan jumlah',
        prefixIcon: const Icon(Icons.numbers),
        suffixText: _selectedMaterial?.unit ?? '',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
      ],
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Quantity tidak boleh kosong';
        }
        final number = double.tryParse(value);
        if (number == null || number <= 0) {
          return 'Quantity harus berupa angka positif';
        }
        return null;
      },
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      decoration: InputDecoration(
        labelText: 'Keterangan (Opsional)',
        hintText: 'Masukkan keterangan jika ada',
        prefixIcon: const Icon(Icons.description),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      maxLines: 2,
      textCapitalization: TextCapitalization.sentences,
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
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : const Icon(Icons.save),
      label: Text(
        _isLoading ? 'Menyimpan...' : 'Simpan Mutasi Material',
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 2,
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedType == 'out') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Konfirmasi Stock Out'),
          content: Text(
            'Apakah Anda yakin ingin mengurangi stok ${_selectedMaterial?.displayName} sebanyak ${_qtyController.text} ${_selectedMaterial?.unit}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Ya, Kurangi Stok'),
            ),
          ],
        ),
      );

      if (confirmed != true) return;
    }

    setState(() => _isLoading = true);

    try {
      final mutation = MaterialMutation(
        materialId: _selectedMaterial!.id,
        type: _selectedType!,
        qty: double.parse(_qtyController.text.trim()),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
      );

      final result =
          await widget.materialMutationService.submitMaterialMutation(
        mutation: mutation,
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
            child: Text(
              message,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          )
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
            child: Text(
              message,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          )
        ]),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _clearForm() {
    _qtyController.clear();
    _descriptionController.clear();
    setState(() {
      _selectedMaterial = null;
      _selectedType = null;
    });
  }
}
