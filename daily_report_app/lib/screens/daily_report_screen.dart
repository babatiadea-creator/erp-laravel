import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/daily_report_model.dart';
import '../services/api_service.dart';

/// Screen untuk input Daily Report
/// Form ini mengumpulkan data project, tanggal, cuaca, dan material
/// kemudian mengirim ke API melalui [ApiService.submitDailyReport]
class DailyReportScreen extends StatefulWidget {
  final ApiService apiService;

  const DailyReportScreen({super.key, required this.apiService});

  @override
  State<DailyReportScreen> createState() => _DailyReportScreenState();
}

class _DailyReportScreenState extends State<DailyReportScreen> {
  // ============ Constants ============
  static const _weatherOptions = [
    'Cerah',
    'Berawan',
    'Hujan Ringan',
    'Hujan Deras',
    'Hujan Petir',
  ];

  static const _primaryColor = Color(0xFF2196F3);
  static const _errorColor = Color(0xFFE53935);
  static const _successColor = Color(0xFF43A047);
  static const _borderRadius = 8.0;
  static const _padding = 16.0;

  // ============ Form Keys & Controllers ============
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();

  // ============ State Variables ============
  Project? _selectedProject;
  String _selectedWeather = 'Cerah';
  DateTime _selectedDate = DateTime.now();
  final List<MaterialItemController> _materialControllers = [];

  // ============ Data Lists ============
  List<Project> _projects = [];
  List<MaterialModel> _materials = [];

  // ============ Loading States ============
  bool _isLoading = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  @override
  void dispose() {
    _dateController.dispose();
    _disposeMaterialControllers();
    super.dispose();
  }

  // ============ Initialization Methods ============

  void _initializeForm() {
    _dateController.text = DateFormat('yyyy-MM-dd').format(_selectedDate);
    _loadInitialData();
    _addMaterialRow();
  }

  void _disposeMaterialControllers() {
    for (var controller in _materialControllers) {
      controller.dispose();
    }
  }

