import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/params/login_params.dart';
import 'package:sawa_app/features/auth/domain/params/signup_partner_params.dart';
import 'package:sawa_app/features/auth/domain/params/signup_user_params.dart';
import 'package:sawa_app/features/auth/domain/params/update_avatar_params.dart';
import 'package:sawa_app/features/auth/domain/params/update_profile_params.dart';

abstract class AuthRepository {
  Future<ApiResult<UserEntity>> signupUser(SignupUserParams params);
  Future<ApiResult<UserEntity>> signupPartner(SignupPartnerParams params);
  Future<ApiResult<UserEntity>> login(LoginParams params);
  Future<ApiResult<void>> logout();
  Future<ApiResult<UserEntity>> updateAvatar(UpdateAvatarParams params);
  Future<ApiResult<UserEntity>> updateProfile(UpdateProfileParams params);
  Future<ApiResult<UserEntity?>> getCurrentUser();
  Future<ApiResult<void>> resetPassword(String email);
  Future<ApiResult<void>> verifyPasswordOtp({required String email, required String otp});
  Future<ApiResult<void>> updatePassword(String newPassword);
}
