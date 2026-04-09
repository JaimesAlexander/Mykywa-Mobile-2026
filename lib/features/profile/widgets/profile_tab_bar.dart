import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

/// Custom tab bar matching the Mykywa profile design:
/// active tab = yellow rounded pill with white text,
/// inactive tabs = plain grey text.
///
/// Requires the parent to call `setState` on tab changes
/// (via `_tabController.addListener(() => setState(() {}))`)
/// so that this widget rebuilds with the correct active index.
class ProfileTabBar extends StatelessWidget implements PreferredSizeWidget {
  final TabController controller;

  static const _tabs = ['Publicaciones', 'Productos', 'Galería', 'Información'];

  const ProfileTabBar({super.key, required this.controller});

  @override
  Size get preferredSize => const Size.fromHeight(48);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: controller,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        indicatorColor: Colors.transparent,
        dividerColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        tabs: List.generate(_tabs.length, (index) {
          final isActive = controller.index == index;
          return Tab(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? MykywaColors.primaryYellow : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _tabs[index],
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: isActive ? Colors.white : MykywaColors.greyText,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Sliver persistent header delegate to pin the ProfileTabBar.
class ProfileTabBarDelegate extends SliverPersistentHeaderDelegate {
  final ProfileTabBar tabBar;

  ProfileTabBarDelegate(this.tabBar);

  @override
  double get minExtent => 48;
  @override
  double get maxExtent => 48;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Material(
      color: Colors.white,
      elevation: overlapsContent ? 1 : 0,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant ProfileTabBarDelegate oldDelegate) => false;
}
