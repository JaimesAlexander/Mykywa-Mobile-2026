import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/repositories/post_repository.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

/// Reaction type definitions with emoji + color.
class ReactionDef {
  final String key;
  final String emoji;
  final String label;
  final Color color;

  const ReactionDef(this.key, this.emoji, this.label, this.color);
}

const _reactions = [
  ReactionDef('fire', '\u{1F525}', 'Fuego', Color(0xFFFF6B35)),
  ReactionDef('heart', '\u{2764}\u{FE0F}', 'Me encanta', Color(0xFFE53935)),
  ReactionDef('thumbsUp', '\u{1F44D}', 'Me gusta', Color(0xFFF5C51B)),
  ReactionDef('laughing', '\u{1F602}', 'Jaja', Color(0xFFFF9800)),
];

/// The reaction button shown in the PostCard interaction bar.
/// Tap for quick like (thumbsUp), long-press to reveal the full tray.
class ReactionButton extends StatefulWidget {
  final String postId;
  final Map<String, int> reactions;

  const ReactionButton({
    super.key,
    required this.postId,
    required this.reactions,
  });

  @override
  State<ReactionButton> createState() => _ReactionButtonState();
}

class _ReactionButtonState extends State<ReactionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceCtrl;
  late Animation<double> _bounceAnim;
  OverlayEntry? _overlay;

  @override
  void initState() {
    super.initState();
    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _bounceAnim = Tween(begin: 1.0, end: 0.8).animate(
      CurvedAnimation(parent: _bounceCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    _overlay?.remove();
    super.dispose();
  }

  int get _totalCount =>
      widget.reactions.values.fold(0, (sum, c) => sum + c);

  void _quickReact() async {
    await _bounceCtrl.forward();
    await _bounceCtrl.reverse();
    PostRepository().toggleReaction(widget.postId, 'thumbsUp');
  }

  void _showTray() {
    final renderBox = context.findRenderObject() as RenderBox;
    final offset = renderBox.localToGlobal(Offset.zero);

    _overlay = OverlayEntry(
      builder: (_) => _ReactionOverlay(
        anchor: offset,
        postId: widget.postId,
        onDismiss: () {
          _overlay?.remove();
          _overlay = null;
        },
      ),
    );
    Overlay.of(context).insert(_overlay!);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String?>(
      stream: PostRepository().activeReaction(widget.postId),
      builder: (context, snap) {
        final activeType = snap.data;
        final activeDef = activeType != null
            ? _reactions.where((r) => r.key == activeType).firstOrNull
            : null;

        return GestureDetector(
          onTap: _quickReact,
          onLongPress: _showTray,
          child: ScaleTransition(
            scale: _bounceAnim,
            child: Row(
              children: [
                if (activeDef != null)
                  Text(activeDef.emoji, style: const TextStyle(fontSize: 18))
                else
                  Icon(Icons.thumb_up_outlined,
                      size: 19, color: MykywaColors.greyText),
                const SizedBox(width: 4),
                Text(
                  _totalCount > 0 ? _formatCount(_totalCount) : '',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: activeDef?.color ?? MykywaColors.greyText,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatCount(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// ── Floating Reaction Overlay ───────────────────────────────

class _ReactionOverlay extends StatefulWidget {
  final Offset anchor;
  final String postId;
  final VoidCallback onDismiss;

  const _ReactionOverlay({
    required this.anchor,
    required this.postId,
    required this.onDismiss,
  });

  @override
  State<_ReactionOverlay> createState() => _ReactionOverlayState();
}

class _ReactionOverlayState extends State<_ReactionOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;
  int? _hoveredIndex;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scaleAnim = Tween(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut),
    );
    _fadeAnim = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _select(ReactionDef def) {
    PostRepository().toggleReaction(widget.postId, def.key);
    widget.onDismiss();
  }

  @override
  Widget build(BuildContext context) {
    // Position the tray above the button
    final top = widget.anchor.dy - 64;
    final left = (widget.anchor.dx - 20).clamp(8.0, MediaQuery.of(context).size.width - 220);

    return Stack(
      children: [
        // Dismiss backdrop
        GestureDetector(
          onTap: widget.onDismiss,
          child: Container(color: Colors.transparent),
        ),
        Positioned(
          top: top,
          left: left,
          child: FadeTransition(
            opacity: _fadeAnim,
            child: ScaleTransition(
              scale: _scaleAnim,
              alignment: Alignment.bottomLeft,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(28),
                shadowColor: Colors.black26,
                color: Colors.white,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(_reactions.length, (i) {
                      final def = _reactions[i];
                      final isHovered = _hoveredIndex == i;
                      return GestureDetector(
                        onTap: () => _select(def),
                        onTapDown: (_) =>
                            setState(() => _hoveredIndex = i),
                        onTapCancel: () =>
                            setState(() => _hoveredIndex = null),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          child: AnimatedScale(
                            scale: isHovered ? 1.4 : 1.0,
                            duration: const Duration(milliseconds: 150),
                            curve: Curves.easeOut,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  def.emoji,
                                  style: const TextStyle(fontSize: 28),
                                ),
                                if (isHovered)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      def.label,
                                      style: GoogleFonts.inter(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w600,
                                        color: def.color,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
