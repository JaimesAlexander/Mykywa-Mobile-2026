import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/features/community/share_post_dialog.dart';
import 'package:mykywa_mobile/features/community/reaction_tray.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';
import 'package:timeago/timeago.dart' as timeago;

class PostCard extends StatelessWidget {
  final PostModel post;
  final UserModel? author;
  final VoidCallback? onTap;
  final VoidCallback? onCommentTap;
  final VoidCallback? onDelete;

  const PostCard({
    super.key,
    required this.post,
    this.author,
    this.onTap,
    this.onCommentTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        decoration: BoxDecoration(
          color: MykywaColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAuthorHeader(context),
            if (post.hashtags.isNotEmpty) _buildHashtags(),
            _buildContent(),
            if (post.imageUrl != null) _buildImage(),
            if (post.audioUrl != null) AudioPlayerBlock(url: post.audioUrl!),
            if (post.pdfUrl != null)
              PdfBlock(url: post.pdfUrl!, name: post.pdfName),
            const Divider(height: 1, indent: 14, endIndent: 14),
            _buildInteractionBar(context),
          ],
        ),
      ),
    );
  }

  // ── Author Header ─────────────────────────────────────────

  Widget _buildAuthorHeader(BuildContext context) {
    final name = author?.displayName ?? 'Usuario';
    final photoUrl = author?.photoURL;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 8, 4),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: MykywaColors.primaryYellow.withValues(alpha: 0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 22,
              backgroundColor: MykywaColors.lightGrey,
              backgroundImage: photoUrl != null && photoUrl.isNotEmpty
                  ? CachedNetworkImageProvider(photoUrl)
                  : null,
              child: photoUrl == null || photoUrl.isEmpty
                  ? const Icon(Icons.person,
                      size: 22, color: MykywaColors.greyText)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: MykywaColors.darkText,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  timeago.format(post.createdAt, locale: 'es'),
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: MykywaColors.greyText,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_horiz, size: 20),
            color: MykywaColors.greyText,
            splashRadius: 20,
            onPressed: () => _showPostMenu(context),
          ),
        ],
      ),
    );
  }

  // ── Hashtags ──────────────────────────────────────────────

  Widget _buildHashtags() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: post.hashtags.map((tag) {
          final display = tag.startsWith('#') ? tag : '#$tag';
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: MykywaColors.primaryYellow.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              display,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: MykywaColors.primaryYellow,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Content ───────────────────────────────────────────────

  Widget _buildContent() {
    if (post.content.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: Text(
        post.content,
        style: GoogleFonts.inter(
          fontSize: 14.5,
          height: 1.55,
          color: MykywaColors.darkText,
          letterSpacing: 0.1,
        ),
      ),
    );
  }

  // ── Image ─────────────────────────────────────────────────

  Widget _buildImage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(maxHeight: 300),
          width: double.infinity,
          child: CachedNetworkImage(
            imageUrl: post.imageUrl!,
            fit: BoxFit.cover,
            placeholder: (_, _) => Shimmer.fromColors(
              baseColor: Colors.grey.shade200,
              highlightColor: Colors.grey.shade50,
              child: Container(height: 200, color: Colors.white),
            ),
            errorWidget: (_, _, _) => Container(
              height: 200,
              color: MykywaColors.lightGrey,
              child: Center(
                child: Icon(Icons.broken_image_outlined,
                    size: 48, color: Colors.grey.shade400),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Interaction Bar ───────────────────────────────────────

  Widget _buildInteractionBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          ReactionButton(postId: post.id, reactions: post.reactions),
          const SizedBox(width: 16),
          _ActionButton(
            icon: Icons.chat_bubble_outline,
            count: post.commentCount,
            onTap: onCommentTap,
          ),
          const SizedBox(width: 16),
          Builder(builder: (ctx) {
            return _ActionButton(
              icon: Icons.repeat,
              count: post.shareCount,
              onTap: () => showSharePostDialog(ctx, post: post, author: author),
            );
          }),
        ],
      ),
    );
  }

  // ── Three-dot menu ────────────────────────────────────────

  void _showPostMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.bookmark_border),
            title: const Text('Guardar'),
            onTap: () => Navigator.pop(ctx),
          ),
          ListTile(
            leading: const Icon(Icons.link),
            title: const Text('Copiar enlace'),
            onTap: () => Navigator.pop(ctx),
          ),
          ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: const Text('Reportar'),
            onTap: () => Navigator.pop(ctx),
          ),
          if (onDelete != null)
            ListTile(
              leading: Icon(Icons.delete_outline, color: Colors.red.shade400),
              title: Text('Eliminar',
                  style: TextStyle(color: Colors.red.shade400)),
              onTap: () {
                Navigator.pop(ctx);
                onDelete!();
              },
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ── Inline Audio Player ─────────────────────────────────────

class AudioPlayerBlock extends StatefulWidget {
  final String url;
  const AudioPlayerBlock({super.key, required this.url});

  @override
  State<AudioPlayerBlock> createState() => _AudioPlayerBlockState();
}

class _AudioPlayerBlockState extends State<AudioPlayerBlock> {
  final _player = AudioPlayer();
  bool _playing = false;
  Duration _position = Duration.zero;
  Duration _duration = const Duration(seconds: 1);

  @override
  void initState() {
    super.initState();
    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _player.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _playing = false;
          _position = Duration.zero;
        });
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  void _toggle() async {
    if (_playing) {
      await _player.pause();
    } else {
      if (_position == Duration.zero) {
        await _player.play(UrlSource(widget.url));
      } else {
        await _player.resume();
      }
    }
    setState(() => _playing = !_playing);
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final progress = _duration.inMilliseconds > 0
        ? _position.inMilliseconds / _duration.inMilliseconds
        : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFFFF9800).withValues(alpha: 0.08),
              const Color(0xFFFF9800).withValues(alpha: 0.02),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: const Color(0xFFFF9800).withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: _toggle,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF9800),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _playing ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      color: const Color(0xFFFF9800),
                      backgroundColor:
                          const Color(0xFFFF9800).withValues(alpha: 0.15),
                      minHeight: 4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_fmt(_position),
                          style: GoogleFonts.inter(
                              fontSize: 11, color: MykywaColors.greyText)),
                      Text(_fmt(_duration),
                          style: GoogleFonts.inter(
                              fontSize: 11, color: MykywaColors.greyText)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── PDF Block ───────────────────────────────────────────────

class PdfBlock extends StatelessWidget {
  final String url;
  final String? name;
  const PdfBlock({super.key, required this.url, this.name});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.red.shade400,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.picture_as_pdf,
                  color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name ?? 'Documento PDF',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: MykywaColors.darkText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Toca para abrir',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: MykywaColors.greyText,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.open_in_new, size: 18, color: Colors.red.shade400),
          ],
        ),
      ),
    );
  }
}

// ── Static Action Button ────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final int count;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.count,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _AnimatedAction(
      icon: icon,
      color: MykywaColors.greyText,
      count: count,
      onTap: onTap,
    );
  }
}

// ── Animated Action (shared bounce) ─────────────────────────

class _AnimatedAction extends StatefulWidget {
  final IconData icon;
  final Color color;
  final int count;
  final VoidCallback? onTap;

  const _AnimatedAction({
    required this.icon,
    required this.color,
    required this.count,
    this.onTap,
  });

  @override
  State<_AnimatedAction> createState() => _AnimatedActionState();
}

class _AnimatedActionState extends State<_AnimatedAction>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scale = Tween(begin: 1.0, end: 0.8).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _handleTap() async {
    if (widget.onTap == null) return;
    await _ctrl.forward();
    await _ctrl.reverse();
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: ScaleTransition(
        scale: _scale,
        child: Row(
          children: [
            Icon(widget.icon, size: 19, color: widget.color),
            const SizedBox(width: 4),
            Text(
              _formatCount(widget.count),
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: widget.color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCount(int n) {
    if (n <= 0) return '';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}
