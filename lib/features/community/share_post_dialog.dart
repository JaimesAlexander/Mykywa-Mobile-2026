import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mykywa_mobile/models/post_model.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/repositories/post_repository.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

/// Shows the share dialog with platform-specific sharing + in-app repost.
Future<void> showSharePostDialog(
  BuildContext context, {
  required PostModel post,
  UserModel? author,
}) async {
  final controller = TextEditingController();
  final shareText =
      '${post.content}\n\n— ${author?.displayName ?? 'Usuario'} en Agromapp';

  final result = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return Container(
        padding: EdgeInsets.fromLTRB(
            16, 16, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Text(
              'Compartir publicación',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: MykywaColors.darkText,
              ),
            ),
            const SizedBox(height: 16),

            // ── Platform share icons ──────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ShareIcon(
                  icon: Icons.message,
                  label: 'WhatsApp',
                  color: const Color(0xFF25D366),
                  onTap: () => Navigator.pop(ctx, 'whatsapp'),
                ),
                _ShareIcon(
                  iconWidget: Text('𝕏',
                      style: GoogleFonts.inter(
                          fontSize: 22, fontWeight: FontWeight.w900)),
                  label: 'X',
                  color: Colors.black,
                  onTap: () => Navigator.pop(ctx, 'twitter'),
                ),
                _ShareIcon(
                  icon: Icons.send,
                  label: 'Telegram',
                  color: const Color(0xFF0088CC),
                  onTap: () => Navigator.pop(ctx, 'telegram'),
                ),
                _ShareIcon(
                  icon: Icons.link,
                  label: 'Copiar',
                  color: MykywaColors.greyText,
                  onTap: () => Navigator.pop(ctx, 'copy'),
                ),
                _ShareIcon(
                  icon: Icons.more_horiz,
                  label: 'Más',
                  color: MykywaColors.primaryYellow,
                  onTap: () => Navigator.pop(ctx, 'native'),
                ),
              ],
            ),

            const SizedBox(height: 20),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // ── In-app repost ─────────────────────────────
            Text(
              'Repost en tu muro',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: MykywaColors.darkText,
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: controller,
              maxLines: 2,
              style: GoogleFonts.inter(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Agrega un comentario... (opcional)',
                hintStyle: GoogleFonts.inter(
                  color: MykywaColors.greyText,
                  fontSize: 14,
                ),
                filled: true,
                fillColor: MykywaColors.lightGrey,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Original post preview
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.repeat,
                          size: 14, color: MykywaColors.greyText),
                      const SizedBox(width: 6),
                      Text(
                        author?.displayName ?? 'Usuario',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: MykywaColors.darkText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    post.content,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: MykywaColors.greyText,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx, 'repost'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: MykywaColors.primaryYellow,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: Text('Compartir en mi muro',
                    style: GoogleFonts.poppins(
                        fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );

  if (result == null) {
    controller.dispose();
    return;
  }

  switch (result) {
    case 'whatsapp':
      final encoded = Uri.encodeComponent(shareText);
      final url = Uri.parse('https://wa.me/?text=$encoded');
      if (await canLaunchUrl(url)) await launchUrl(url);
      break;
    case 'twitter':
      final encoded = Uri.encodeComponent(shareText);
      final url = Uri.parse('https://x.com/intent/tweet?text=$encoded');
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
      break;
    case 'telegram':
      final encoded = Uri.encodeComponent(shareText);
      final url = Uri.parse('https://t.me/share/url?text=$encoded');
      if (await canLaunchUrl(url)) await launchUrl(url);
      break;
    case 'copy':
      await Clipboard.setData(ClipboardData(text: shareText));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enlace copiado al portapapeles'),
            backgroundColor: Colors.green,
          ),
        );
      }
      break;
    case 'native':
      await Share.share(shareText);
      break;
    case 'repost':
      try {
        await PostRepository().sharePost(post.id, controller.text.trim());
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Publicación compartida en tu muro'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      }
      break;
  }

  controller.dispose();
}

// ── Share Icon Button ───────────────────────────────────────

class _ShareIcon extends StatelessWidget {
  final IconData? icon;
  final Widget? iconWidget;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ShareIcon({
    this.icon,
    this.iconWidget,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: iconWidget ?? Icon(icon, color: color, size: 24),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: MykywaColors.greyText,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
