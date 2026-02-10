import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';
import 'package:mykywa_mobile/widgets/hex_avatar.dart';
import 'package:mykywa_mobile/widgets/hashtag_text.dart';
import 'package:timeago/timeago.dart' as timeago;

/// Post Card Widget (matching MYKYWA Muro design)
class PostCard extends StatelessWidget {
  final PostModel post;

  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 1),
      decoration: BoxDecoration(
        color: MykywaColors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Author Header ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 8, 4),
            child: Row(
              children: [
                HexAvatar(
                  size: 42,
                  imageUrl: null, // TODO: fetch author photo from user profile
                  showBorder: true,
                  borderWidth: 1.5,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Usuario', // TODO: fetch author name from user profile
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
                  onPressed: () {},
                ),
              ],
            ),
          ),

          // ── Hashtags ───────────────────────────────────────
          if (post.topicId != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: HashtagText(hashtags: const ['Cultivo', 'Nutricion']),
            ),

          // ── Content ────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
            child: Text(
              post.content,
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.5,
                color: MykywaColors.darkText,
              ),
            ),
          ),

          // ── Image ──────────────────────────────────────────
          if (post.imageUrl != null)
            Container(
              constraints: const BoxConstraints(maxHeight: 300),
              width: double.infinity,
              child: Image.network(
                post.imageUrl!,
                fit: BoxFit.cover,
                loadingBuilder: (_, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 200,
                    color: MykywaColors.lightGrey,
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: MykywaColors.primaryYellow,
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },
                errorBuilder: (_, e, s) => Container(
                  height: 200,
                  color: MykywaColors.lightGrey,
                  child: Center(
                    child: Icon(Icons.broken_image_outlined,
                        size: 48, color: Colors.grey.shade400),
                  ),
                ),
              ),
            ),

          // ── Interaction Row ────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                _InteractionButton(
                  icon: Icons.thumb_up_outlined,
                  activeIcon: Icons.thumb_up,
                  count: post.likes,
                  label: 'Me gusta',
                ),
                const SizedBox(width: 20),
                _InteractionButton(
                  icon: Icons.photo_library_outlined,
                  activeIcon: Icons.photo_library,
                  count: 10,
                  label: 'Fotos',
                ),
                const SizedBox(width: 20),
                _InteractionButton(
                  icon: Icons.chat_bubble_outline,
                  activeIcon: Icons.chat_bubble,
                  count: 6,
                  label: 'Comentar',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A tappable icon + count row for post interactions.
class _InteractionButton extends StatefulWidget {
  final IconData icon;
  final IconData activeIcon;
  final int count;
  final String label;

  const _InteractionButton({
    required this.icon,
    required this.activeIcon,
    required this.count,
    required this.label,
  });

  @override
  State<_InteractionButton> createState() => _InteractionButtonState();
}

class _InteractionButtonState extends State<_InteractionButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late AnimationController _scaleCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnim = Tween(begin: 1.0, end: 0.85).animate(
      CurvedAnimation(parent: _scaleCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    super.dispose();
  }

  void _onTap() async {
    await _scaleCtrl.forward();
    await _scaleCtrl.reverse();
    setState(() => _pressed = !_pressed);
  }

  @override
  Widget build(BuildContext context) {
    final color = _pressed ? MykywaColors.primaryYellow : MykywaColors.greyText;
    return GestureDetector(
      onTap: _onTap,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Row(
          children: [
            Icon(
              _pressed ? widget.activeIcon : widget.icon,
              size: 19,
              color: color,
            ),
            const SizedBox(width: 4),
            Text(
              widget.count.toString(),
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: _pressed ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
