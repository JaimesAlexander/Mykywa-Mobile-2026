import 'package:flutter/material.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

/// Custom bottom navigation bar matching the Mykywa mockup design.
/// 5 items: Community, Profile/Search, Crops (center/highlighted), Consultation, Menu (≡).
class MykywaBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemTapped;
  final VoidCallback onMenuTapped;

  const MykywaBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
    required this.onMenuTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: MykywaColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.grid_view_outlined,
            activeIcon: Icons.grid_view,
            isActive: selectedIndex == 0,
            onTap: () => onItemTapped(0),
          ),
          _NavItem(
            icon: Icons.person_search_outlined,
            activeIcon: Icons.person_search,
            isActive: selectedIndex == 1,
            onTap: () => onItemTapped(1),
          ),
          // Center crops icon — larger, always yellow background
          _CenterNavItem(
            icon: Icons.eco,
            isActive: selectedIndex == 2,
            onTap: () => onItemTapped(2),
          ),
          _NavItem(
            icon: Icons.headset_mic_outlined,
            activeIcon: Icons.headset_mic,
            isActive: selectedIndex == 3,
            onTap: () => onItemTapped(3),
          ),
          // Menu hamburger — opens drawer, never "active"
          _NavItem(
            icon: Icons.menu,
            activeIcon: Icons.menu,
            isActive: false,
            onTap: onMenuTapped,
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 56,
        height: 64,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isActive ? MykywaColors.lightYellow : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isActive ? activeIcon : icon,
              size: 24,
              color: isActive ? MykywaColors.primaryYellow : MykywaColors.greyText,
            ),
          ),
        ),
      ),
    );
  }
}

class _CenterNavItem extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _CenterNavItem({
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: isActive
              ? MykywaColors.primaryYellow
              : MykywaColors.primaryYellow.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: MykywaColors.primaryYellow.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          size: 26,
          color: isActive ? Colors.white : MykywaColors.primaryYellow,
        ),
      ),
    );
  }
}
