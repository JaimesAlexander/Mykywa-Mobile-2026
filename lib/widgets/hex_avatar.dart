import 'dart:math';
import 'package:flutter/material.dart';

/// Hexagonal Avatar Widget (matching MYKYWA design)
class HexAvatar extends StatelessWidget {
  final String? imageUrl;
  final double size;
  final Widget? placeholder;

  const HexAvatar({
    super.key,
    this.imageUrl,
    this.size = 80,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _HexagonClipper(),
      child: Container(
        width: size,
        height: size * 1.15, // Hexagon is taller
        decoration: BoxDecoration(
          color: Colors.grey[200],
        ),
        child: imageUrl != null
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildPlaceholder(),
              )
            : _buildPlaceholder(),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return placeholder ?? Icon(Icons.person, size: size * 0.5, color: Colors.grey);
  }
}

class _HexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;
    final centerX = w / 2;
    final centerY = h / 2;
    final radius = w / 2;

    // Create hexagon (rotated 30 degrees so flat side is at top/bottom)
    for (int i = 0; i < 6; i++) {
      final angle = (pi / 3) * i - pi / 6;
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

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
