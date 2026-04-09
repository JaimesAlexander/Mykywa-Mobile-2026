import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

enum ProfileButtonVariant { primary, secondary, outline }

/// Reusable action button for profile screens.
/// Primary = Follow (yellow filled), Secondary = Edit Profile (grey outline),
/// Outline = bordered style.
class ProfileActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final ProfileButtonVariant variant;
  final VoidCallback? onPressed;
  final bool isLoading;

  const ProfileActionButton({
    super.key,
    required this.label,
    this.icon,
    this.variant = ProfileButtonVariant.primary,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isPrimary = variant == ProfileButtonVariant.primary;
    final isOutline = variant == ProfileButtonVariant.outline;

    final bgColor = isPrimary
        ? MykywaColors.primaryYellow
        : isOutline
            ? Colors.transparent
            : MykywaColors.lightGrey;
    final fgColor = isPrimary
        ? Colors.white
        : MykywaColors.darkText;
    final borderColor = isOutline
        ? MykywaColors.greyText.withValues(alpha: 0.3)
        : Colors.transparent;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: isLoading ? null : onPressed,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
          ),
          child: isLoading
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: fgColor,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 18, color: fgColor),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      label,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: fgColor,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
