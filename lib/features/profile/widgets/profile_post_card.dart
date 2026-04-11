import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

/// Post card matching the profile feed design:
/// avatar + name + time, content with yellow hashtags, optional image.
class ProfilePostCard extends StatelessWidget {
  final PostModel post;
  final UserModel? author;

  const ProfilePostCard({super.key, required this.post, this.author});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author row
          Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 20,
                backgroundColor: MykywaColors.lightGrey,
                backgroundImage: author?.photoURL != null && author!.photoURL!.isNotEmpty
                    ? CachedNetworkImageProvider(author!.photoURL!)
                    : null,
                child: author?.photoURL == null || author!.photoURL!.isEmpty
                    ? const Icon(Icons.person, size: 20, color: MykywaColors.greyText)
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      author?.displayName ?? 'Usuario',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: MykywaColors.darkText,
                      ),
                    ),
                    Text(
                      _timeAgo(post.createdAt),
                      style: GoogleFonts.inter(fontSize: 11, color: MykywaColors.greyText),
                    ),
                  ],
                ),
              ),
              Icon(Icons.more_horiz, color: MykywaColors.greyText, size: 20),
            ],
          ),
          const SizedBox(height: 10),

          // Post content with yellow hashtags
          _buildRichContent(post.content),

          // Image
          if (post.imageUrl != null && post.imageUrl!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: post.imageUrl!,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 200,
                    color: MykywaColors.lightGrey,
                  ),
                  errorWidget: (context, err, trace) => Container(
                    height: 200,
                    color: MykywaColors.lightGrey,
                    child: const Icon(Icons.image, color: MykywaColors.greyText),
                  ),
                ),
              ),
            ),

          const SizedBox(height: 10),

          // Action row (like, comment, share)
          Row(
            children: [
              _ActionIcon(icon: Icons.favorite_border, label: post.likes > 0 ? '${post.likes}' : ''),
              const SizedBox(width: 20),
              const _ActionIcon(icon: Icons.chat_bubble_outline, label: ''),
              const SizedBox(width: 20),
              const _ActionIcon(icon: Icons.share_outlined, label: ''),
            ],
          ),

          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Divider(height: 1),
          ),
        ],
      ),
    );
  }

  /// Renders text with hashtags highlighted in yellow.
  Widget _buildRichContent(String text) {
    final spans = <TextSpan>[];
    final regex = RegExp(r'(#\w+)');
    int lastEnd = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
      }
      spans.add(TextSpan(
        text: match.group(0),
        style: GoogleFonts.inter(
          color: MykywaColors.primaryYellow,
          fontWeight: FontWeight.w600,
        ),
      ));
      lastEnd = match.end;
    }
    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }

    return RichText(
      text: TextSpan(
        style: GoogleFonts.inter(
          fontSize: 14,
          color: MykywaColors.darkText,
          height: 1.5,
        ),
        children: spans,
      ),
    );
  }

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Ahora';
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} minutos';
    if (diff.inHours < 24) return 'Hace ${diff.inHours} horas';
    if (diff.inDays < 7) return 'Hace ${diff.inDays} días';
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ActionIcon({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: MykywaColors.greyText),
        if (label.isNotEmpty) ...[
          const SizedBox(width: 4),
          Text(label, style: GoogleFonts.inter(fontSize: 12, color: MykywaColors.greyText)),
        ],
      ],
    );
  }
}
