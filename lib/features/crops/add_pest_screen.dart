import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:mykywa_mobile/models/crop_model.dart';
import 'package:mykywa_mobile/models/pest_model.dart';
import 'package:mykywa_mobile/repositories/crop_repository.dart';
import 'package:mykywa_mobile/repositories/pest_repository.dart';
import 'package:mykywa_mobile/services/auth_service.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

class AddPestScreen extends StatefulWidget {
  final String? preselectedCropId;

  const AddPestScreen({super.key, this.preselectedCropId});

  @override
  State<AddPestScreen> createState() => _AddPestScreenState();
}

class _AddPestScreenState extends State<AddPestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pestRepo = PestRepository();
  bool _isLoading = false;
  XFile? _imageFile;
  String? _uploadedImageUrl;
  String? _selectedCropId;

  final _nameCtrl = TextEditingController();
  final _scientificNameCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _symptomsCtrl = TextEditingController();
  final _treatmentCtrl = TextEditingController();
  final _preventionCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedCropId = widget.preselectedCropId;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _scientificNameCtrl.dispose();
    _descriptionCtrl.dispose();
    _symptomsCtrl.dispose();
    _treatmentCtrl.dispose();
    _preventionCtrl.dispose();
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
        .child('pests/${DateTime.now().millisecondsSinceEpoch}_${_imageFile!.name}');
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
      _uploadedImageUrl ??= await _uploadImage();

      final pest = PestModel(
        id: '',
        name: _nameCtrl.text.trim(),
        scientificName: _scientificNameCtrl.text.trim(),
        description: _descriptionCtrl.text.trim(),
        imageUrl: _uploadedImageUrl ?? '',
        associatedCropId: _selectedCropId,
        symptoms: _symptomsCtrl.text.trim(),
        treatment: _treatmentCtrl.text.trim(),
        prevention: _preventionCtrl.text.trim(),
        createdAt: DateTime.now(),
        createdBy: AuthService().currentUser?.uid,
      );

      await _pestRepo.addPest(pest);

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Plaga agregada exitosamente'),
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
        title: Text('Agregar Plaga', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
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

                  // Crop selector
                  _buildCropSelector(),
                  const SizedBox(height: 12),

                  _buildField(_nameCtrl, 'Nombre de la plaga *', required: true),
                  _buildField(_scientificNameCtrl, 'Nombre científico'),
                  _buildField(_descriptionCtrl, 'Descripción *', maxLines: 3, required: true),
                  _buildField(_symptomsCtrl, 'Síntomas', maxLines: 3),
                  _buildField(_treatmentCtrl, 'Tratamiento', maxLines: 3),
                  _buildField(_preventionCtrl, 'Prevención', maxLines: 3),

                  const SizedBox(height: 24),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: Text('Guardar Plaga', style: GoogleFonts.poppins(fontSize: 16)),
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

  Widget _buildCropSelector() {
    return StreamBuilder<List<CropModel>>(
      stream: CropRepository().getCrops(),
      builder: (context, snapshot) {
        final crops = snapshot.data ?? [];
        return DropdownButtonFormField<String>(
          initialValue: _selectedCropId,
          decoration: InputDecoration(
            labelText: 'Cultivo asociado',
            labelStyle: GoogleFonts.inter(color: MykywaColors.greyText),
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('Ninguno (plaga general)')),
            ...crops.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
          ],
          onChanged: (v) => setState(() => _selectedCropId = v),
        );
      },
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
