import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/repositories/post_repository.dart';
import 'package:mykywa_mobile/features/community/post_card.dart';
import 'package:mykywa_mobile/features/community/create_post_screen.dart';
import 'package:mykywa_mobile/features/notifications/notifications_screen.dart' as mykywa_notifications;
import 'package:mykywa_mobile/theme/mykywa_theme.dart';
import 'package:mykywa_mobile/widgets/hex_avatar.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Agromapp',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        actions: [
          _BadgeIcon(
            icon: Icons.chat_bubble_outline,
            count: 14,
            onPressed: () {},
          ),
          _BadgeIcon(
            icon: Icons.notifications_outlined,
            count: 14,
            onPressed: () {
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const mykywa_notifications.NotificationsScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // ── "What are you thinking?" input ──────────────
          Material(
            color: MykywaColors.white,
            elevation: 0.5,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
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

          // ── Posts Feed ──────────────────────────────────
          Expanded(
            child: StreamBuilder<List<PostModel>>(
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
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: MykywaColors.greyText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final posts = snapshot.data ?? [];
                if (posts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.article_outlined,
                            size: 64, color: Colors.grey.shade400),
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
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: MykywaColors.greyText,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: posts.length,
                  itemBuilder: (context, index) => PostCard(post: posts[index]),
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
}

/// AppBar badge icon with notification count.
class _BadgeIcon extends StatelessWidget {
  final IconData icon;
  final int count;
  final VoidCallback onPressed;

  const _BadgeIcon({
    required this.icon,
    required this.count,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(icon: Icon(icon), onPressed: onPressed),
        if (count > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: MykywaColors.white,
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
