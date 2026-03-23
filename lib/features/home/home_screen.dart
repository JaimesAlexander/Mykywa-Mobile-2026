import 'package:flutter/material.dart';
import 'package:mykywa_mobile/features/community/community_screen.dart';
import 'package:mykywa_mobile/features/crops/crop_screen.dart';
import 'package:mykywa_mobile/features/marketplace/marketplace_screen.dart';
import 'package:mykywa_mobile/features/profile/profile_screen.dart';
import 'package:mykywa_mobile/features/consultation/expert_list_screen.dart';
import 'package:mykywa_mobile/theme/mykywa_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    CommunityScreen(),
    CropScreen(),
    MarketplaceScreen(),
    ExpertListScreen(),
    ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(_selectedIndex),
          child: _widgetOptions[_selectedIndex],
        ),
      ),
      bottomNavigationBar: Container(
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
        child: NavigationBar(
          onDestinationSelected: _onItemTapped,
          selectedIndex: _selectedIndex,
          backgroundColor: Colors.transparent,
          indicatorColor: MykywaColors.lightYellow,
          height: 65,
          animationDuration: const Duration(milliseconds: 400),
          destinations: const <Widget>[
            NavigationDestination(
              selectedIcon: Icon(Icons.grid_view, color: MykywaColors.primaryYellow),
              icon: Icon(Icons.grid_view_outlined, color: MykywaColors.greyText),
              label: '',
            ),
            NavigationDestination(
              selectedIcon: Icon(Icons.eco, color: MykywaColors.primaryYellow),
              icon: Icon(Icons.eco_outlined, color: MykywaColors.greyText),
              label: '',
            ),
            NavigationDestination(
              selectedIcon: Icon(Icons.local_fire_department, color: MykywaColors.primaryYellow),
              icon: Icon(Icons.local_fire_department_outlined, color: MykywaColors.greyText),
              label: '',
            ),
            NavigationDestination(
              selectedIcon: Icon(Icons.headset_mic, color: MykywaColors.primaryYellow),
              icon: Icon(Icons.headset_mic_outlined, color: MykywaColors.greyText),
              label: '',
            ),
            NavigationDestination(
              selectedIcon: Icon(Icons.menu, color: MykywaColors.primaryYellow),
              icon: Icon(Icons.menu_outlined, color: MykywaColors.greyText),
              label: '',
            ),
          ],
        ),
      ),
    );
  }
}
