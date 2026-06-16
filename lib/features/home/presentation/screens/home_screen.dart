import 'package:flutter/material.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          'الصفحة الرئيسية',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.primary2,
          ),
        ),
      ),
    );
  }
}
