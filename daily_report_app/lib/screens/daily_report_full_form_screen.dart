import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/daily_report_model.dart' as daily_report;
import '../models/equipment_usage_model.dart';
import '../models/material_mutation_model.dart';
import '../services/api_service.dart';
import '../services/equipment_service.dart';
import '../services/material_mutation_service.dart';
import '../services/camera_service.dart';

/// Halaman Form Lengkap Daily Report
///
/// Menampung semua input:
/// - Header (Project, Date, Weather)
/// - Material (dynamic list)
/// - Tenaga Kerja (worker_count)
/// - Alat (equipment)
/// - Foto (before, progress, after)
/// - Mutasi Material
class DailyReportFullFormScreen extends StatefulWidget {
  final String baseUrl;
  final String? token;

  const DailyReportFullFormScreen({
    super.key,
    required this.baseUrl,
    this.token,
  });

  @override
  State<DailyReportFullFormScreen> createState() =>
      _DailyReportFullFormScreenState();
}

class _DailyReportFullFormScreenState extends State<DailyReportFullFormScreen> {
  // Form Key
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _workerCountController = TextEditingController();
  final _scrollController = ScrollController();

  // Services
  late final ApiService _apiService;
  late final EquipmentService _equipmentService;
  late final MaterialMutationService _materialMutationService;
  late final CameraService _cameraService;

  // State Variables
  List<daily_report.Project> _projects = [];
  List<MaterialModel> _materials = [];
  bool _isLoadingProjects = true;
  bool _isLoadingMaterials = true;
  bool _isSubmitting = false;

  // Header Section
  daily_report.Project? _selectedProject;
  DateTime _selectedDate = DateTime.now();
  String? _selectedWeather;
  final List<String> _weatherOptions = [
    'Cerah',
    'Berawan',
    'Mendung',
    'Hujan Ringan',
    'Hujan Deras',
  ];

  // Material Section - Dynamic List
  List<MaterialFormItem> _materialItems = [];

  // Equipment Section - Dynamic List
  List<EquipmentFormItem> _equipmentItems = [];

  // Material Mutation Section - Dynamic List
  List<MaterialMutationFormItem> _mutationItems = [];

  // Photo Section
  File? _photoBefore;
  File? _photoProgress;
  File? _photoAfter;

  @override
  void initState() {
    super.initState();
    _initializeServices();
    _loadInitialData();
  }

