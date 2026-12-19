import 'package:flutter/material.dart';

import '../../widgets/bottom_nav_bar.dart';
import '../history/history_screen.dart';
import '../home/home_screen.dart';
import '../map/map_screen.dart';
import '../profile/profile_screen.dart';
import '../report/create_report_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildActiveScreen() {
    switch (_selectedIndex) {
      case 0:
        return HomeScreen(onNavigate: _onTabSelected);
      case 1:
        return const MapScreen();
      case 2:
        return const CreateReportScreen();
      case 3:
        return const HistoryScreen();
      case 4:
        return const ProfileScreen();
      default:
        return HomeScreen(onNavigate: _onTabSelected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: _buildActiveScreen(),
      bottomNavigationBar: SafeArea(
        top: false,
        child: BottomNavBar(
          selectedIndex: _selectedIndex,
          onItemSelected: _onTabSelected,
        ),
      ),
    );
  }
}
