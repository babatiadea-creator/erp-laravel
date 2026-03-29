import 'package:flutter/material.dart';
import '../services/material_mutation_service.dart';
import '../widgets/material_mutation_form_widget.dart';

/// Screen untuk Input Mutasi Material
///
/// Menampilkan form untuk input stock in/out material
class MaterialMutationScreen extends StatefulWidget {
  final String baseUrl;
  final String? authToken;

  const MaterialMutationScreen({
    super.key,
    required this.baseUrl,
    this.authToken,
  });

  @override
  State<MaterialMutationScreen> createState() => _MaterialMutationScreenState();
}

class _MaterialMutationScreenState extends State<MaterialMutationScreen> {
  late MaterialMutationService _materialMutationService;

  @override
  void initState() {
    super.initState();
    _materialMutationService = MaterialMutationService(baseUrl: widget.baseUrl);
    if (widget.authToken != null) {
      _materialMutationService.setToken(widget.authToken!);
    }
  }

  void _onSubmitted() {
    // Callback setelah berhasil submit
    // Bisa digunakan untuk refresh data atau navigasi
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Form berhasil disubmit!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mutasi Material'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            MaterialMutationFormWidget(
              materialMutationService: _materialMutationService,
              onSubmitted: _onSubmitted,
            ),
            const SizedBox(height: 32), // Padding bawah
          ],
        ),
      ),
    );
  }
}
