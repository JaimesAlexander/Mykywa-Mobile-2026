import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/repositories/post_repository.dart';
import 'package:mykywa_mobile/features/community/share_post_dialog.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';
import 'package:timeago/timeago.dart' as timeago;

class PostCard extends StatelessWidget {
  final PostModel post;
  final UserModel? author;
  final VoidCallback? onTap;
  final VoidCallback? onCommentTap;

  const PostCard({
    super.key,
    required this.post,
    this.author,
    this.onTap,
    this.onCommentTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 1),
        decoration: BoxDecoration(
          color: MykywaColors.white,
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade200, width: 0.5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAuthorHeader(context),
            if (post.hashtags.isNotEmpty) _buildHashtags(),
            _buildContent(),
            if (post.imageUrl != null) _buildImage(),
            _buildInteractionBar(),
          ],
        ),
      ),
    );
  }

  // ── Author Header ──────────────────────────────────────────

  Widget _buildAuthorHeader(BuildContext context) {
    final name = author?.displayName ?? 'Usuario';
    final photoUrl = author?.photoURL;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 8, 4),
      child: Row(
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: MykywaColors.lightGrey,
            backgroundImage:
                photoUrl != null && photoUrl.isNotEmpty
                    ? CachedNetworkImageProvider(photoUrl)
                    : null,
            child: photoUrl == null || photoUrl.isEmpty
                ? const Icon(Icons.person, size: 22, color: MykywaColors.greyText)
                : null,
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

  // ── Hashtags ───────────────────────────────────────────────

  Widget _buildHashtags() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: post.hashtags.map((tag) {
          final display = tag.startsWith('#') ? tag : '#$tag';
          return Text(
            display,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: MykywaColors.primaryYellow,
              fontWeight: FontWeight.w500,
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Content ────────────────────────────────────────────────

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: Text(
        post.content,
        style: GoogleFonts.inter(
          fontSize: 14,
          height: 1.5,
          color: MykywaColors.darkText,
        ),
      ),
    );
  }

  // ── Image ──────────────────────────────────────────────────

  Widget _buildImage() {
    return Container(
      constraints: const BoxConstraints(maxHeight: 300),
      width: double.infinity,
      child: CachedNetworkImage(
        imageUrl: post.imageUrl!,
        fit: BoxFit.cover,
        placeholder: (ctx, p) => Shimmer.fromColors(
          baseColor: Colors.grey.shade200,
          highlightColor: Colors.grey.shade50,
          child: Container(height: 200, color: Colors.white),
        ),
        errorWidget: (ctx, p, err) => Container(
          height: 200,
          color: MykywaColors.lightGrey,
          child: Center(
            child: Icon(Icons.broken_image_outlined,
                size: 48, color: Colors.grey.shade400),
          ),
        ),
      ),
    );
  }

  // ── Interaction Bar ────────────────────────────────────────

  Widget _buildInteractionBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          _LikeButton(postId: post.id, count: post.likes),
          const SizedBox(width: 24),
          _ActionButton(
            icon: Icons.chat_bubble_outline,
            count: post.commentCount,
            onTap: onCommentTap,
          ),
          const SizedBox(width: 24),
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

  // ── Three-dot menu ─────────────────────────────────────────

  void _showPostMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40, height: 4,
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
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ── Like Button (stateful, reads Firestore) ─────────────────

class _LikeButton extends StatelessWidget {
  final String postId;
  final int count;

  const _LikeButton({required this.postId, required this.count});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: PostRepository().hasLiked(postId),
      builder: (context, snap) {
        final liked = snap.data ?? false;
        return _AnimatedAction(
          icon: liked ? Icons.thumb_up : Icons.thumb_up_outlined,
          color: liked ? MykywaColors.primaryYellow : MykywaColors.greyText,
          count: count,
          onTap: () => PostRepository().toggleLike(postId),
        );
      },
    );
  }
}

// ── Static Action Button ─────────────────────────────────────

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

// ── Animated Action (shared bounce animation) ────────────────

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
