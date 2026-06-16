import 'package:flutter/material.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الاعدادات',
          style: TextStyle(color: AppColors.primary2),
        ),
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Image.asset(AppImages.appLogo),
        ),
      ),
      body: Column(
        children: [
          _SettingOption(
            onTap: () {
              Navigator.pushNamed(
                context,
                ScreenNames.partnersManagementScreen,
              );
            },
            content: const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'إدارة الشركات',
                  style: TextStyle(fontSize: 20, color: AppColors.primary2),
                ),
              ],
            ),
          ),
          const Divider(height: 0),
          _SettingOption(
            onTap: () => _showLogoutDialog(context),
            content: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(Icons.logout, color: Colors.red),
                Text(
                  'تسجيل الخروج',
                  style: TextStyle(fontSize: 20, color: AppColors.primary2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من رغبتك في تسجيل الخروج؟'),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(context);
              await Supabase.instance.client.auth.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  ScreenNames.loginScreen,
                  (route) => false,
                );
              }
            },
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }
}

class _SettingOption extends StatelessWidget {
  final void Function()? onTap;
  final Widget content;

  const _SettingOption({this.onTap, required this.content});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: content,
      ),
    );
  }
}
