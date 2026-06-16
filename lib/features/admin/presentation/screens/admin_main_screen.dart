import 'package:flutter/material.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/features/admin/presentation/screens/partners_screen.dart';
import 'package:sawa_app/features/admin/presentation/screens/settings_screen.dart';
import 'package:sawa_app/features/admin/presentation/screens/users_screen.dart';

class AdminMainScreen extends StatefulWidget {
  final int initialIndex;
  const AdminMainScreen({super.key, this.initialIndex = 0});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  Widget _buildCurrentScreen() {
    switch (currentIndex) {
      case 0:
        return const UsersScreen();
      case 1:
        return const PartnersScreen();
      case 2:
        return const SettingsScreen();
      default:
        return const UsersScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildCurrentScreen(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => setState(() => currentIndex = index),
        backgroundColor: AppColors.primary2,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white54,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            label: 'المستخدمون',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group),
            label: 'الشركاء',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'الإعدادات',
          ),
        ],
      ),
    );
  }

}