  void _initializeServices() {
    _apiService = ApiService(baseUrl: widget.baseUrl);
    _equipmentService = EquipmentService(baseUrl: widget.baseUrl);
    _materialMutationService = MaterialMutationService(baseUrl: widget.baseUrl);
    _cameraService = CameraService(baseUrl: widget.baseUrl);

    if (widget.token != null) {
      _apiService.setToken(widget.token!);
      _equipmentService.setToken(widget.token!);
      _materialMutationService.setToken(widget.token!);
      _cameraService.setToken(widget.token!);
    }
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      _loadProjects(),
      _loadMaterials(),
    ]);
  }

  Future<void> _loadProjects() async {
    setState(() => _isLoadingProjects = true);
    try {
      final projects = await _apiService.getProjects();
      setState(() {
        _projects = projects;
        _isLoadingProjects = false;
      });
    } catch (e) {
      setState(() => _isLoadingProjects = false);
      _showErrorSnackbar('Gagal memuat data project: ${e.toString()}');
    }
  }

  Future<void> _loadMaterials() async {
    setState(() => _isLoadingMaterials = true);
    try {
      final materials = await _materialMutationService.getMaterials();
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
  void dispose() {
    _workerCountController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Report Full Form'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // A. Header Section
              _buildHeaderSection(),
              const SizedBox(height: 24),

              // B. Material Section
              _buildMaterialSection(),
              const SizedBox(height: 24),

              // C. Tenaga Kerja Section
              _buildWorkerSection(),
              const SizedBox(height: 24),

              // D. Alat Section
              _buildEquipmentSection(),
              const SizedBox(height: 24),

              // E. Foto Section
              _buildPhotoSection(),
              const SizedBox(height: 24),

              // F. Mutasi Material Section
              _buildMutationSection(),
              const SizedBox(height: 32),

              // Submit Button
              _buildSubmitButton(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // A. HEADER SECTION
  // ==========================================
  Widget _buildHeaderSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.description,
                      color: Colors.blue.shade700, size: 24),
                ),
                const SizedBox(width: 12),
                const Text(
                  'A. Header',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),

            // Project Dropdown
            DropdownButtonFormField<daily_report.Project>(
              value: _selectedProject,
              decoration: InputDecoration(
                labelText: 'Project',
                hintText:
                    _isLoadingProjects ? 'Memuat project...' : 'Pilih project',
                prefixIcon: const Icon(Icons.business),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              items: _projects.map((project) {
                return DropdownMenuItem<daily_report.Project>(
                  value: project,
                  child: Text(project.name),
                );
              }).toList(),
              onChanged: _isLoadingProjects
                  ? null
                  : (daily_report.Project? value) {
                      setState(() => _selectedProject = value);
                    },
              validator: (value) {
                if (value == null) {
                  return 'Project harus dipilih';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Date Picker
            InkWell(
              onTap: () => _selectDate(context),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Tanggal',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                child: Text(
                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Weather Dropdown
            DropdownButtonFormField<String>(
              value: _selectedWeather,
              decoration: InputDecoration(
                labelText: 'Cuaca',
                hintText: 'Pilih cuaca',
                prefixIcon: const Icon(Icons.wb_sunny),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              items: _weatherOptions.map((weather) {
                return DropdownMenuItem<String>(
                  value: weather,
                  child: Row(
                    children: [
                      _getWeatherIcon(weather),
                      const SizedBox(width: 8),
                      Text(weather),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (String? value) {
                setState(() => _selectedWeather = value);
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Cuaca harus dipilih';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Icon _getWeatherIcon(String weather) {
    switch (weather) {
      case 'Cerah':
        return const Icon(Icons.wb_sunny, color: Colors.orange, size: 20);
      case 'Berawan':
        return const Icon(Icons.cloud, color: Colors.grey, size: 20);
      case 'Mendung':
        return const Icon(Icons.cloud_queue, color: Colors.blueGrey, size: 20);
      case 'Hujan Ringan':
        return const Icon(Icons.grain, color: Colors.blue, size: 20);
      case 'Hujan Deras':
        return const Icon(Icons.thunderstorm, color: Colors.indigo, size: 20);
      default:
        return const Icon(Icons.wb_sunny, color: Colors.orange, size: 20);
    }
  }

  // ==========================================
  // B. MATERIAL SECTION
  // ==========================================
  Widget _buildMaterialSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.inventory,
                      color: Colors.green.shade700, size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'B. Material',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addMaterialItem,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            // Material Items List
            if (_materialItems.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.inventory_2,
                          size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 8),
                      Text(
                        'Belum ada material ditambahkan',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _materialItems.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _buildMaterialItemCard(index);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialItemCard(int index) {
    final item = _materialItems[index];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Material ${index + 1}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                onPressed: () => _removeMaterialItem(index),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Material Dropdown
          DropdownButtonFormField<MaterialModel>(
            value: item.selectedMaterial,
            decoration: InputDecoration(
              labelText: 'Material',
              hintText:
                  _isLoadingMaterials ? 'Memuat material...' : 'Pilih material',
              prefixIcon: const Icon(Icons.category),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                    setState(() => item.selectedMaterial = value);
                  },
            validator: (value) {
              if (value == null) {
                return 'Material harus dipilih';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),

          // Quantity and RAP Item ID
          Row(
            children: [
              // Quantity
              Expanded(
                child: TextFormField(
                  controller: item.qtyController,
                  decoration: InputDecoration(
                    labelText: 'Qty',
                    prefixIcon: const Icon(Icons.numbers),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Qty harus diisi';
                    }
                    if (int.tryParse(value) == null || int.parse(value) <= 0) {
                      return 'Qty harus > 0';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),

              // RAP Item ID
              Expanded(
                child: TextFormField(
                  controller: item.rapItemIdController,
                  decoration: InputDecoration(
                    labelText: 'RAP Item ID',
                    prefixIcon: const Icon(Icons.link),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'RAP Item ID harus diisi';
                    }
                    if (int.tryParse(value) == null || int.parse(value) <= 0) {
                      return 'RAP Item ID harus > 0';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // C. TENAGA KERJA SECTION
  // ==========================================
  Widget _buildWorkerSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.people,
                      color: Colors.purple.shade700, size: 24),
                ),
                const SizedBox(width: 12),
                const Text(
                  'C. Tenaga Kerja',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),

            // Worker Count Field
            TextFormField(
              controller: _workerCountController,
              decoration: InputDecoration(
                labelText: 'Jumlah Tenaga Kerja',
                hintText: 'Masukkan jumlah pekerja',
                prefixIcon: const Icon(Icons.people),
                suffixText: 'orang',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Jumlah tenaga kerja harus diisi';
                }
                final number = int.tryParse(value);
                if (number == null || number < 0) {
                  return 'Jumlah harus berupa angka positif';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // D. ALAT SECTION
  // ==========================================
  Widget _buildEquipmentSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.precision_manufacturing,
                      color: Colors.orange.shade700, size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'D. Alat Berat',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addEquipmentItem,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            // Equipment Items List
            if (_equipmentItems.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.precision_manufacturing,
                          size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 8),
                      Text(
                        'Belum ada alat ditambahkan',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _equipmentItems.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _buildEquipmentItemCard(index);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEquipmentItemCard(int index) {
    final item = _equipmentItems[index];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Alat ${index + 1}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                onPressed: () => _removeEquipmentItem(index),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Equipment Name
          TextFormField(
            controller: item.equipmentNameController,
            decoration: InputDecoration(
              labelText: 'Nama Alat',
              hintText: 'Contoh: Excavator CAT 320',
              prefixIcon: const Icon(Icons.construction),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Nama alat harus diisi';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),

          // HM Start and HM End
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: item.hmStartController,
                  decoration: InputDecoration(
                    labelText: 'HM Start',
                    prefixIcon: const Icon(Icons.speed),
                    suffixText: 'HM',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'HM Start harus diisi';
                    }
                    if (int.tryParse(value) == null || int.parse(value) < 0) {
                      return 'HM Start harus >= 0';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: item.hmEndController,
                  decoration: InputDecoration(
                    labelText: 'HM End',
                    prefixIcon: const Icon(Icons.speed),
                    suffixText: 'HM',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'HM End harus diisi';
                    }
                    final hmEnd = int.tryParse(value);
                    if (hmEnd == null || hmEnd < 0) {
                      return 'HM End harus >= 0';
                    }
                    final hmStart =
                        int.tryParse(item.hmStartController.text) ?? 0;
                    if (hmEnd < hmStart) {
                      return 'HM End harus >= HM Start';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Photo Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _takeEquipmentPhoto(index),
              icon: Icon(
                item.photo != null ? Icons.check_circle : Icons.camera_alt,
                color: item.photo != null ? Colors.green : Colors.orange,
              ),
              label: Text(
                item.photo != null ? 'Foto Terambil' : 'Ambil Foto',
                style: TextStyle(
                  color: item.photo != null ? Colors.green : Colors.orange,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                side: BorderSide(
                  color: item.photo != null ? Colors.green : Colors.orange,
                ),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // E. FOTO SECTION
  // ==========================================
  Widget _buildPhotoSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.camera_alt,
                      color: Colors.teal.shade700, size: 24),
                ),
                const SizedBox(width: 12),
                const Text(
                  'E. Foto Progress',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),

            // Photo Buttons
            Row(
              children: [
                Expanded(
                  child: _buildPhotoButton(
                    label: 'Before',
                    icon: Icons.fiber_manual_record,
                    color: Colors.orange,
                    photo: _photoBefore,
                    onTap: () => _takePhoto('before'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildPhotoButton(
                    label: 'Progress',
                    icon: Icons.fiber_manual_record,
                    color: Colors.blue,
                    photo: _photoProgress,
                    onTap: () => _takePhoto('progress'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildPhotoButton(
                    label: 'After',
                    icon: Icons.fiber_manual_record,
                    color: Colors.green,
                    photo: _photoAfter,
                    onTap: () => _takePhoto('after'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoButton({
    required String label,
    required IconData icon,
    required Color color,
    required File? photo,
    required VoidCallback onTap,
  }) {
    final hasPhoto = photo != null;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: hasPhoto ? color.withOpacity(0.1) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: hasPhoto ? color : Colors.grey.shade300,
            width: hasPhoto ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              hasPhoto ? Icons.check_circle : icon,
              color: hasPhoto ? color : Colors.grey,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: hasPhoto ? color : Colors.grey,
              ),
            ),
            if (hasPhoto) ...[
              const SizedBox(height: 4),
              Text(
                'Terambil',
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ==========================================
  // F. MUTASI MATERIAL SECTION
  // ==========================================
  Widget _buildMutationSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.swap_horiz,
                      color: Colors.indigo.shade700, size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'F. Mutasi Material',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addMutationItem,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            // Mutation Items List
            if (_mutationItems.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.swap_horiz,
                          size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 8),
                      Text(
                        'Belum ada mutasi material',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _mutationItems.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _buildMutationItemCard(index);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMutationItemCard(int index) {
    final item = _mutationItems[index];
    final typeOptions = [
      {'value': 'in', 'label': 'Stock In (Masuk)', 'color': Colors.green},
      {'value': 'out', 'label': 'Stock Out (Keluar)', 'color': Colors.red},
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.indigo.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Mutasi ${index + 1}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                onPressed: () => _removeMutationItem(index),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Material Dropdown
          DropdownButtonFormField<MaterialModel>(
            value: item.selectedMaterial,
            decoration: InputDecoration(
              labelText: 'Material',
              hintText:
                  _isLoadingMaterials ? 'Memuat material...' : 'Pilih material',
              prefixIcon: const Icon(Icons.category),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                    setState(() => item.selectedMaterial = value);
                  },
            validator: (value) {
              if (value == null) {
                return 'Material harus dipilih';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),

          // Type and Qty
          Row(
            children: [
              // Type Dropdown
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: item.selectedType,
                  decoration: InputDecoration(
                    labelText: 'Tipe',
                    prefixIcon: const Icon(Icons.swap_horiz),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                  ),
                  items: typeOptions.map((type) {
                    return DropdownMenuItem<String>(
                      value: type['value'] as String,
                      child: Row(
                        children: [
                          Icon(
                            type['value'] == 'in'
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: type['color'] as Color,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            type['value'] == 'in' ? 'Masuk' : 'Keluar',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (String? value) {
                    setState(() => item.selectedType = value);
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Tipe harus dipilih';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),

              // Qty
              Expanded(
                child: TextFormField(
                  controller: item.qtyController,
                  decoration: InputDecoration(
                    labelText: 'Qty',
                    prefixIcon: const Icon(Icons.numbers),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Qty harus diisi';
                    }
                    if (int.tryParse(value) == null || int.parse(value) <= 0) {
                      return 'Qty harus > 0';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SUBMIT BUTTON
  // ==========================================
  Widget _buildSubmitButton() {
    return ElevatedButton.icon(
      onPressed: _isSubmitting ? null : _submitForm,
      icon: _isSubmitting
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : const Icon(Icons.send),
      label: Text(
        _isSubmitting ? 'Mengirim...' : 'SUBMIT',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 3,
      ),
    );
  }

  // ==========================================
  // ACTION METHODS
  // ==========================================

  // Date Picker
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  // Material Item Management
  void _addMaterialItem() {
    setState(() {
      _materialItems.add(MaterialFormItem());
    });
  }

  void _removeMaterialItem(int index) {
    setState(() {
      _materialItems[index].dispose();
      _materialItems.removeAt(index);
    });
  }

  // Equipment Item Management
  void _addEquipmentItem() {
    setState(() {
      _equipmentItems.add(EquipmentFormItem());
    });
  }

  void _removeEquipmentItem(int index) {
    setState(() {
      _equipmentItems[index].dispose();
      _equipmentItems.removeAt(index);
    });
  }

  // Mutation Item Management
  void _addMutationItem() {
    setState(() {
      _mutationItems.add(MaterialMutationFormItem());
    });
  }

  void _removeMutationItem(int index) {
    setState(() {
      _mutationItems[index].dispose();
      _mutationItems.removeAt(index);
    });
  }

  // Photo Methods
  Future<void> _takePhoto(String type) async {
    try {
      final File? photo = await _cameraService.takePhotoFromCamera();
      if (photo != null) {
        setState(() {
          switch (type) {
            case 'before':
              _photoBefore = photo;
              break;
            case 'progress':
              _photoProgress = photo;
              break;
            case 'after':
              _photoAfter = photo;
              break;
          }
        });
        _showSuccessSnackbar('Foto $type berhasil diambil');
      }
    } catch (e) {
      _showErrorSnackbar('Gagal mengambil foto: ${e.toString()}');
    }
  }

  Future<void> _takeEquipmentPhoto(int index) async {
    try {
      final File? photo = await _cameraService.takePhotoFromCamera();
      if (photo != null) {
        setState(() {
          _equipmentItems[index].photo = photo;
        });
        _showSuccessSnackbar('Foto alat berhasil diambil');
      }
    } catch (e) {
      _showErrorSnackbar('Gagal mengambil foto: ${e.toString()}');
    }
  }

  // Submit Form
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      _showErrorSnackbar('Mohon lengkapi semua field yang wajib diisi');
      return;
    }

    if (_selectedProject == null) {
      _showErrorSnackbar('Mohon pilih project');
      return;
    }

    if (_selectedWeather == null || _selectedWeather!.isEmpty) {
      _showErrorSnackbar('Mohon pilih cuaca');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // 1. Submit Daily Report
      final dailyReport = daily_report.DailyReport(
        projectId: _selectedProject!.id,
        date:
            '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
        weather: _selectedWeather!,
        materials: _materialItems
            .where((item) => item.selectedMaterial != null)
            .map((item) => daily_report.MaterialItem(
                  materialId: item.selectedMaterial!.id,
                  qty: int.parse(item.qtyController.text.trim()),
                  rapItemId: int.parse(item.rapItemIdController.text.trim()),
                ))
            .toList(),
      );

      final reportResult = await _apiService.submitDailyReport(dailyReport);

      if (!reportResult['success']) {
        _showErrorSnackbar(
            'Gagal menyimpan daily report: ${reportResult['message']}');
        setState(() => _isSubmitting = false);
        return;
      }

      final int reportId = reportResult['data']['id'];

      // 2. Submit Equipment Usages
      for (var item in _equipmentItems) {
        final equipment = EquipmentUsage(
          equipmentName: item.equipmentNameController.text.trim(),
          hmStart: int.parse(item.hmStartController.text.trim()),
          hmEnd: int.parse(item.hmEndController.text.trim()),
        );

        await _equipmentService.submitEquipmentUsage(
          dailyReportId: reportId,
          equipment: equipment,
          photo: item.photo,
        );
      }

      // 3. Submit Material Mutations
      for (var item in _mutationItems) {
        if (item.selectedMaterial != null && item.selectedType != null) {
          final mutation = MaterialMutation(
            materialId: item.selectedMaterial!.id,
            type: item.selectedType!,
            qty: double.parse(item.qtyController.text.trim()),
          );

          await _materialMutationService.submitMaterialMutation(
            mutation: mutation,
          );
        }
      }

      // 4. Upload Photos
      if (_photoBefore != null) {
        await _apiService.uploadPhoto(_photoBefore!, 'before', reportId);
      }
      if (_photoProgress != null) {
        await _apiService.uploadPhoto(_photoProgress!, 'progress', reportId);
      }
      if (_photoAfter != null) {
        await _apiService.uploadPhoto(_photoAfter!, 'after', reportId);
      }

      // Success
      _showSuccessSnackbar('Daily Report berhasil disimpan!');
      _clearForm();
    } catch (e) {
      _showErrorSnackbar('Terjadi kesalahan: ${e.toString()}');
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  void _clearForm() {
    setState(() {
      _selectedProject = null;
      _selectedDate = DateTime.now();
      _selectedWeather = null;
      _workerCountController.clear();
      _photoBefore = null;
      _photoProgress = null;
      _photoAfter = null;

      // Clear material items
      for (var item in _materialItems) {
        item.dispose();
      }
      _materialItems.clear();

      // Clear equipment items
      for (var item in _equipmentItems) {
        item.dispose();
      }
      _equipmentItems.clear();

      // Clear mutation items
      for (var item in _mutationItems) {
        item.dispose();
      }
      _mutationItems.clear();
    });
  }

  void _showSuccessSnackbar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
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
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}

// ==========================================
// FORM ITEM CLASSES
// ==========================================

/// Material Form Item
class MaterialFormItem {
  MaterialModel? selectedMaterial;
  final TextEditingController qtyController = TextEditingController();
  final TextEditingController rapItemIdController = TextEditingController();

  void dispose() {
    qtyController.dispose();
    rapItemIdController.dispose();
  }
}

/// Equipment Form Item
class EquipmentFormItem {
  final TextEditingController equipmentNameController = TextEditingController();
  final TextEditingController hmStartController = TextEditingController();
  final TextEditingController hmEndController = TextEditingController();
  File? photo;

  void dispose() {
    equipmentNameController.dispose();
    hmStartController.dispose();
    hmEndController.dispose();
  }
}

/// Material Mutation Form Item
class MaterialMutationFormItem {
  MaterialModel? selectedMaterial;
  String? selectedType;
  final TextEditingController qtyController = TextEditingController();

  void dispose() {
    qtyController.dispose();
  }
}
