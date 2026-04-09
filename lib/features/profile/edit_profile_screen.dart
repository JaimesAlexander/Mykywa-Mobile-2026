import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/repositories/profile_repository.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _profileRepo = ProfileRepository();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  XFile? _avatarFile;

  late final TextEditingController _displayNameCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _activityTitleCtrl;
  late final TextEditingController _locationCtrl;

  @override
  void initState() {
    super.initState();
    _displayNameCtrl = TextEditingController(text: widget.user.displayName);
    _bioCtrl = TextEditingController(text: widget.user.bio);
    _activityTitleCtrl = TextEditingController(text: widget.user.activityTitle);
    _locationCtrl = TextEditingController(text: widget.user.location);
  }

  @override
  void dispose() {
    _displayNameCtrl.dispose();
    _bioCtrl.dispose();
    _activityTitleCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800);
    if (picked != null) setState(() => _avatarFile = picked);
  }

  Future<String?> _uploadAvatar() async {
    if (_avatarFile == null) return null;
    final ref = FirebaseStorage.instance
        .ref()
        .child('users/${widget.user.uid}/profile/${DateTime.now().millisecondsSinceEpoch}.jpg');
    final task = ref.putFile(File(_avatarFile!.path));
    final snapshot = await task;
    return await snapshot.ref.getDownloadURL();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      String? newPhotoURL;
      if (_avatarFile != null) {
        newPhotoURL = await _uploadAvatar();
      }

      final updates = <String, dynamic>{
        'displayName': _displayNameCtrl.text.trim(),
        'bio': _bioCtrl.text.trim(),
        'activityTitle': _activityTitleCtrl.text.trim(),
        'location': _locationCtrl.text.trim(),
      };
      if (newPhotoURL != null) updates['photoURL'] = newPhotoURL;

      await _profileRepo.updateProfile(widget.user.uid, updates);

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Perfil actualizado'),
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Tu perfil', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: MykywaColors.primaryYellow))
          : Form(
              key: _formKey,
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  // Dark header banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    color: const Color(0xFF3A3A5C),
                    child: Column(
                      children: [
                        Text(
                          'Describe tu perfil',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Cuéntanos sobre ti',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Avatar picker
                  Center(
                    child: GestureDetector(
                      onTap: _pickAvatar,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: MykywaColors.lightGrey,
                            backgroundImage: _avatarFile != null
                                ? FileImage(File(_avatarFile!.path))
                                : (widget.user.photoURL != null &&
                                        widget.user.photoURL!.isNotEmpty
                                    ? NetworkImage(widget.user.photoURL!)
                                        as ImageProvider
                                    : null),
                            child: _avatarFile == null &&
                                    (widget.user.photoURL == null ||
                                        widget.user.photoURL!.isEmpty)
                                ? const Icon(Icons.person,
                                    size: 40, color: MykywaColors.greyText)
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: MykywaColors.primaryYellow,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt,
                                  size: 16, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Form fields
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        _buildField(_displayNameCtrl, 'Nombre *',
                            required: true),
                        _buildField(_activityTitleCtrl,
                            'Actividad principal (ej: Veterinario)'),
                        _buildField(_locationCtrl, 'Ubicación'),
                        _buildField(_bioCtrl, 'Descripción de perfil',
                            maxLines: 4),

                        const SizedBox(height: 32),

                        // Save button — matches perfil.png "Siguiente" style
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _save,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: MykywaColors.primaryYellow,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child: Text('Siguiente',
                                style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label,
      {int maxLines = 1, bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        style: GoogleFonts.inter(fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle:
              GoogleFonts.inter(color: MykywaColors.greyText, fontSize: 13),
          focusedBorder: const UnderlineInputBorder(
            borderSide:
                BorderSide(color: MykywaColors.primaryYellow, width: 2),
          ),
        ),
        validator: required
            ? (v) =>
                (v == null || v.trim().isEmpty) ? 'Campo requerido' : null
            : null,
      ),
    );
  }
}
