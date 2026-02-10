import 'dart:math';
import 'package:flutter/material.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

/// Hexagonal Avatar Widget (matching MYKYWA brand design)
///
/// Renders a hexagonal clipped image (or placeholder) with an optional
/// yellow border ring – perfect for profile pictures and feed avatars.
class HexAvatar extends StatelessWidget {
  final String? imageUrl;
  final double size;
  final Widget? placeholder;
  final bool showBorder;
  final Color borderColor;
  final double borderWidth;

  const HexAvatar({
    super.key,
    this.imageUrl,
    this.size = 80,
    this.placeholder,
    this.showBorder = false,
    this.borderColor = MykywaColors.primaryYellow,
    this.borderWidth = 2.5,
  });

  @override
  Widget build(BuildContext context) {
    if (showBorder) {
      return CustomPaint(
        painter: _HexBorderPainter(
          color: borderColor,
          strokeWidth: borderWidth,
        ),
        child: Padding(
          padding: EdgeInsets.all(borderWidth + 1),
          child: _buildHexContent(),
        ),
      );
    }
    return _buildHexContent();
  }

  Widget _buildHexContent() {
    return ClipPath(
      clipper: _HexagonClipper(),
      child: Container(
        width: size,
        height: size * 1.15, // Hexagon is taller than wide
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.grey.shade200,
              Colors.grey.shade100,
            ],
          ),
        ),
        child: imageUrl != null && imageUrl!.isNotEmpty
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                loadingBuilder: (_, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: SizedBox(
                      width: size * 0.3,
                      height: size * 0.3,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: MykywaColors.primaryYellow,
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                  );
                },
                errorBuilder: (_, e, s) => _buildPlaceholder(),
              )
            : _buildPlaceholder(),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return placeholder ??
        Center(
          child: Icon(
            Icons.person_rounded,
            size: size * 0.45,
            color: MykywaColors.greyText.withValues(alpha: 0.6),
          ),
        );
  }
}

/// Clips content into a regular hexagon with flat top/bottom.
class _HexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return _hexPath(size);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Paints a hexagonal border outline.
class _HexBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _HexBorderPainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(_hexPath(size), paint);
  }

  @override
  bool shouldRepaint(covariant _HexBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

/// Generates the hexagon path for both clipping and painting.
Path _hexPath(Size size) {
  final path = Path();
  final w = size.width;
  final h = size.height;
  final centerX = w / 2;
  final centerY = h / 2;
  final radius = w / 2;

  for (int i = 0; i < 6; i++) {
    final angle = (pi / 3) * i - pi / 6; // Flat-top orientation
    final x = centerX + radius * cos(angle);
    final y = centerY + radius * sin(angle);
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  path.close();
  return path;
}
