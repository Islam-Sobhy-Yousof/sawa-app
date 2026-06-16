import 'package:flutter/material.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/features/users/presentation/screens/awards_screen.dart';
import 'package:sawa_app/features/users/presentation/screens/user_home_screen.dart';
import 'package:sawa_app/features/users/presentation/screens/user_profile_screen.dart';
import 'package:sawa_app/features/users/presentation/screens/users_list_screen.dart';

class UserMainScreen extends StatefulWidget {
  final int initialIndex;
  const UserMainScreen({super.key, this.initialIndex = 0});

  @override
  State<UserMainScreen> createState() => _UserMainScreenState();
}

class _UserMainScreenState extends State<UserMainScreen> {
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  Widget _buildCurrentScreen() {
    switch (currentIndex) {
      case 0:
        return const UserHomeScreen();
      case 1:
        return const AwardsScreen();
      case 2:
        return const UsersListScreen();
      case 3:
        return const UserProfileScreen();
      default:
        return const UserHomeScreen();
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
            icon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.diamond_outlined),
            label: 'المكافآت',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'المستخدمون',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}