  // ============ Data Loading Methods ============

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);

    final results = await Future.wait([
      widget.apiService.getProjects(),
      widget.apiService.getMaterials(),
    ]);

    if (mounted) {
      setState(() {
        _projects = results[0] as List<Project>;
        _materials = results[1] as List<MaterialModel>;
        _isLoading = false;
      });

      // Load sample data if API returns empty
      if (_projects.isEmpty && _materials.isEmpty) {
        _loadSampleData();
      }
    }
  }

  void _loadSampleData() {
    setState(() {
      _projects = [
        Project(id: 1, name: 'Proyek Gedung A'),
        Project(id: 2, name: 'Proyek Jembatan B'),
        Project(id: 3, name: 'Proyek Jalan C'),
      ];
      _materials = [
        MaterialModel(id: 1, name: 'Semen Portland', unit: 'Sak'),
        MaterialModel(id: 2, name: 'Besi Beton 10mm', unit: 'Batang'),
        MaterialModel(id: 3, name: 'Pasir Pasang', unit: 'M3'),
        MaterialModel(id: 4, name: 'Batu Split', unit: 'M3'),
        MaterialModel(id: 5, name: 'Kayu Balok', unit: 'Batang'),
      ];
    });
    _showSnackBar('Menggunakan data demo untuk testing');
  }

  // ============ Material Row Management ============

  void _addMaterialRow() {
    setState(() {
      _materialControllers.add(MaterialItemController());
    });
  }

  void _removeMaterialRow(int index) {
    if (_materialControllers.length > 1) {
      setState(() {
        _materialControllers[index].dispose();
        _materialControllers.removeAt(index);
      });
    }
  }

  // ============ Date Selection ============

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  // ============ Form Submission ============

  Future<void> _submitReport() async {
    // Validasi manual - TIDAK menggunakan _formKey.currentState!.validate()

    if (_selectedProject == null) {
      _showSnackBar('Pilih project terlebih dahulu', isError: true);
      return;
    }

    if (_dateController.text.isEmpty) {
      _showSnackBar('Pilih tanggal terlebih dahulu', isError: true);
      return;
    }

    // Validasi setiap material row
    final materials = <MaterialItem>[];
    for (int i = 0; i < _materialControllers.length; i++) {
      final controller = _materialControllers[i];

      // Skip jika row kosong (tidak diisi)
      if (controller.material == null &&
          controller.qtyController.text.isEmpty &&
          controller.rapItemIdController.text.isEmpty) {
        continue;
      }

      // Validasi jika salah satu field diisi tapi yang lain tidak
      if (controller.material == null) {
        _showSnackBar('Material ${i + 1}: Pilih material', isError: true);
        return;
      }

      if (controller.qtyController.text.isEmpty) {
        _showSnackBar('Material ${i + 1}: Isi quantity', isError: true);
        return;
      }

      if (controller.rapItemIdController.text.isEmpty) {
        _showSnackBar('Material ${i + 1}: Isi RAP Item ID', isError: true);
        return;
      }

      // Validasi quantity harus angka positif
      final qty = int.tryParse(controller.qtyController.text);
      if (qty == null || qty <= 0) {
        _showSnackBar('Material ${i + 1}: Quantity harus angka positif',
            isError: true);
        return;
      }

      // Validasi RAP Item ID harus angka positif
      final rapItemId = int.tryParse(controller.rapItemIdController.text);
      if (rapItemId == null || rapItemId <= 0) {
        _showSnackBar('Material ${i + 1}: RAP Item ID harus angka positif',
            isError: true);
        return;
      }

      materials.add(
        MaterialItem(
          materialId: controller.material!.id,
          qty: qty,
          rapItemId: rapItemId,
        ),
      );
    }

    // Pastikan minimal ada 1 material yang valid
    if (materials.isEmpty) {
      _showSnackBar('Tambahkan minimal 1 material lengkap', isError: true);
      return;
    }

    setState(() => _isSubmitting = true);

    // DEBUG: Print data sebelum dikirim ke API
    print('=== DEBUG: Data sebelum dikirim ===');
    print('Project ID: ${_selectedProject!.id}');
    print('Date: ${_dateController.text}');
    print('Weather: $_selectedWeather');
    print('Materials count: ${materials.length}');
    for (var i = 0; i < materials.length; i++) {
      final m = materials[i];
      print(
          '  [$i] material_id: ${m.materialId}, qty: ${m.qty}, rap_item_id: ${m.rapItemId}');
    }
    print('===================================');

    final report = DailyReport(
      projectId: _selectedProject!.id,
      date: _dateController.text,
      weather: _selectedWeather,
      materials: materials,
    );

    final result = await widget.apiService.submitDailyReport(report);

    if (mounted) {
      setState(() => _isSubmitting = false);
      _handleSubmissionResult(result);
    }
  }

  List<MaterialItem> _buildMaterialList() {
    return _materialControllers
        .where((controller) => controller.isValid)
        .map((controller) => controller.toMaterialItem())
        .toList();
  }

  void _handleSubmissionResult(Map<String, dynamic> result) {
    if (result['success']) {
      _showSnackBar(result['message']);
      _resetForm();
    } else {
      _showSnackBar(result['message'], isError: true);
    }
  }

  // ============ Form Reset ============

  void _resetForm() {
    // 1. Dispose semua controller lama
    for (var controller in _materialControllers) {
      controller.dispose();
    }

    // 2. Clear list DAN tambah controller baru SEBELUM setState
    _materialControllers.clear();
    _materialControllers.add(MaterialItemController());

    // 3. setState sekali saja untuk semua perubahan
    setState(() {
      _selectedProject = null;
      _selectedDate = DateTime.now();
      _dateController.text = DateFormat('yyyy-MM-dd').format(_selectedDate);
      _selectedWeather = 'Cerah';
    });
  }

  // ============ UI Helpers ============

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? _errorColor : _successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_borderRadius),
        ),
      ),
    );
  }

  // ============ Build Methods ============

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _isLoading ? _buildLoadingIndicator() : _buildForm(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Input Daily Report'),
      backgroundColor: _primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
    );
  }

  Widget _buildLoadingIndicator() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: _primaryColor),
          SizedBox(height: 16),
          Text('Memuat data...', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(_padding),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildProjectDropdown(),
            const SizedBox(height: _padding),
            _buildDateField(),
            const SizedBox(height: _padding),
            _buildWeatherDropdown(),
            const SizedBox(height: 24),
            _buildMaterialSection(),
            const SizedBox(height: 24),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildSectionTitle('Project'),
            const Spacer(),
            if (_projects.isEmpty)
              TextButton.icon(
                onPressed: _loadInitialData,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Refresh'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (_projects.isEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(_borderRadius),
              color: Colors.grey.shade50,
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tidak ada data project. Pastikan server berjalan.',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                ),
              ],
            ),
          )
        else
          DropdownButtonFormField<Project>(
            value: _selectedProject,
            decoration: _inputDecoration('Pilih Project'),
            items: _projects.map((project) {
              return DropdownMenuItem(
                value: project,
                child: Text(project.name),
              );
            }).toList(),
            onChanged: (value) => setState(() => _selectedProject = value),
            // Validator dihapus - validasi manual di _submitReport()
          ),
      ],
    );
  }

  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Tanggal'),
        const SizedBox(height: 8),
        TextFormField(
          controller: _dateController,
          readOnly: true,
          decoration: _inputDecoration(
            'Pilih Tanggal',
            suffixIcon: const Icon(Icons.calendar_today),
          ),
          onTap: _selectDate,
          // Validator dihapus - validasi manual di _submitReport()
        ),
      ],
    );
  }

  Widget _buildWeatherDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Cuaca'),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedWeather,
          decoration: _inputDecoration('Pilih Cuaca'),
          items: _weatherOptions.map((weather) {
            return DropdownMenuItem(value: weather, child: Text(weather));
          }).toList(),
          onChanged: (value) => setState(() => _selectedWeather = value!),
        ),
      ],
    );
  }

  Widget _buildMaterialSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Material'),
        const SizedBox(height: 8),
        ..._buildMaterialRows(),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _addMaterialRow,
          icon: const Icon(Icons.add),
          label: const Text('Tambah Material'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_borderRadius),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildMaterialRows() {
    return _materialControllers.asMap().entries.map((entry) {
      final index = entry.key;
      final controller = entry.value;

      return Card(
        key: ValueKey(controller.uniqueKey),
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_borderRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              _buildMaterialRowHeader(index),
              const SizedBox(height: 8),
              _buildMaterialDropdown(controller),
              const SizedBox(height: 8),
              _buildQuantityFields(controller),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _buildMaterialRowHeader(int index) {
    return Row(
      children: [
        Text(
          'Material ${index + 1}',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const Spacer(),
        if (_materialControllers.length > 1)
          IconButton(
            icon:
                const Icon(Icons.delete_outline, color: _errorColor, size: 20),
            onPressed: () => _removeMaterialRow(index),
            constraints: const BoxConstraints(),
            padding: EdgeInsets.zero,
          ),
      ],
    );
  }

  Widget _buildMaterialDropdown(MaterialItemController controller) {
    return DropdownButtonFormField<MaterialModel>(
      value: controller.material,
      decoration: _inputDecoration('Material'),
      items: _materials.map((material) {
        return DropdownMenuItem(value: material, child: Text(material.name));
      }).toList(),
      onChanged: (value) => setState(() => controller.material = value),
      // Validator dihapus - validasi dilakukan via _buildMaterialList()
    );
  }

  Widget _buildQuantityFields(MaterialItemController controller) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: controller.qtyController,
            keyboardType: TextInputType.number,
            decoration: _inputDecoration('Qty'),
            // Validator dihapus - validasi dilakukan via _buildMaterialList()
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextFormField(
            controller: controller.rapItemIdController,
            keyboardType: TextInputType.number,
            decoration: _inputDecoration('RAP Item ID'),
            // Validator dihapus - validasi dilakukan via _buildMaterialList()
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isSubmitting ? null : _submitReport,
      style: ElevatedButton.styleFrom(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_borderRadius),
        ),
        elevation: 2,
      ),
      child: _isSubmitting
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : const Text(
              'Kirim Daily Report',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
    );
  }

  // ============ Shared UI Components ============

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_borderRadius)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
  }
}

