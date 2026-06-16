import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<String> resolveInitialRoute() async {
  final authUser = Supabase.instance.client.auth.currentUser;

  if (authUser == null) return ScreenNames.loginScreen;

  if (authUser.emailConfirmedAt == null) return ScreenNames.verifyEmailScreen;

  final result = await sl<GetCurrentUserUsecase>().call();

  if (result is Success<UserEntity?> && result.data != null) {
    final user = result.data!;
    if (user.role == 'admin') return ScreenNames.adminMainScreen;
    if (user.role == 'partner' && user.status == 'pending') {
      return ScreenNames.pendingApprovalScreen;
    }
    if (user.role == 'partner' && user.status == 'rejected') {
      return ScreenNames.rejectedScreen;
    }
    if (user.avatarPath == null || user.avatarPath!.isEmpty) {
      return ScreenNames.chooseAvatarScreen;
    }
    if (user.role == 'partner') {
      return ScreenNames.partnerMainScreen;
    }
    return ScreenNames.userMainScreen;
  }

  return ScreenNames.loginScreen;
}
