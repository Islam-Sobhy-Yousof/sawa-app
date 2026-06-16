import 'dart:io';

import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/data/models/user_model.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/params/login_params.dart';
import 'package:sawa_app/features/auth/domain/params/signup_partner_params.dart';
import 'package:sawa_app/features/auth/domain/params/signup_user_params.dart';
import 'package:sawa_app/features/auth/domain/params/update_avatar_params.dart';
import 'package:sawa_app/features/auth/domain/params/update_profile_params.dart';
import 'package:sawa_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SupabaseClient _supabase;

  AuthRepositoryImpl(this._supabase);

  @override
  Future<ApiResult<UserEntity>> signupUser(SignupUserParams params) async {
    try {
      final authResponse = await _supabase.auth.signUp(
        email: params.email,
        password: params.password,
      );

      if (authResponse.user == null) {
        return Failure(ApiErrorModel(message: 'فشل إنشاء الحساب'));
      }

      final userId = authResponse.user!.id;

      final profileData = {
        'id': userId,
        'email': params.email,
        'firstname': params.firstname,
        'lastname': params.lastname,
        'phone': params.phone,
        'city': params.city,
        'role': 'user',
        'status': 'active',
        'avatar_path': null,
      };

      await _supabase.from('profiles').insert(profileData);

      final userModel = UserModel.fromMap(profileData);
      return Success(userModel);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<UserEntity>> signupPartner(SignupPartnerParams params) async {
    try {
      final authResponse = await _supabase.auth.signUp(
        email: params.email,
        password: params.password,
      );

      if (authResponse.user == null) {
        return Failure(ApiErrorModel(message: 'فشل إنشاء الحساب'));
      }

      final userId = authResponse.user!.id;

      final profileData = {
        'id': userId,
        'email': params.email,
        'firstname': params.username,
        'lastname': '',
        'phone': params.phone,
        'city': params.city,
        'role': 'partner',
        'status': 'pending',
        'avatar_path': null,
      };

      await _supabase.from('profiles').insert(profileData);

      final userModel = UserModel.fromMap(profileData);
      return Success(userModel);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<UserEntity>> login(LoginParams params) async {
    try {
      final authResponse = await _supabase.auth.signInWithPassword(
        email: params.email,
        password: params.password,
      );

      if (authResponse.user == null) {
        return Failure(ApiErrorModel(message: 'البريد الإلكتروني أو كلمة المرور غير صحيحة'));
      }

      final userId = authResponse.user!.id;

      final profileData = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();

      final userModel = UserModel.fromMap(profileData);
      return Success(userModel);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<void>> logout() async {
    try {
      await _supabase.auth.signOut();
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<UserEntity>> updateAvatar(UpdateAvatarParams params) async {
    try {
      var avatarPath = params.avatarPath;

      // If this is a local file path (partner picked from gallery), upload it.
      if (!avatarPath.startsWith('http') && !avatarPath.startsWith('assets/')) {
        final file = File(avatarPath);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          final fileName =
              '${params.userId}/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';

          await _supabase.storage.from('avatars').uploadBinary(
                fileName,
                bytes,
                fileOptions: const FileOptions(contentType: 'image/jpeg'),
              );

          avatarPath = _supabase.storage.from('avatars').getPublicUrl(fileName);
        }
      }

      final updatedData = await _supabase
          .from('profiles')
          .update({'avatar_path': avatarPath})
          .eq('id', params.userId)
          .select()
          .single();

      final userModel = UserModel.fromMap(updatedData);
      return Success(userModel);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<UserEntity>> updateProfile(UpdateProfileParams params) async {
    try {
      final updates = <String, dynamic>{
        'firstname': params.firstname,
        'lastname': params.lastname,
        'phone': params.phone,
        'city': params.city,
      };
      if (params.avatarPath != null) {
        updates['avatar_path'] = params.avatarPath;
      }
      final updatedData = await _supabase
          .from('profiles')
          .update(updates)
          .eq('id', params.userId)
          .select()
          .single();

      return Success(UserModel.fromMap(updatedData));
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<UserEntity?>> getCurrentUser() async {
    try {
      final authUser = _supabase.auth.currentUser;

      if (authUser == null) {
        return const Success(null);
      }

      final profileData = await _supabase
          .from('profiles')
          .select()
          .eq('id', authUser.id)
          .single();

      final userModel = UserModel.fromMap(profileData);
      return Success(userModel);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<void>> resetPassword(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<void>> verifyPasswordOtp({
    required String email,
    required String otp,
  }) async {
    try {
      await _supabase.auth.verifyOTP(
        email: email,
        token: otp,
        type: OtpType.recovery,
      );
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<void>> updatePassword(String newPassword) async {
    try {
      await _supabase.auth.updateUser(UserAttributes(password: newPassword));
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }
}
