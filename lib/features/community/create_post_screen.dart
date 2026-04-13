import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart' as emoji;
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

class _CreatePostScreenState extends State<CreatePostScreen>
    with TickerProviderStateMixin {
  final _contentController = TextEditingController();
  final _contentFocus = FocusNode();

  // Media state
  File? _selectedImage;
  File? _selectedPdf;
  String? _pdfFileName;
  File? _recordedAudio;
  bool _isLoading = false;
  double _uploadProgress = 0;

  // Audio recording state
  final _recorder = AudioRecorder();
  final _audioPlayer = AudioPlayer();
  bool _isRecording = false;
  Duration _recordingDuration = Duration.zero;
  Timer? _recordingTimer;
  List<double> _waveformData = [];
  bool _isPlayingPreview = false;

  // UI state
  bool _showEmojiPicker = false;
  bool _showTagSuggestions = false;
  final List<String> _selectedHashtags = [];

  // Animation
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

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
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _pulseAnimation = Tween(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _contentController.dispose();
    _contentFocus.dispose();
    _recorder.dispose();
    _audioPlayer.dispose();
    _recordingTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  // ── Helpers ────────────────────────────────────────────────

  List<String> _extractHashtags(String text) {
    final regex = RegExp(r'#(\w+)');
    return regex.allMatches(text).map((m) => m.group(1)!).toList();
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // ── Image picking ─────────────────────────────────────────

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

  // ── PDF picking ───────────────────────────────────────────

  Future<void> _pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedPdf = File(result.files.single.path!);
        _pdfFileName = result.files.single.name;
      });
    }
  }

  // ── Audio recording ───────────────────────────────────────

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    if (!await _recorder.hasPermission()) return;

    final dir = Directory.systemTemp;
    final path =
        '${dir.path}/mykywa_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await _recorder.start(const RecordConfig(), path: path);

    _pulseController.repeat(reverse: true);
    _waveformData = [];
    _recordingDuration = Duration.zero;

    _recordingTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      setState(() {
        _recordingDuration += const Duration(milliseconds: 100);
        // Generate waveform amplitude
        _waveformData.add(0.3 + Random().nextDouble() * 0.7);
        if (_waveformData.length > 80) _waveformData.removeAt(0);
      });
    });

    setState(() => _isRecording = true);
  }

  Future<void> _stopRecording() async {
    _recordingTimer?.cancel();
    _pulseController.stop();
    _pulseController.reset();

    final path = await _recorder.stop();
    if (path != null) {
      setState(() {
        _recordedAudio = File(path);
        _isRecording = false;
      });
    }
  }

  Future<void> _playAudioPreview() async {
    if (_recordedAudio == null) return;
    if (_isPlayingPreview) {
      await _audioPlayer.stop();
      setState(() => _isPlayingPreview = false);
    } else {
      await _audioPlayer.play(DeviceFileSource(_recordedAudio!.path));
      setState(() => _isPlayingPreview = true);
      _audioPlayer.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _isPlayingPreview = false);
      });
    }
  }

  // ── Upload a file to Storage ──────────────────────────────

  Future<String?> _uploadFile(File file, String folder, String ext) async {
    final user = AuthService().currentUser;
    if (user == null) return null;

    final ref = FirebaseStorage.instance.ref(
        '$folder/${DateTime.now().millisecondsSinceEpoch}_${user.uid}.$ext');
    final task = ref.putFile(file);
    task.snapshotEvents.listen((snap) {
      if (mounted) {
        setState(() {
          _uploadProgress = snap.bytesTransferred /
              (snap.totalBytes > 0 ? snap.totalBytes : 1);
        });
      }
    });
    final snapshot = await task;
    return snapshot.ref.getDownloadURL();
  }

  // ── Publish ───────────────────────────────────────────────

  Future<void> _publish() async {
    final text = _contentController.text.trim();
    if (text.isEmpty &&
        _selectedImage == null &&
        _selectedPdf == null &&
        _recordedAudio == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Escribe algo o adjunta contenido'),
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
      String? audioUrl;
      String? pdfUrl;

      if (_selectedImage != null) {
        imageUrl = await _uploadFile(_selectedImage!, 'posts', 'jpg');
      }
      if (_recordedAudio != null) {
        audioUrl = await _uploadFile(_recordedAudio!, 'posts', 'm4a');
      }
      if (_selectedPdf != null) {
        pdfUrl = await _uploadFile(_selectedPdf!, 'posts', 'pdf');
      }

      final inlineTags = _extractHashtags(text);
      final allTags = {..._selectedHashtags, ...inlineTags}.toList();

      final post = PostModel(
        id: '',
        authorId: user.uid,
        content: text,
        imageUrl: imageUrl,
        audioUrl: audioUrl,
        pdfUrl: pdfUrl,
        pdfName: _pdfFileName,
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

  // ── Build ─────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final uid = AuthService().currentUser?.uid;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(uid),
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (_showEmojiPicker) setState(() => _showEmojiPicker = false);
                _contentFocus.requestFocus();
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    _buildHashtagRow(),
                    const SizedBox(height: 12),
                    if (_showTagSuggestions) _buildTagSuggestions(),
                    _buildTextInput(),
                    if (_selectedImage != null) ...[
                      const SizedBox(height: 12),
                      _buildImagePreview(),
                    ],
                    if (_selectedPdf != null) ...[
                      const SizedBox(height: 12),
                      _buildPdfPreview(),
                    ],
                    if (_isRecording) ...[
                      const SizedBox(height: 16),
                      _buildRecordingIndicator(),
                    ],
                    if (_recordedAudio != null && !_isRecording) ...[
                      const SizedBox(height: 12),
                      _buildAudioPreview(),
                    ],
                    if (_isLoading && _uploadProgress > 0 && _uploadProgress < 1)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: _uploadProgress,
                            color: MykywaColors.primaryYellow,
                            backgroundColor: MykywaColors.lightGrey,
                            minHeight: 6,
                          ),
                        ),
                      ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ),
          // ── Bottom Toolbar ──────────────────────────────
          _buildBottomToolbar(),
          if (_showEmojiPicker) _buildEmojiPicker(),
        ],
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────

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
        padding: const EdgeInsets.fromLTRB(4, 4, 8, 12),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 26),
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(width: 8),
            if (uid != null)
              StreamBuilder<UserModel?>(
                stream: ProfileRepository().getUserStream(uid),
                builder: (context, snap) {
                  final user = snap.data;
                  final photoUrl = user?.photoURL;
                  return CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.white.withValues(alpha: 0.3),
                    backgroundImage: photoUrl != null && photoUrl.isNotEmpty
                        ? CachedNetworkImageProvider(photoUrl)
                        : null,
                    child: photoUrl == null || photoUrl.isEmpty
                        ? const Icon(Icons.person,
                            size: 22, color: Colors.white)
                        : null,
                  );
                },
              ),
            const Spacer(),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _publish,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: MykywaColors.primaryYellow,
                  disabledBackgroundColor: Colors.white54,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: MykywaColors.primaryYellow,
                        ),
                      )
                    : Text(
                        'Publicar',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Text Input ────────────────────────────────────────────

  Widget _buildTextInput() {
    return TextField(
      controller: _contentController,
      focusNode: _contentFocus,
      maxLines: null,
      minLines: 4,
      style: GoogleFonts.inter(
        fontSize: 16,
        color: MykywaColors.darkText,
        height: 1.6,
      ),
      decoration: InputDecoration(
        hintText: '¿Qué quieres compartir hoy?',
        hintStyle: GoogleFonts.inter(
          color: Colors.grey.shade400,
          fontSize: 16,
        ),
        border: InputBorder.none,
      ),
      onTap: () {
        if (_showEmojiPicker) setState(() => _showEmojiPicker = false);
      },
    );
  }

  // ── Bottom Toolbar ────────────────────────────────────────

  Widget _buildBottomToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          _ToolbarButton(
            icon: Icons.image_outlined,
            color: const Color(0xFF4CAF50),
            onTap: () => _pickImage(ImageSource.gallery),
            active: _selectedImage != null,
          ),
          _ToolbarButton(
            icon: Icons.camera_alt_outlined,
            color: const Color(0xFF2196F3),
            onTap: () => _pickImage(ImageSource.camera),
          ),
          _ToolbarButton(
            icon: Icons.mic_outlined,
            color: _isRecording ? Colors.red : const Color(0xFFFF9800),
            onTap: _toggleRecording,
            active: _isRecording || _recordedAudio != null,
          ),
          _ToolbarButton(
            icon: Icons.picture_as_pdf_outlined,
            color: const Color(0xFFE53935),
            onTap: _pickPdf,
            active: _selectedPdf != null,
          ),
          _ToolbarButton(
            icon: Icons.emoji_emotions_outlined,
            color: const Color(0xFFF5C51B),
            onTap: () {
              _contentFocus.unfocus();
              setState(() => _showEmojiPicker = !_showEmojiPicker);
            },
            active: _showEmojiPicker,
          ),
          const Spacer(),
          // Character count
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _contentController,
            builder: (_, value, _) {
              final len = value.text.length;
              final color = len > 500
                  ? Colors.red
                  : len > 400
                      ? Colors.orange
                      : MykywaColors.greyText;
              return Text(
                '$len/500',
                style: GoogleFonts.inter(fontSize: 12, color: color),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  // ── Emoji Picker ──────────────────────────────────────────

  Widget _buildEmojiPicker() {
    return SizedBox(
      height: 260,
      child: emoji.EmojiPicker(
        onEmojiSelected: (_, e) {
          _contentController
            ..text += e.emoji
            ..selection = TextSelection.fromPosition(
              TextPosition(offset: _contentController.text.length),
            );
        },
        config: emoji.Config(
          height: 260,
          emojiViewConfig: emoji.EmojiViewConfig(
            columns: 8,
            emojiSizeMax: 28,
            backgroundColor: MykywaColors.lightGrey,
          ),
          categoryViewConfig: const emoji.CategoryViewConfig(
            indicatorColor: MykywaColors.primaryYellow,
            iconColorSelected: MykywaColors.primaryYellow,
          ),
          searchViewConfig: emoji.SearchViewConfig(
            hintText: 'Buscar emoji...',
            buttonIconColor: MykywaColors.primaryYellow,
          ),
        ),
      ),
    );
  }

  // ── Recording Indicator ───────────────────────────────────

  Widget _buildRecordingIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ScaleTransition(
                scale: _pulseAnimation,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Grabando...',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade700,
                ),
              ),
              const Spacer(),
              Text(
                _formatDuration(_recordingDuration),
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade700,
                  fontFeatures: [const FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Waveform visualization
          SizedBox(
            height: 40,
            child: CustomPaint(
              size: const Size(double.infinity, 40),
              painter: _WaveformPainter(
                data: _waveformData,
                color: Colors.red.shade400,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: _stopRecording,
                icon: const Icon(Icons.stop, size: 20),
                label: const Text('Detener'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Audio Preview ─────────────────────────────────────────

  Widget _buildAudioPreview() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFF9800).withValues(alpha: 0.08),
            const Color(0xFFFF9800).withValues(alpha: 0.03),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: const Color(0xFFFF9800).withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _playAudioPreview,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFFF9800),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _isPlayingPreview ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nota de voz',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: MykywaColors.darkText,
                  ),
                ),
                Text(
                  _formatDuration(_recordingDuration),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: MykywaColors.greyText,
                  ),
                ),
              ],
            ),
          ),
          // Mini waveform
          SizedBox(
            width: 80,
            height: 30,
            child: CustomPaint(
              painter: _WaveformPainter(
                data: _waveformData,
                color: const Color(0xFFFF9800).withValues(alpha: 0.5),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => setState(() {
              _recordedAudio = null;
              _waveformData = [];
            }),
            child: const Icon(Icons.close, size: 20, color: MykywaColors.greyText),
          ),
        ],
      ),
    );
  }

  // ── PDF Preview ───────────────────────────────────────────

  Widget _buildPdfPreview() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.red.shade400,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.picture_as_pdf, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _pdfFileName ?? 'Documento',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: MykywaColors.darkText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'PDF adjunto',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: MykywaColors.greyText,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => setState(() {
              _selectedPdf = null;
              _pdfFileName = null;
            }),
            child: const Icon(Icons.close, size: 20, color: MykywaColors.greyText),
          ),
        ],
      ),
    );
  }

  // ── Image Preview ─────────────────────────────────────────

  Widget _buildImagePreview() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.file(
            _selectedImage!,
            height: 220,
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
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 18),
            ),
          ),
        ),
      ],
    );
  }

  // ── Hashtag Row ───────────────────────────────────────────

  Widget _buildHashtagRow() {
    return Row(
      children: [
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
                    onDeleted: () =>
                        setState(() => _selectedHashtags.remove(tag)),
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

  // ── Tag Suggestions ───────────────────────────────────────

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
            onTap: () => setState(() => _selectedHashtags.add(tag)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                '#$tag',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: index == 0
                      ? MykywaColors.primaryYellow
                      : MykywaColors.darkText,
                  fontWeight: index == 0 ? FontWeight.w500 : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Toolbar Button ──────────────────────────────────────────

class _ToolbarButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool active;

  const _ToolbarButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: active ? color.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 24, color: color),
      ),
    );
  }
}

// ── Waveform Painter ────────────────────────────────────────

class _WaveformPainter extends CustomPainter {
  final List<double> data;
  final Color color;

  _WaveformPainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final barWidth = size.width / max(data.length, 1);
    final centerY = size.height / 2;

    for (int i = 0; i < data.length; i++) {
      final amplitude = data[i] * (size.height / 2) * 0.9;
      final x = i * barWidth + barWidth / 2;
      canvas.drawLine(
        Offset(x, centerY - amplitude),
        Offset(x, centerY + amplitude),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter old) => true;
}