/// Controller untuk setiap baris material
/// Menyimpan state material yang dipilih, quantity, dan RAP item ID
class MaterialItemController {
  MaterialModel? material;
  final TextEditingController qtyController = TextEditingController();
  final TextEditingController rapItemIdController = TextEditingController();
  final String uniqueKey;

  MaterialItemController()
      : uniqueKey = DateTime.now().millisecondsSinceEpoch.toString();

  /// Cek apakah data material sudah lengkap
  bool get isValid =>
      material != null &&
      qtyController.text.isNotEmpty &&
      rapItemIdController.text.isNotEmpty;

  /// Convert ke [MaterialItem] untuk dikirim ke API
  MaterialItem toMaterialItem() {
    final qty = int.tryParse(qtyController.text) ?? 0;
    final rapItemId = int.tryParse(rapItemIdController.text) ?? 0;

    // DEBUG: Print values saat convert
    print(
        'DEBUG toMaterialItem: material_id=${material!.id}, qty=$qty, rap_item_id=$rapItemId');

    // WARNING: rap_item_id tidak boleh 0
    if (rapItemId == 0) {
      print('WARNING: rap_item_id adalah 0! Pastikan RAP Item ID valid.');
    }

    return MaterialItem(
      materialId: material!.id,
      qty: qty,
      rapItemId: rapItemId,
    );
  }

  void dispose() {
    qtyController.dispose();
    rapItemIdController.dispose();
  }
}
