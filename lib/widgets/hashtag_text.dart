import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

/// Hashtag Text Widget (matching MYKYWA design)
class HashtagText extends StatelessWidget {
  final List<String> hashtags;
  final VoidCallback? onTap;

  const HashtagText({
    super.key,
    required this.hashtags,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      children: hashtags.map((tag) {
        final displayTag = tag.startsWith('#') ? tag : '#$tag';
        return GestureDetector(
          onTap: onTap,
          child: Text(
            displayTag,
            style: GoogleFonts.inter(
              color: MykywaColors.primaryYellow,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        );
      }).toList(),
    );
  }
}
