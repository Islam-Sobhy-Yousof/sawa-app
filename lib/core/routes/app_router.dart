import 'package:flutter/material.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';
import 'package:sawa_app/features/admin/presentation/screens/partners_management_screen.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/partners/presentation/screens/partner_main_screen.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/auth/presentation/screens/choose_avatar_screen.dart';
import 'package:sawa_app/features/auth/presentation/screens/login_screen.dart';
import 'package:sawa_app/features/auth/presentation/screens/pending_approval_screen.dart';
import 'package:sawa_app/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:sawa_app/features/auth/presentation/screens/signup_as_partner_screen.dart';
import 'package:sawa_app/features/auth/presentation/screens/signup_as_user_first_screen.dart';
import 'package:sawa_app/features/auth/presentation/screens/signup_as_user_second_screen.dart';
import 'package:sawa_app/features/auth/presentation/screens/signup_as_who_screen.dart';
import 'package:sawa_app/features/auth/presentation/screens/verify_email_screen.dart';
import 'package:sawa_app/features/admin/presentation/screens/admin_main_screen.dart';
import 'package:sawa_app/features/home/presentation/screens/home_screen.dart';
import 'package:sawa_app/features/users/presentation/screens/awards_screen.dart';
import 'package:sawa_app/features/users/presentation/screens/user_home_screen.dart';
import 'package:sawa_app/features/users/presentation/screens/partner_profile_screen.dart';
import 'package:sawa_app/features/users/presentation/screens/user_main_screen.dart';
import 'package:sawa_app/features/users/presentation/screens/add_post_screen.dart';
import 'package:sawa_app/features/users/presentation/screens/edit_profile_screen.dart';
import 'package:sawa_app/features/users/presentation/screens/post_details_screen.dart';
import 'package:sawa_app/features/admin/presentation/screens/admin_partner_profile_screen.dart';
import 'package:sawa_app/features/admin/presentation/screens/admin_post_details_screen.dart';
import 'package:sawa_app/features/partners/presentation/screens/partner_add_post_screen.dart';
import 'package:sawa_app/features/partners/presentation/screens/partner_edit_post_screen.dart';
import 'package:sawa_app/features/users/presentation/screens/leaderboard_screen.dart';
import 'package:sawa_app/features/users/presentation/screens/challenges_screen.dart';
import 'package:sawa_app/features/users/presentation/screens/rewards_screen.dart';
import 'package:sawa_app/features/users/presentation/screens/qr_code_screen.dart';
import 'package:sawa_app/features/partners/presentation/screens/scanner_screen.dart';
import 'package:sawa_app/features/users/presentation/screens/users_list_screen.dart';
import 'package:sawa_app/features/users/presentation/screens/other_user_profile_screen.dart';

class AppRouter {
  static Route? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case ScreenNames.signupAsWhoScreen:
        return MaterialPageRoute(builder: (_) => const SignupAsWhoScreen());
      case ScreenNames.signupAsPartnerScreen:
        return MaterialPageRoute(builder: (_) => const SignupAsPartnerScreen());
      case ScreenNames.loginScreen:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case ScreenNames.resetPasswordScreen:
        return MaterialPageRoute(builder: (_) => const ResetPasswordScreen());
      case ScreenNames.signupAsUserFirstScreen:
        return MaterialPageRoute(
            builder: (_) => const SignupAsUserFirstScreen());
      case ScreenNames.signupAsUserSecondScreen:
        return MaterialPageRoute(
          builder: (_) => const SignupAsUserSecondScreen(),
          settings: settings,
        );
      case ScreenNames.verifyEmailScreen:
        return MaterialPageRoute(builder: (_) => const VerifyEmailScreen());
      case ScreenNames.chooseAvatarScreen:
        final user = settings.arguments as UserEntity?;
        return MaterialPageRoute(
            builder: (_) => ChooseAvatarScreen(user: user));
      case ScreenNames.homeScreen:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case ScreenNames.pendingApprovalScreen:
        return MaterialPageRoute(
            builder: (_) => const PendingApprovalScreen());
      case ScreenNames.rejectedScreen:
        return MaterialPageRoute(
            builder: (_) => const PendingApprovalScreen(isRejected: true));
      case ScreenNames.adminMainScreen:
        return MaterialPageRoute(builder: (_) => const AdminMainScreen());
      case ScreenNames.partnersManagementScreen:
        return MaterialPageRoute(builder: (_) => const PartnersManagementScreen());
      case ScreenNames.userMainScreen:
        return MaterialPageRoute(builder: (_) => const UserMainScreen());
      case ScreenNames.userHomeScreen:
        return MaterialPageRoute(builder: (_) => const UserHomeScreen());
      case ScreenNames.awardsScreen:
        return MaterialPageRoute(builder: (_) => const AwardsScreen());
      case ScreenNames.partnerProfileScreen:
        final partnerId = settings.arguments as String;
        return MaterialPageRoute(
            builder: (_) => PartnerProfileScreen(partnerId: partnerId));
      case ScreenNames.addPostScreen:
        return MaterialPageRoute(builder: (_) => const AddPostScreen());
      case ScreenNames.editProfileScreen:
        return MaterialPageRoute(builder: (_) => const EditProfileScreen());
      case ScreenNames.postDetailsScreen:
        final post = settings.arguments as PostEntity;
        return MaterialPageRoute(
            builder: (_) => PostDetailsScreen(post: post));
      case ScreenNames.partnerMainScreen:
        return MaterialPageRoute(builder: (_) => const PartnerMainScreen());
      case ScreenNames.adminPartnerProfileScreen:
        final partnerId = settings.arguments as String;
        return MaterialPageRoute(
            builder: (_) =>
                AdminPartnerProfileScreen(partnerId: partnerId));
      case ScreenNames.adminPostDetailsScreen:
        final post = settings.arguments as PostEntity;
        return MaterialPageRoute(
            builder: (_) => AdminPostDetailsScreen(post: post));
      case ScreenNames.partnerAddPostScreen:
        return MaterialPageRoute(
            builder: (_) => const PartnerAddPostScreen());
      case ScreenNames.partnerEditPostScreen:
        final post = settings.arguments as PostEntity;
        return MaterialPageRoute(
            builder: (_) => PartnerEditPostScreen(post: post));
      case ScreenNames.leaderboardScreen:
        return MaterialPageRoute(
            builder: (_) => const LeaderboardScreen());
      case ScreenNames.challengesScreen:
        return MaterialPageRoute(
            builder: (_) => const ChallengesScreen());
      case ScreenNames.rewardsScreen:
        return MaterialPageRoute(
            builder: (_) => const RewardsScreen());
      case ScreenNames.qrCodeScreen:
          final args = settings.arguments as Map<String, dynamic>?;
          return MaterialPageRoute(
              builder: (_) => QrCodeScreen(
                rewardTitle: args?['rewardTitle'] as String?,
                cost: args?['cost'] as int?,
              ));
      case ScreenNames.scannerScreen:
        return MaterialPageRoute(
            builder: (_) => const ScannerScreen());
      case ScreenNames.usersListScreen:
        return MaterialPageRoute(builder: (_) => const UsersListScreen());
      case ScreenNames.otherUserProfileScreen:
        final userId = settings.arguments as String;
        return MaterialPageRoute(
            builder: (_) => OtherUserProfileScreen(userId: userId));
      default:
        return MaterialPageRoute(builder: (_) => const SignupAsWhoScreen());
    }
  }
}
