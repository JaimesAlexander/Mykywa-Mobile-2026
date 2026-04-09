import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

/// A single stat item (icon + value + label) in yellow Mykywa style.
class ProfileStatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final VoidCallback? onTap;

  const ProfileStatItem({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: MykywaColors.primaryYellow, size: 26),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: MykywaColors.darkText,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: MykywaColors.greyText,
            ),
          ),
        ],
      ),
    );
  }
}

/// Row of profile stats (e.g. Seguido, Amigos, Enviar Mensaje).
class ProfileStatsRow extends StatelessWidget {
  final List<ProfileStatItem> items;

  const ProfileStatsRow({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 32),
          items[i],
        ],
      ],
    );
  }
}

/// Formats a count into a compact string (1300 -> "1.3 K").
String formatCount(int count) {
  if (count >= 1000000) {
    return '${(count / 1000000).toStringAsFixed(1)} M';
  } else if (count >= 1000) {
    return '${(count / 1000).toStringAsFixed(1)} K';
  }
  return count.toString();
}
