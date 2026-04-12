import 'package:flutter/material.dart';
import 'package:mykywa_mobile/features/community/community_screen.dart';
import 'package:mykywa_mobile/features/crops/crop_screen.dart';
import 'package:mykywa_mobile/features/consultation/expert_list_screen.dart';
import 'package:mykywa_mobile/features/profile/profile_screen.dart';
import 'package:mykywa_mobile/widgets/mykywa_bottom_nav.dart';
import 'package:mykywa_mobile/widgets/mykywa_drawer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const List<Widget> _screens = <Widget>[
    CommunityScreen(),
    ProfileScreen(),
    CropScreen(),
    ExpertListScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      endDrawer: MykywaDrawer(
        onNavigateToProfile: () {
          setState(() => _selectedIndex = 1);
        },
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: KeyedSubtree(
          key: ValueKey<int>(_selectedIndex),
          child: _screens[_selectedIndex],
        ),
      ),
      bottomNavigationBar: MykywaBottomNav(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
        onMenuTapped: () => _scaffoldKey.currentState?.openEndDrawer(),
      ),
    );
  }
}
