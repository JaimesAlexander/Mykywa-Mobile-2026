import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/repositories/post_repository.dart';
import 'package:mykywa_mobile/repositories/profile_repository.dart';
import 'package:mykywa_mobile/services/auth_service.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

class CreatePostScreen extends StatefulWidget {
  final String? topicId;

  const CreatePostScreen({super.key, this.topicId});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _contentController = TextEditingController();
  File? _selectedImage;
  bool _isLoading = false;
  double _uploadProgress = 0;

  // Hashtag state
  final List<String> _selectedHashtags = [];
  bool _showTagSuggestions = false;

  static const _suggestedTags = [
    'Cosecha',
    'Poscosecha',
    'Polinización',
    'Propiedades industriales',
    'Podas',
    'Método de cosecha',
    'Tiempo de cosecha',
    'Aspectos ambientales',
    'Fertilización',
    'Riego',
    'Plagas',
    'Suelos',
    'Orgánico',
    'Ganadería',
    'Protección',
  ];

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  List<String> _extractHashtags(String text) {
    final regex = RegExp(r'#(\w+)');
    return regex.allMatches(text).map((m) => m.group(1)!).toList();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() => _selectedImage = File(picked.path));
    }
  }

  Future<void> _publish() async {
    final text = _contentController.text.trim();
    if (text.isEmpty && _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Escribe algo o selecciona una imagen'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      final user = AuthService().currentUser;
      if (user == null) throw Exception('No has iniciado sesión');

      String? imageUrl;

      if (_selectedImage != null) {
        final ref = FirebaseStorage.instance.ref(
            'posts/${DateTime.now().millisecondsSinceEpoch}_${user.uid}.jpg');
        final task = ref.putFile(_selectedImage!);
        task.snapshotEvents.listen((snap) {
          if (mounted) {
            setState(() {
              _uploadProgress =
                  snap.bytesTransferred / (snap.totalBytes > 0 ? snap.totalBytes : 1);
            });
          }
        });
        final snapshot = await task;
        imageUrl = await snapshot.ref.getDownloadURL();
      }

      // Combine explicitly selected tags + inline #hashtags
      final inlineTags = _extractHashtags(text);
      final allTags = {..._selectedHashtags, ...inlineTags}.toList();

      final post = PostModel(
        id: '',
        authorId: user.uid,
        content: text,
        imageUrl: imageUrl,
        topicId: widget.topicId,
        hashtags: allTags,
        createdAt: DateTime.now(),
      );

      await PostRepository().addPost(post);

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Publicación creada'),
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
    final uid = AuthService().currentUser?.uid;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // ── Yellow header with avatar + Publicar ──────────
          _buildHeader(uid),

          // ── Body ─────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),

                  // Hashtag chip row
                  _buildHashtagRow(),

                  const SizedBox(height: 12),

                  // Topic suggestions dropdown
                  if (_showTagSuggestions) _buildTagSuggestions(),

                  // Text input
                  TextField(
                    controller: _contentController,
                    maxLines: null,
                    minLines: 5,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      color: MykywaColors.darkText,
                      height: 1.6,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Escribe tu publicación...',
                      hintStyle: GoogleFonts.inter(
                        color: MykywaColors.greyText,
                        fontSize: 15,
                      ),
                      border: InputBorder.none,
                    ),
                  ),

                  // Selected image preview
                  if (_selectedImage != null) ...[
                    const SizedBox(height: 12),
                    _buildImagePreview(),
                  ],

                  // Upload progress
                  if (_isLoading && _uploadProgress > 0 && _uploadProgress < 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: LinearProgressIndicator(
                        value: _uploadProgress,
                        color: MykywaColors.primaryYellow,
                        backgroundColor: MykywaColors.lightGrey,
                      ),
                    ),

                  const SizedBox(height: 32),

                  // Camera + Photos buttons
                  _buildMediaButtons(),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────

  Widget _buildHeader(String? uid) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.only(top: topPadding),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF5C51B), Color(0xFFFFD54F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
        child: Column(
          children: [
            // Top row: back + Publicar
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _isLoading ? null : _publish,
                  child: Text(
                    'Publicar',
                    style: GoogleFonts.poppins(
                      color: _isLoading ? Colors.white54 : Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            // Centered avatar
            if (uid != null)
              StreamBuilder<UserModel?>(
                stream: ProfileRepository().getUserStream(uid),
                builder: (context, snap) {
                  final user = snap.data;
                  final photoUrl = user?.photoURL;
                  return CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.white.withValues(alpha: 0.3),
                    backgroundImage: photoUrl != null && photoUrl.isNotEmpty
                        ? CachedNetworkImageProvider(photoUrl)
                        : null,
                    child: photoUrl == null || photoUrl.isEmpty
                        ? const Icon(Icons.person,
                            size: 36, color: Colors.white)
                        : null,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  // ── Hashtag Row ────────────────────────────────────────────

  Widget _buildHashtagRow() {
    return Row(
      children: [
        // # icon button to toggle suggestions
        GestureDetector(
          onTap: () =>
              setState(() => _showTagSuggestions = !_showTagSuggestions),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _showTagSuggestions
                  ? MykywaColors.primaryYellow.withValues(alpha: 0.15)
                  : MykywaColors.lightGrey,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '#',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: MykywaColors.primaryYellow,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // Selected tag chips
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _selectedHashtags.map((tag) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Chip(
                    label: Text(
                      '#$tag',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: MykywaColors.primaryYellow,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    deleteIconColor: MykywaColors.primaryYellow,
                    onDeleted: () {
                      setState(() => _selectedHashtags.remove(tag));
                    },
                    backgroundColor:
                        MykywaColors.primaryYellow.withValues(alpha: 0.1),
                    side: BorderSide(
                      color: MykywaColors.primaryYellow.withValues(alpha: 0.3),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        // Dropdown toggle
        if (_selectedHashtags.isNotEmpty || _showTagSuggestions)
          GestureDetector(
            onTap: () =>
                setState(() => _showTagSuggestions = !_showTagSuggestions),
            child: Icon(
              _showTagSuggestions
                  ? Icons.keyboard_arrow_up
                  : Icons.keyboard_arrow_down,
              color: MykywaColors.greyText,
            ),
          ),
      ],
    );
  }

  // ── Tag Suggestions ────────────────────────────────────────

  Widget _buildTagSuggestions() {
    final available =
        _suggestedTags.where((t) => !_selectedHashtags.contains(t)).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MykywaColors.lightGrey,
        borderRadius: BorderRadius.circular(12),
      ),
      constraints: const BoxConstraints(maxHeight: 180),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: available.length,
        itemBuilder: (context, index) {
          final tag = available[index];
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedHashtags.add(tag);
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                '#$tag',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: index == 0
                      ? MykywaColors.primaryYellow
                      : MykywaColors.darkText,
                  fontWeight:
                      index == 0 ? FontWeight.w500 : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Image Preview ──────────────────────────────────────────

  Widget _buildImagePreview() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            _selectedImage!,
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: GestureDetector(
            onTap: () => setState(() => _selectedImage = null),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 18),
            ),
          ),
        ),
      ],
    );
  }

  // ── Media Buttons ──────────────────────────────────────────

  Widget _buildMediaButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _CircularMediaButton(
          icon: Icons.camera_alt_outlined,
          label: 'Cámara',
          onTap: () => _pickImage(ImageSource.camera),
        ),
        const SizedBox(width: 32),
        _CircularMediaButton(
          icon: Icons.photo_library_outlined,
          label: 'Fotos',
          onTap: () => _pickImage(ImageSource.gallery),
        ),
      ],
    );
  }
}

class _CircularMediaButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _CircularMediaButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade300, width: 1.5),
            ),
            child: Icon(icon, size: 26, color: MykywaColors.greyText),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: MykywaColors.greyText,
            ),
          ),
        ],
      ),
    );
  }
}
