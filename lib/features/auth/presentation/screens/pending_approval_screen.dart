import 'package:flutter/material.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PendingApprovalScreen extends StatelessWidget {
  final bool isRejected;
  const PendingApprovalScreen({super.key, this.isRejected = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(AppImages.appLogo, width: 180),
              const SizedBox(height: 40),
              Icon(
                isRejected ? Icons.cancel_rounded : Icons.hourglass_top_rounded,
                size: 80,
                color: isRejected ? Colors.red : AppColors.primary,
              ),
              const SizedBox(height: 24),
              Text(
                isRejected ? 'تم رفض طلبك' : 'طلبك قيد المراجعة',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: isRejected ? Colors.red : AppColors.primary2,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isRejected
                    ? 'عذراً، لم يتم قبول طلب انضمامك. يمكنك التواصل مع الدعم لمزيد من المعلومات.'
                    : 'شكراً لتقديم طلب الانضمام. سيتم مراجعة طلبك من قِبل الإدارة وإشعارك عند الموافقة.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 40),
              TextButton(
                onPressed: () async {
                  await Supabase.instance.client.auth.signOut();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      ScreenNames.loginScreen,
                      (route) => false,
                    );
                  }
                },
                child: Text(
                  'تسجيل الخروج',
                  style: TextStyle(
                    color: isRejected ? Colors.red : AppColors.primary,
                    fontSize: 16,
                    decoration: TextDecoration.underline,
                    decorationColor:
                        isRejected ? Colors.red : AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
