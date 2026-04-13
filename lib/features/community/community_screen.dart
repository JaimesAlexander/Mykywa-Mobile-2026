import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/repositories/post_repository.dart';
import 'package:mykywa_mobile/services/user_cache_service.dart';
import 'package:mykywa_mobile/features/community/post_card.dart';
import 'package:mykywa_mobile/features/community/create_post_screen.dart';
import 'package:mykywa_mobile/features/community/comment_sheet.dart';
import 'package:mykywa_mobile/features/community/post_detail_screen.dart';
import 'package:mykywa_mobile/services/auth_service.dart';
import 'package:mykywa_mobile/features/notifications/notifications_screen.dart'
    as mykywa_notifications;
import 'package:mykywa_mobile/theme/mykywa_theme.dart';
import 'package:mykywa_mobile/widgets/hex_avatar.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  Key _streamKey = UniqueKey();
  final _userCache = UserCacheService();

  void _retry() => setState(() => _streamKey = UniqueKey());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MykywaColors.white,
      body: Column(
        children: [
          _MuroHeader(),

          // "What are you thinking?" input
          Material(
            color: MykywaColors.white,
            elevation: 0.5,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  const HexAvatar(size: 38),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const CreatePostScreen()),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: MykywaColors.lightGrey,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 0.5,
                          ),
                        ),
                        child: Text(
                          '¿Que estás pensando?',
                          style: GoogleFonts.inter(
                            color: MykywaColors.greyText,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Posts Feed
          Expanded(
            child: StreamBuilder<List<PostModel>>(
              key: _streamKey,
              stream: PostRepository().getGlobalFeed(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: MykywaColors.primaryYellow,
                      strokeWidth: 2.5,
                    ),
                  );
                }
                if (snapshot.hasError) {
                  debugPrint('CommunityScreen error: ${snapshot.error}');
                  return _buildErrorState();
                }

                final posts = snapshot.data ?? [];
                if (posts.isEmpty) return _buildEmptyState();

                // Batch-fetch authors for all visible posts
                final authorIds =
                    posts.map((p) => p.authorId).toSet().toList();
                return FutureBuilder(
                  future: _userCache.fetchUsers(authorIds),
                  builder: (context, _) {
                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: posts.length,
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        final author = _userCache.get(post.authorId);
                        final isOwner = post.authorId ==
                            AuthService().currentUser?.uid;
                        return PostCard(
                          post: post,
                          author: author,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  PostDetailScreen(post: post, author: author),
                            ),
                          ),
                          onCommentTap: () => _openComments(post),
                          onDelete: isOwner
                              ? () => _confirmDelete(post)
                              : null,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreatePostScreen()),
        ),
        backgroundColor: MykywaColors.primaryYellow,
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  void _confirmDelete(PostModel post) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Eliminar publicación',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: const Text('¿Estás seguro? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancelar',
                style: TextStyle(color: MykywaColors.greyText)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await PostRepository().deletePost(post.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Publicación eliminada'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Error: $e'),
                        backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: Text('Eliminar',
                style: TextStyle(color: Colors.red.shade400)),
          ),
        ],
      ),
    );
  }

  void _openComments(PostModel post) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CommentSheet(post: post),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined,
                size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No se pudo cargar el feed',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: MykywaColors.greyText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Intenta de nuevo más tarde',
              style:
                  GoogleFonts.inter(fontSize: 13, color: MykywaColors.greyText),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _retry,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.article_outlined, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No hay publicaciones aún',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: MykywaColors.greyText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '¡Sé el primero en compartir algo!',
            style:
                GoogleFonts.inter(fontSize: 13, color: MykywaColors.greyText),
          ),
        ],
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────

class _MuroHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Container(
      padding: EdgeInsets.only(top: topPadding),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF5C51B), Color(0xFFFFD54F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Color(0x30000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 12, 16),
        child: Row(
          children: [
            Text(
              'Agromapp',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            _HeaderBadgeIcon(
              icon: Icons.chat_bubble_outline,
              count: 0,
              onPressed: () {},
            ),
            const SizedBox(width: 4),
            _HeaderBadgeIcon(
              icon: Icons.notifications_outlined,
              count: 0,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          const mykywa_notifications.NotificationsScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderBadgeIcon extends StatelessWidget {
  final IconData icon;
  final int count;
  final VoidCallback onPressed;

  const _HeaderBadgeIcon({
    required this.icon,
    required this.count,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(icon, color: Colors.white),
          onPressed: onPressed,
        ),
        if (count > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Text(
                count > 99 ? '99+' : count.toString(),
                style: GoogleFonts.inter(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: MykywaColors.primaryYellow,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
