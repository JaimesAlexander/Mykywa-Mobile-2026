import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/repositories/profile_repository.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with SingleTickerProviderStateMixin {
  final _profileRepo = ProfileRepository();
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  double _uploadProgress = 0;
  XFile? _avatarFile;
  XFile? _coverFile;

  late final TextEditingController _displayNameCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _activityTitleCtrl;
  late final TextEditingController _locationCtrl;
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _displayNameCtrl = TextEditingController(text: widget.user.displayName);
    _bioCtrl = TextEditingController(text: widget.user.bio);
    _activityTitleCtrl = TextEditingController(text: widget.user.activityTitle);
    _locationCtrl = TextEditingController(text: widget.user.location);
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeIn = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOutCubic);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _displayNameCtrl.dispose();
    _bioCtrl.dispose();
    _activityTitleCtrl.dispose();
    _locationCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  // ── Image picking ──────────────────────────────────────────

  Future<void> _pickAvatar() async {
    final source = await _showImageSourcePicker();
    if (source == null) return;
    final picked = await ImagePicker().pickImage(source: source, maxWidth: 800);
    if (picked != null) setState(() => _avatarFile = picked);
  }

  Future<void> _pickCover() async {
    final source = await _showImageSourcePicker();
    if (source == null) return;
    final picked =
        await ImagePicker().pickImage(source: source, maxWidth: 1600);
    if (picked != null) setState(() => _coverFile = picked);
  }

  Future<ImageSource?> _showImageSourcePicker() async {
    return showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Seleccionar imagen',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: MykywaColors.primaryYellow.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.photo_library_outlined,
                      color: MykywaColors.primaryYellow),
                ),
                title: Text('Galería',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: MykywaColors.accentGreen.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.camera_alt_outlined,
                      color: MykywaColors.accentGreen),
                ),
                title: Text('Cámara',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Upload helpers ─────────────────────────────────────────

  Future<String?> _uploadImage(XFile file, String path) async {
    final ref = FirebaseStorage.instance.ref().child(path);
    final task = ref.putFile(File(file.path));
    task.snapshotEvents.listen((snap) {
      if (mounted) {
        setState(() {
          _uploadProgress = snap.bytesTransferred / snap.totalBytes;
        });
      }
    });
    final snapshot = await task;
    return await snapshot.ref.getDownloadURL();
  }

  // ── Save ───────────────────────────────────────────────────

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _uploadProgress = 0;
    });
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      final updates = <String, dynamic>{
        'displayName': _displayNameCtrl.text.trim(),
        'bio': _bioCtrl.text.trim(),
        'activityTitle': _activityTitleCtrl.text.trim(),
        'location': _locationCtrl.text.trim(),
      };

      // Upload avatar if changed
      if (_avatarFile != null) {
        final ts = DateTime.now().millisecondsSinceEpoch;
        final url = await _uploadImage(
          _avatarFile!,
          'users/${widget.user.uid}/profile/$ts.jpg',
        );
        if (url != null) updates['photoURL'] = url;
      }

      // Upload cover if changed
      if (_coverFile != null) {
        final ts = DateTime.now().millisecondsSinceEpoch;
        final url = await _uploadImage(
          _coverFile!,
          'users/${widget.user.uid}/cover/$ts.jpg',
        );
        if (url != null) updates['coverURL'] = url;
      }

      await _profileRepo.updateProfile(widget.user.uid, updates);

      messenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text('Perfil actualizado',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
            ],
          ),
          backgroundColor: MykywaColors.accentGreen,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      navigator.pop();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _uploadProgress = 0;
        });
      }
    }
  }

  bool get _hasChanges {
    return _avatarFile != null ||
        _coverFile != null ||
        _displayNameCtrl.text.trim() != (widget.user.displayName) ||
        _bioCtrl.text.trim() != (widget.user.bio) ||
        _activityTitleCtrl.text.trim() != (widget.user.activityTitle) ||
        _locationCtrl.text.trim() != (widget.user.location);
  }

  // ── Build ──────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _showDiscardDialog();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        body: Stack(
          children: [
            Form(
              key: _formKey,
              child: FadeTransition(
                opacity: _fadeIn,
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // ── Cover photo + Avatar hero ──
                    SliverToBoxAdapter(
                      child: _buildCoverSection(topPadding),
                    ),
                    // ── Form body ──
                    SliverToBoxAdapter(
                      child: _buildFormBody(),
                    ),
                  ],
                ),
              ),
            ),

            // Upload progress bar
            if (_isSaving)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: _buildProgressOverlay(topPadding),
              ),
          ],
        ),
      ),
    );
  }

  void _showDiscardDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Descartar cambios?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text(
          'Tienes cambios sin guardar. ¿Deseas descartarlos?',
          style: GoogleFonts.inter(color: MykywaColors.greyText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancelar',
                style: GoogleFonts.inter(color: MykywaColors.greyText)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Text('Descartar',
                style: GoogleFonts.inter(
                    color: Colors.red, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  // ── Cover + Avatar section ─────────────────────────────────

  Widget _buildCoverSection(double topPadding) {
    final hasCover = _coverFile != null ||
        (widget.user.coverURL != null && widget.user.coverURL!.isNotEmpty);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Cover image
        GestureDetector(
          onTap: _isSaving ? null : _pickCover,
          child: Container(
            height: 200 + topPadding,
            width: double.infinity,
            decoration: !hasCover
                ? const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFF5C51B), Color(0xFFFFD54F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  )
                : null,
            child: _coverFile != null
                ? Image.file(File(_coverFile!.path),
                    fit: BoxFit.cover, width: double.infinity)
                : (widget.user.coverURL != null &&
                        widget.user.coverURL!.isNotEmpty)
                    ? CachedNetworkImage(
                        imageUrl: widget.user.coverURL!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      )
                    : null,
          ),
        ),

        // Gradient overlay on cover
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.3),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.15),
                ],
                stops: const [0, 0.4, 1],
              ),
            ),
          ),
        ),

        // Cover edit badge
        Positioned(
          bottom: 60,
          right: 16,
          child: GestureDetector(
            onTap: _isSaving ? null : _pickCover,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                  const SizedBox(width: 6),
                  Text('Editar portada',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      )),
                ],
              ),
            ),
          ),
        ),

        // Top bar
        Positioned(
          top: topPadding + 8,
          left: 8,
          right: 8,
          child: Row(
            children: [
              _CircleIconBtn(
                icon: Icons.arrow_back,
                onTap: () {
                  if (_hasChanges) {
                    _showDiscardDialog();
                  } else {
                    Navigator.pop(context);
                  }
                },
              ),
              const Spacer(),
              Text(
                'Editar Perfil',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // Save button in header
              GestureDetector(
                onTap: _isSaving ? null : _save,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    'Guardar',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: MykywaColors.primaryYellow,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Avatar overlay at bottom of cover
        Positioned(
          bottom: -50,
          left: 0,
          right: 0,
          child: Center(
            child: GestureDetector(
              onTap: _isSaving ? null : _pickAvatar,
              child: Stack(
                children: [
                  // Glow
                  Container(
                    width: 108,
                    height: 108,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: MykywaColors.primaryYellow
                              .withValues(alpha: 0.35),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  // Avatar
                  Hero(
                    tag: 'profile-avatar',
                    child: Container(
                      width: 108,
                      height: 108,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        image: _avatarFile != null
                            ? DecorationImage(
                                image: FileImage(File(_avatarFile!.path)),
                                fit: BoxFit.cover)
                            : (widget.user.photoURL != null &&
                                    widget.user.photoURL!.isNotEmpty)
                                ? DecorationImage(
                                    image: CachedNetworkImageProvider(
                                        widget.user.photoURL!),
                                    fit: BoxFit.cover)
                                : null,
                      ),
                      child: _avatarFile == null &&
                              (widget.user.photoURL == null ||
                                  widget.user.photoURL!.isEmpty)
                          ? const Icon(Icons.person,
                              size: 44, color: MykywaColors.greyText)
                          : null,
                    ),
                  ),
                  // Camera badge
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: MykywaColors.primaryYellow,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.camera_alt,
                          size: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Form body ──────────────────────────────────────────────

  Widget _buildFormBody() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 66, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name label centered
          Center(
            child: Text(
              _displayNameCtrl.text.isNotEmpty
                  ? _displayNameCtrl.text
                  : 'Tu nombre',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: MykywaColors.darkText,
              ),
            ),
          ),
          if (_activityTitleCtrl.text.isNotEmpty)
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: MykywaColors.primaryYellow.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _activityTitleCtrl.text,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: MykywaColors.primaryYellow,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 28),

          // Section header
          _SectionLabel(label: 'Información personal'),
          const SizedBox(height: 12),

          // Form card
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _PremiumField(
                    controller: _displayNameCtrl,
                    label: 'Nombre completo',
                    icon: Icons.person_outline,
                    required: true,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 20),
                  _PremiumField(
                    controller: _activityTitleCtrl,
                    label: 'Actividad principal',
                    icon: Icons.work_outline,
                    hint: 'Ej: Agricultor, Veterinario...',
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 20),
                  _PremiumField(
                    controller: _locationCtrl,
                    label: 'Ubicación',
                    icon: Icons.location_on_outlined,
                    hint: 'Ej: Bogotá, Colombia',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _SectionLabel(label: 'Sobre ti'),
          const SizedBox(height: 12),

          // Bio card
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: _PremiumField(
                controller: _bioCtrl,
                label: 'Descripción',
                icon: Icons.edit_note,
                hint: 'Cuéntanos sobre ti, tus cultivos, tu experiencia...',
                maxLines: 5,
                maxLength: 300,
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Save button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: MykywaColors.primaryYellow,
                foregroundColor: Colors.white,
                elevation: 3,
                shadowColor:
                    MykywaColors.primaryYellow.withValues(alpha: 0.35),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_outline, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Guardar cambios',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 16),

          // Cancel link
          Center(
            child: TextButton(
              onPressed: () {
                if (_hasChanges) {
                  _showDiscardDialog();
                } else {
                  Navigator.pop(context);
                }
              },
              child: Text(
                'Cancelar',
                style: GoogleFonts.inter(
                  color: MykywaColors.greyText,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Progress overlay ───────────────────────────────────────

  Widget _buildProgressOverlay(double topPadding) {
    return Container(
      padding: EdgeInsets.only(top: topPadding),
      color: Colors.black.withValues(alpha: 0.7),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: MykywaColors.primaryYellow,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Guardando perfil...',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _uploadProgress > 0 ? _uploadProgress : null,
                backgroundColor: Colors.white24,
                color: MykywaColors.primaryYellow,
                minHeight: 4,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ── Premium Form Field ─────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════

class _PremiumField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? hint;
  final int maxLines;
  final int? maxLength;
  final bool required;
  final ValueChanged<String>? onChanged;

  const _PremiumField({
    required this.controller,
    required this.label,
    required this.icon,
    this.hint,
    this.maxLines = 1,
    this.maxLength,
    this.required = false,
    this.onChanged,
  });

  @override
  State<_PremiumField> createState() => _PremiumFieldState();
}

class _PremiumFieldState extends State<_PremiumField>
    with SingleTickerProviderStateMixin {
  late final FocusNode _focusNode;
  late final AnimationController _animCtrl;
  late final Animation<double> _borderAnimation;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _borderAnimation = CurvedAnimation(
      parent: _animCtrl,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() => _isFocused = _focusNode.hasFocus);
    if (_focusNode.hasFocus) {
      _animCtrl.forward();
    } else {
      _animCtrl.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _borderAnimation,
      builder: (context, child) {
        final borderColor = Color.lerp(
          const Color(0xFFE8E8E8),
          MykywaColors.primaryYellow,
          _borderAnimation.value,
        )!;
        final iconColor = Color.lerp(
          MykywaColors.greyText,
          MykywaColors.primaryYellow,
          _borderAnimation.value,
        )!;
        final bgColor = Color.lerp(
          const Color(0xFFF8F8F8),
          MykywaColors.primaryYellow.withValues(alpha: 0.04),
          _borderAnimation.value,
        )!;

        return Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: borderColor,
              width: _isFocused ? 1.5 : 1,
            ),
          ),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            maxLines: widget.maxLines,
            maxLength: widget.maxLength,
            onChanged: widget.onChanged,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: MykywaColors.darkText,
            ),
            decoration: InputDecoration(
              labelText: widget.label,
              hintText: widget.hint,
              labelStyle: GoogleFonts.inter(
                color: _isFocused
                    ? MykywaColors.primaryYellow
                    : MykywaColors.greyText,
                fontSize: 13,
                fontWeight: _isFocused ? FontWeight.w600 : FontWeight.w400,
              ),
              hintStyle: GoogleFonts.inter(
                color: MykywaColors.greyText.withValues(alpha: 0.5),
                fontSize: 13,
              ),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 12, right: 8),
                child: Icon(widget.icon, size: 20, color: iconColor),
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 40,
                minHeight: 40,
              ),
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: widget.maxLines > 1 ? 16 : 14,
              ),
              counterStyle: GoogleFonts.inter(
                fontSize: 11,
                color: MykywaColors.greyText,
              ),
            ),
            validator: widget.required
                ? (v) => (v == null || v.trim().isEmpty)
                    ? 'Campo requerido'
                    : null
                : null,
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ── Helper Widgets ─────────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: MykywaColors.primaryYellow,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: MykywaColors.darkText,
          ),
        ),
      ],
    );
  }
}

class _CircleIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}
