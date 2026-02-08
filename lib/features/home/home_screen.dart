import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mykywa_mobile/features/community/community_screen.dart';
import 'package:mykywa_mobile/features/crops/crop_screen.dart';
import 'package:mykywa_mobile/features/marketplace/marketplace_screen.dart';
import 'package:mykywa_mobile/features/profile/profile_screen.dart';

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
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: _onItemTapped,
        selectedIndex: _selectedIndex,
        indicatorColor: const Color(0xFF81C784), // Light Green
        destinations: const <Widget>[
          NavigationDestination(
            selectedIcon: Icon(Icons.public),
            icon: Icon(Icons.public_outlined),
            label: 'Community',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.grass),
            icon: Icon(Icons.grass_outlined),
            label: 'Crops',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.store),
            icon: Icon(Icons.store_outlined),
            label: 'Shop',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.person),
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
