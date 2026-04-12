import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/models/comment_model.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/repositories/post_repository.dart';
import 'package:mykywa_mobile/repositories/comment_repository.dart';
import 'package:mykywa_mobile/services/auth_service.dart';
import 'package:mykywa_mobile/services/user_cache_service.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';
import 'package:timeago/timeago.dart' as timeago;

/// Full-screen post view with all comments below.
class PostDetailScreen extends StatefulWidget {
  final PostModel post;
  final UserModel? author;

  const PostDetailScreen({super.key, required this.post, this.author});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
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
    final author = widget.author;
    final post = widget.post;
    final photoUrl = author?.photoURL;

    return Scaffold(
      backgroundColor: MykywaColors.white,
      appBar: AppBar(
        backgroundColor: MykywaColors.primaryYellow,
        foregroundColor: Colors.white,
        title: Text('Publicación',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              children: [
                // ── Post content ─────────────────────────────
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Author
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: MykywaColors.lightGrey,
                            backgroundImage:
                                photoUrl != null && photoUrl.isNotEmpty
                                    ? CachedNetworkImageProvider(photoUrl)
                                    : null,
                            child: photoUrl == null || photoUrl.isEmpty
                                ? const Icon(Icons.person,
                                    size: 24, color: MykywaColors.greyText)
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  author?.displayName ?? 'Usuario',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                    color: MykywaColors.darkText,
                                  ),
                                ),
                                Text(
                                  timeago.format(post.createdAt, locale: 'es'),
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: MykywaColors.greyText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // Hashtags
                      if (post.hashtags.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 6,
                          children: post.hashtags.map((tag) {
                            final display =
                                tag.startsWith('#') ? tag : '#$tag';
                            return Text(
                              display,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: MykywaColors.primaryYellow,
                                fontWeight: FontWeight.w500,
                              ),
                            );
                          }).toList(),
                        ),
                      ],

                      // Content
                      const SizedBox(height: 12),
                      Text(
                        post.content,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          height: 1.6,
                          color: MykywaColors.darkText,
                        ),
                      ),

                      // Image
                      if (post.imageUrl != null) ...[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: CachedNetworkImage(
                            imageUrl: post.imageUrl!,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorWidget: (ctx, url, err) => Container(
                              height: 200,
                              color: MykywaColors.lightGrey,
                              child: const Center(
                                child: Icon(Icons.broken_image_outlined,
                                    size: 48, color: MykywaColors.greyText),
                              ),
                            ),
                          ),
                        ),
                      ],

                      // Stats row
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _LikeButton(
                              postId: post.id, count: post.likes),
                          const SizedBox(width: 24),
                          Icon(Icons.chat_bubble_outline,
                              size: 18, color: MykywaColors.greyText),
                          const SizedBox(width: 4),
                          Text(
                            '${post.commentCount}',
                            style: GoogleFonts.inter(
                                fontSize: 13, color: MykywaColors.greyText),
                          ),
                          const SizedBox(width: 24),
                          Icon(Icons.repeat,
                              size: 18, color: MykywaColors.greyText),
                          const SizedBox(width: 4),
                          Text(
                            '${post.shareCount}',
                            style: GoogleFonts.inter(
                                fontSize: 13, color: MykywaColors.greyText),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1),

                // ── Comments section ─────────────────────────
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Text(
                    'Comentarios',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: MykywaColors.darkText,
                    ),
                  ),
                ),

                StreamBuilder<List<CommentModel>>(
                  stream:
                      _commentRepo.getCommentsForPost(widget.post.id),
                  builder: (context, snap) {
                    final comments = snap.data ?? [];
                    if (comments.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(32),
                        child: Center(
                          child: Text(
                            'No hay comentarios aún',
                            style: GoogleFonts.inter(
                                color: MykywaColors.greyText, fontSize: 14),
                          ),
                        ),
                      );
                    }

                    final authorIds =
                        comments.map((c) => c.authorId).toSet().toList();
                    return FutureBuilder(
                      future: _userCache.fetchUsers(authorIds),
                      builder: (context, _) {
                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: comments.length,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 24),
                          itemBuilder: (context, index) {
                            final comment = comments[index];
                            final cAuthor =
                                _userCache.get(comment.authorId);
                            return _CommentRow(
                                comment: comment, author: cAuthor);
                          },
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 80),
              ],
            ),
          ),

          // ── Input bar ──────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(
                16, 8, 8, 8 + MediaQuery.of(context).viewInsets.bottom),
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
                          color: MykywaColors.greyText, fontSize: 14),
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

// ── Like Button ──────────────────────────────────────────────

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
        return GestureDetector(
          onTap: () => PostRepository().toggleLike(postId),
          child: Row(
            children: [
              Icon(
                liked ? Icons.thumb_up : Icons.thumb_up_outlined,
                size: 18,
                color:
                    liked ? MykywaColors.primaryYellow : MykywaColors.greyText,
              ),
              const SizedBox(width: 4),
              Text(
                count > 0 ? '$count' : '',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: liked
                      ? MykywaColors.primaryYellow
                      : MykywaColors.greyText,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Comment Row ──────────────────────────────────────────────

class _CommentRow extends StatelessWidget {
  final CommentModel comment;
  final UserModel? author;

  const _CommentRow({required this.comment, this.author});

  @override
  Widget build(BuildContext context) {
    final name = author?.displayName ?? 'Usuario';
    final photoUrl = author?.photoURL;

    return Row(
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
                        fontSize: 11, color: MykywaColors.greyText),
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
    );
  }
}
