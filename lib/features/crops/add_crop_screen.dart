import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:mykywa_mobile/models/crop_model.dart';
import 'package:mykywa_mobile/repositories/crop_repository.dart';
import 'package:mykywa_mobile/services/auth_service.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

class AddCropScreen extends StatefulWidget {
  const AddCropScreen({super.key});

  @override
  State<AddCropScreen> createState() => _AddCropScreenState();
}

class _AddCropScreenState extends State<AddCropScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cropRepo = CropRepository();
  bool _isLoading = false;
  XFile? _imageFile;
  String? _uploadedImageUrl;

  // Controllers
  final _nameCtrl = TextEditingController();
  final _scientificNameCtrl = TextEditingController();
  final _commonNamesCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _familyCtrl = TextEditingController();
  final _classificationCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _morphologyCtrl = TextEditingController();
  final _rootsCtrl = TextEditingController();
  final _stemCtrl = TextEditingController();
  final _leavesCtrl = TextEditingController();
  final _flowersCtrl = TextEditingController();
  final _fruitsCtrl = TextEditingController();
  final _fertilizationCtrl = TextEditingController();
  final _propagationCtrl = TextEditingController();
  final _wateringCtrl = TextEditingController();
  final _irrigationCtrl = TextEditingController();
  final _soilCtrl = TextEditingController();
  final _monitoringCtrl = TextEditingController();
  final _greenhousesCtrl = TextEditingController();
  final _machineryCtrl = TextEditingController();
  final _certificationsCtrl = TextEditingController();

  static const _categories = [
    'Frutales',
    'Hortalizas',
    'Cereales',
    'Leguminosas',
    'Aromáticas',
    'Ornamentales',
    'Forestales',
    'Hongos',
    'Algas',
    'Granos secos',
    'Gramíneas',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _scientificNameCtrl.dispose();
    _commonNamesCtrl.dispose();
    _categoryCtrl.dispose();
    _familyCtrl.dispose();
    _classificationCtrl.dispose();
    _descriptionCtrl.dispose();
    _morphologyCtrl.dispose();
    _rootsCtrl.dispose();
    _stemCtrl.dispose();
    _leavesCtrl.dispose();
    _flowersCtrl.dispose();
    _fruitsCtrl.dispose();
    _fertilizationCtrl.dispose();
    _propagationCtrl.dispose();
    _wateringCtrl.dispose();
    _irrigationCtrl.dispose();
    _soilCtrl.dispose();
    _monitoringCtrl.dispose();
    _greenhousesCtrl.dispose();
    _machineryCtrl.dispose();
    _certificationsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1200);
    if (picked != null) {
      setState(() => _imageFile = picked);
    }
  }

  Future<String?> _uploadImage() async {
    if (_imageFile == null) return null;
    final ref = FirebaseStorage.instance
        .ref()
        .child('crops/${DateTime.now().millisecondsSinceEpoch}_${_imageFile!.name}');
    final uploadTask = ref.putFile(File(_imageFile!.path));
    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_imageFile == null && _uploadedImageUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor selecciona una imagen')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      // Upload image if not already uploaded
      _uploadedImageUrl ??= await _uploadImage();

      final commonNames = _commonNamesCtrl.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      final crop = CropModel(
        id: '',
        name: _nameCtrl.text.trim(),
        scientificName: _scientificNameCtrl.text.trim(),
        commonNames: commonNames,
        imageUrl: _uploadedImageUrl ?? '',
        category: _categoryCtrl.text.trim(),
        family: _familyCtrl.text.trim(),
        classification: _classificationCtrl.text.trim(),
        description: _descriptionCtrl.text.trim(),
        morphology: _morphologyCtrl.text.trim(),
        roots: _rootsCtrl.text.trim(),
        stem: _stemCtrl.text.trim(),
        leaves: _leavesCtrl.text.trim(),
        flowers: _flowersCtrl.text.trim(),
        fruits: _fruitsCtrl.text.trim(),
        fertilization: _fertilizationCtrl.text.trim(),
        propagation: _propagationCtrl.text.trim(),
        watering: _wateringCtrl.text.trim(),
        irrigationSystems: _irrigationCtrl.text.trim(),
        soil: _soilCtrl.text.trim(),
        monitoring: _monitoringCtrl.text.trim(),
        greenhouses: _greenhousesCtrl.text.trim(),
        machinery: _machineryCtrl.text.trim(),
        certifications: _certificationsCtrl.text.trim(),
        createdAt: DateTime.now(),
        createdBy: AuthService().currentUser?.uid,
      );

      await _cropRepo.addCrop(crop);

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Cultivo agregado exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
      navigator.pop();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Agregar Cultivo', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: MykywaColors.primaryYellow))
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                physics: const BouncingScrollPhysics(),
                children: [
                  // Image picker
                  _buildImagePicker(),
                  const SizedBox(height: 20),

                  // Basic info
                  _sectionLabel('Información Básica'),
                  _buildField(_nameCtrl, 'Nombre del cultivo *', required: true),
                  _buildField(_scientificNameCtrl, 'Nombre científico'),
                  _buildField(_commonNamesCtrl, 'Nombres comunes (separados por coma)'),
                  _buildCategoryDropdown(),
                  _buildField(_familyCtrl, 'Familia botánica'),
                  _buildField(_classificationCtrl, 'Clasificación provisional'),

                  const SizedBox(height: 16),
                  _sectionLabel('Descripción'),
                  _buildField(_descriptionCtrl, 'Descripción general', maxLines: 3),
                  _buildField(_morphologyCtrl, 'Morfología', maxLines: 3),
                  _buildField(_rootsCtrl, 'Raíces', maxLines: 2),
                  _buildField(_stemCtrl, 'Tallo', maxLines: 2),
                  _buildField(_leavesCtrl, 'Hojas', maxLines: 2),
                  _buildField(_flowersCtrl, 'Flores', maxLines: 2),
                  _buildField(_fruitsCtrl, 'Frutos', maxLines: 2),

                  const SizedBox(height: 16),
                  _sectionLabel('Manejo del Cultivo'),
                  _buildField(_fertilizationCtrl, 'Fertilización', maxLines: 3),
                  _buildField(_propagationCtrl, 'Propagación y reproducción', maxLines: 3),
                  _buildField(_wateringCtrl, 'Riego / Agua', maxLines: 2),
                  _buildField(_irrigationCtrl, 'Sistemas de riego', maxLines: 2),
                  _buildField(_soilCtrl, 'Suelos', maxLines: 2),
                  _buildField(_monitoringCtrl, 'Monitoreo', maxLines: 2),
                  _buildField(_greenhousesCtrl, 'Invernaderos y coberturas', maxLines: 2),
                  _buildField(_machineryCtrl, 'Maquinaria', maxLines: 2),
                  _buildField(_certificationsCtrl, 'Certificaciones', maxLines: 2),

                  const SizedBox(height: 24),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: Text('Guardar Cultivo', style: GoogleFonts.poppins(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: MykywaColors.lightGrey,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: MykywaColors.primaryYellow.withValues(alpha: 0.4)),
          image: _imageFile != null
              ? DecorationImage(
                  image: FileImage(File(_imageFile!.path)),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: _imageFile == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined, size: 48, color: MykywaColors.primaryYellow),
                  const SizedBox(height: 8),
                  Text(
                    'Toca para seleccionar imagen',
                    style: GoogleFonts.inter(color: MykywaColors.greyText),
                  ),
                ],
              )
            : null,
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: _categoryCtrl.text.isEmpty ? null : _categoryCtrl.text,
        decoration: InputDecoration(
          labelText: 'Categoría',
          labelStyle: GoogleFonts.inter(color: MykywaColors.greyText),
        ),
        items: _categories
            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
            .toList(),
        onChanged: (v) => _categoryCtrl.text = v ?? '',
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 4),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: MykywaColors.accentGreen,
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label,
      {int maxLines = 1, bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        style: GoogleFonts.inter(fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.inter(color: MykywaColors.greyText, fontSize: 13),
        ),
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? 'Campo requerido' : null
            : null,
      ),
    );
  }
}
