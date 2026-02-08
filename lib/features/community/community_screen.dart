import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/repositories/post_repository.dart';
import 'package:mykywa_mobile/features/community/post_card.dart';
import 'package:mykywa_mobile/features/community/create_post_screen.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Agromapp', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        actions: [
          Stack(
            children: [
              IconButton(icon: const Icon(Icons.chat_bubble_outline), onPressed: () {}),
              Positioned(
                right: 8, top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Text('14', style: GoogleFonts.inter(fontSize: 10, color: MykywaColors.primaryYellow)),
                ),
              ),
            ],
          ),
          Stack(
            children: [
              IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () {}),
              Positioned(
                right: 8, top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Text('14', style: GoogleFonts.inter(fontSize: 10, color: MykywaColors.primaryYellow)),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // "What are you thinking?" input
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: MykywaColors.white,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: MykywaColors.lightGrey,
                  child: const Icon(Icons.person, size: 18, color: Colors.grey),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreatePostScreen())),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: MykywaColors.lightGrey),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Text(
                        '¿Que estás pensando?',
                        style: GoogleFonts.inter(color: MykywaColors.greyText),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Posts Feed
          Expanded(
            child: StreamBuilder<List<PostModel>>(
              stream: PostRepository().getGlobalFeed(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: MykywaColors.primaryYellow));
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final posts = snapshot.data ?? [];
                if (posts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.article_outlined, size: 64, color: MykywaColors.greyText),
                        const SizedBox(height: 16),
                        Text('No hay publicaciones aún', style: GoogleFonts.inter(color: MykywaColors.greyText)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: posts.length,
                  itemBuilder: (context, index) => PostCard(post: posts[index]),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreatePostScreen())),
        backgroundColor: MykywaColors.primaryYellow,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
