import 'package:flutter/material.dart';
import 'package:sawa_app/core/common/widgets/button/basic_app_button.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';

class SignupAsWhoScreen extends StatelessWidget {
  const SignupAsWhoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: Column(
              children: [
                SizedBox(height: 32),
                Image.asset(AppImages.appLogo, width: 250),
                SizedBox(height: 16),
                Text(
                  'حيّــــاك الله',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 22,
                    color: AppColors.primary2,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: height * 0.5,
              padding: EdgeInsets.symmetric(horizontal: 32.0, vertical: 32),
              decoration: BoxDecoration(
                color: AppColors.primary2,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'هل أنت مستخدم أم شريك؟',
                    style: Theme.of(
                      context,
                    ).textTheme.headlineSmall!.copyWith(color: Colors.white),
                  ),
                  SizedBox(height: 32),
                  BasicAppButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        ScreenNames.signupAsUserFirstScreen,
                      );
                    },
                    text: 'مستخدم',
                  ),
                  SizedBox(height: 16),
                  BasicAppButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        ScreenNames.signupAsPartnerScreen,
                      );
                    },
                    text: 'شريك',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
