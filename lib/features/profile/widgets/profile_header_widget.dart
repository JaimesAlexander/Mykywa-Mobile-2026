import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mykywa_mobile/models/user_model.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

/// Profile header with hexagonal honeycomb background, circular avatar,
/// user name, and activity title — matching the Mykywa design mockups.
class ProfileHeaderWidget extends StatelessWidget {
  final UserModel user;
  final Widget? actionRow;

  const ProfileHeaderWidget({
    super.key,
    required this.user,
    this.actionRow,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Hexagonal honeycomb background + avatar
        SizedBox(
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Honeycomb pattern
              Positioned.fill(
                child: CustomPaint(
                  painter: _HoneycombPainter(),
                ),
              ),
              // Circular avatar
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: user.photoURL != null && user.photoURL!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: user.photoURL!,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: MykywaColors.lightGrey,
                                child: const Icon(Icons.person, size: 50, color: MykywaColors.greyText),
                              ),
                              errorWidget: (context, err, trace) => Container(
                                color: MykywaColors.lightGrey,
                                child: const Icon(Icons.person, size: 50, color: MykywaColors.greyText),
                              ),
                            )
                          : Container(
                              color: MykywaColors.lightGrey,
                              child: const Icon(Icons.person, size: 50, color: MykywaColors.greyText),
                            ),
                    ),
                  ),
                ],
              ),
              // Action row (Follow/Friends/Message) positioned around avatar
              if (actionRow != null)
                Positioned(
                  bottom: 20,
                  left: 0,
                  right: 0,
                  child: actionRow!,
                ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Name
        Text(
          user.displayName,
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: MykywaColors.darkText,
          ),
        ),

        // Activity title
        if (user.activityTitle.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              user.activityTitle,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: MykywaColors.primaryYellow,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

        const SizedBox(height: 4),
      ],
    );
  }
}

/// Paints a honeycomb / hexagonal grid background in light grey.
class _HoneycombPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF0F0F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final fillPaint = Paint()
      ..color = const Color(0xFFFAFAFA)
      ..style = PaintingStyle.fill;

    const hexRadius = 28.0;
    final hexHeight = hexRadius * 2;
    final hexWidth = sqrt(3) * hexRadius;

    for (double y = -hexRadius; y < size.height + hexRadius; y += hexHeight * 0.75) {
      final rowOffset = ((y / (hexHeight * 0.75)).round() % 2 == 0) ? 0.0 : hexWidth / 2;
      for (double x = -hexWidth + rowOffset; x < size.width + hexWidth; x += hexWidth) {
        final path = _hexPath(x, y, hexRadius);
        canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, paint);
      }
    }
  }

  Path _hexPath(double cx, double cy, double r) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = (pi / 3) * i - pi / 6;
      final x = cx + r * cos(angle);
      final y = cy + r * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
