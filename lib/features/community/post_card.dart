import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';
import 'package:mykywa_mobile/widgets/hashtag_text.dart';
import 'package:timeago/timeago.dart' as timeago;

/// Post Card Widget (matching MYKYWA Muro design)
class PostCard extends StatelessWidget {
  final PostModel post;

  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 1),
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author Header
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: MykywaColors.lightGrey,
                  child: const Icon(Icons.person, color: Colors.grey),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Usuario', // TODO: Fetch author name
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        timeago.format(post.createdAt, locale: 'es'),
                        style: GoogleFonts.inter(fontSize: 12, color: MykywaColors.greyText),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_horiz, color: MykywaColors.greyText),
                  onPressed: () {},
                ),
              ],
            ),
          ),

          // Hashtags (Topic)
          if (post.topicId != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: HashtagText(hashtags: ['Cultivo', 'Nutricion']),
            ),

          // Content
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              post.content,
              style: GoogleFonts.inter(fontSize: 14, height: 1.5),
            ),
          ),

          // Image
          if (post.imageUrl != null)
            Container(
              constraints: const BoxConstraints(maxHeight: 300),
              width: double.infinity,
              child: Image.network(
                post.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 200,
                  color: MykywaColors.lightGrey,
                  child: const Icon(Icons.broken_image, size: 50),
                ),
              ),
            ),

          // Interaction Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                _InteractionButton(icon: Icons.thumb_up_outlined, count: post.likes),
                const SizedBox(width: 24),
                _InteractionButton(icon: Icons.photo_library_outlined, count: 10),
                const SizedBox(width: 24),
                _InteractionButton(icon: Icons.chat_bubble_outline, count: 6),
              ],
            ),
          ),

          const Divider(height: 1),
        ],
      ),
    );
  }
}

class _InteractionButton extends StatelessWidget {
  final IconData icon;
  final int count;

  const _InteractionButton({required this.icon, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: MykywaColors.greyText),
        const SizedBox(width: 4),
        Text(
          count.toString(),
          style: GoogleFonts.inter(fontSize: 12, color: MykywaColors.greyText),
        ),
      ],
    );
  }
}
