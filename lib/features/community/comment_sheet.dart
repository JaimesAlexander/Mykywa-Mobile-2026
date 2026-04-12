import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/models/comment_model.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/repositories/comment_repository.dart';
import 'package:mykywa_mobile/repositories/post_repository.dart';
import 'package:mykywa_mobile/services/auth_service.dart';
import 'package:mykywa_mobile/services/user_cache_service.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';
import 'package:timeago/timeago.dart' as timeago;

class CommentSheet extends StatefulWidget {
  final PostModel post;

  const CommentSheet({super.key, required this.post});

  @override
  State<CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<CommentSheet> {
  final _controller = TextEditingController();
  final _commentRepo = CommentRepository();
  final _postRepo = PostRepository();
  final _userCache = UserCacheService();
  bool _sending = false;

  Future<void> _sendComment() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final user = AuthService().currentUser;
    if (user == null) return;

    setState(() => _sending = true);

    try {
      final comment = CommentModel(
        id: '',
        postId: widget.post.id,
        authorId: user.uid,
        content: text,
        createdAt: DateTime.now(),
      );
      await _commentRepo.addComment(comment);
      await _postRepo.incrementCommentCount(widget.post.id);
      _controller.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Stats header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.thumb_up, size: 16, color: MykywaColors.primaryYellow),
                const SizedBox(width: 4),
                Text(
                  '${widget.post.likes} me gusta',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: MykywaColors.primaryYellow,
                  ),
                ),
                const Spacer(),
                Icon(Icons.chat_bubble_outline, size: 16, color: MykywaColors.greyText),
                const SizedBox(width: 4),
                Text(
                  '${widget.post.commentCount} comentarios',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: MykywaColors.greyText,
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Comment list
          Expanded(
            child: StreamBuilder<List<CommentModel>>(
              stream: _commentRepo.getCommentsForPost(widget.post.id),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: MykywaColors.primaryYellow,
                      strokeWidth: 2,
                    ),
                  );
                }

                final comments = snap.data ?? [];

                if (comments.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline,
                            size: 48, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text(
                          'Sé el primero en comentar',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: MykywaColors.greyText,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Batch fetch comment authors
                final authorIds =
                    comments.map((c) => c.authorId).toSet().toList();
                return FutureBuilder(
                  future: _userCache.fetchUsers(authorIds),
                  builder: (context, _) {
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      itemCount: comments.length,
                      itemBuilder: (context, index) {
                        final comment = comments[index];
                        final commentAuthor =
                            _userCache.get(comment.authorId);
                        return _CommentTile(
                          comment: comment,
                          author: commentAuthor,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),

          // Input bar
          Container(
            padding: EdgeInsets.fromLTRB(16, 8, 8, 8 + bottomInset),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: GoogleFonts.inter(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Escribe un comentario...',
                      hintStyle: GoogleFonts.inter(
                        color: MykywaColors.greyText,
                        fontSize: 14,
                      ),
                      filled: true,
                      fillColor: MykywaColors.lightGrey,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendComment(),
                  ),
                ),
                const SizedBox(width: 8),
                _sending
                    ? const SizedBox(
                        width: 36,
                        height: 36,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: MykywaColors.primaryYellow,
                        ),
                      )
                    : IconButton(
                        icon: const Icon(Icons.send_rounded),
                        color: MykywaColors.primaryYellow,
                        onPressed: _sendComment,
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Single comment tile ──────────────────────────────────────

class _CommentTile extends StatelessWidget {
  final CommentModel comment;
  final UserModel? author;

  const _CommentTile({required this.comment, this.author});

  @override
  Widget build(BuildContext context) {
    final name = author?.displayName ?? 'Usuario';
    final photoUrl = author?.photoURL;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: MykywaColors.lightGrey,
            backgroundImage: photoUrl != null && photoUrl.isNotEmpty
                ? CachedNetworkImageProvider(photoUrl)
                : null,
            child: photoUrl == null || photoUrl.isEmpty
                ? const Icon(Icons.person, size: 18, color: MykywaColors.greyText)
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: MykywaColors.darkText,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      timeago.format(comment.createdAt, locale: 'es'),
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: MykywaColors.greyText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  comment.content,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: MykywaColors.darkText,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
