import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/admin/domain/params/update_partner_status_params.dart';
import 'package:sawa_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:sawa_app/features/auth/data/models/user_model.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminRepositoryImpl implements AdminRepository {
  final SupabaseClient _supabase;

  AdminRepositoryImpl(this._supabase);

  @override
  Future<ApiResult<List<UserEntity>>> getUsers({String? query}) async {
    try {
      List<dynamic> data;

      if (query != null && query.trim().isNotEmpty) {
        final q = query.trim();
        data = await _supabase
            .from('profiles')
            .select()
            .eq('role', 'user')
            .or('firstname.ilike.%$q%,lastname.ilike.%$q%,email.ilike.%$q%');
      } else {
        data = await _supabase
            .from('profiles')
            .select()
            .eq('role', 'user');
      }

      final users = data
          .map((row) => UserModel.fromMap(row as Map<String, dynamic>))
          .toList();

      return Success(users);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<List<UserEntity>>> getPartners({String? query}) async {
    try {
      List<dynamic> data;

      if (query != null && query.trim().isNotEmpty) {
        final q = query.trim();
        data = await _supabase
            .from('profiles')
            .select()
            .eq('role', 'partner')
            .or('firstname.ilike.%$q%,lastname.ilike.%$q%,email.ilike.%$q%');
      } else {
        data = await _supabase
            .from('profiles')
            .select()
            .eq('role', 'partner');
      }

      final partners = data
          .map((row) => UserModel.fromMap(row as Map<String, dynamic>))
          .toList();

      return Success(partners);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<List<UserEntity>>> getPendingPartners() async {
    try {
      final data = await _supabase
          .from('profiles')
          .select()
          .eq('role', 'partner')
          .eq('status', 'pending');

      final partners = data
          .map((row) => UserModel.fromMap(row))
          .toList();

      return Success(partners);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<void>> updatePartnerStatus(
      UpdatePartnerStatusParams params) async {
    try {
      await _supabase
          .from('profiles')
          .update({'status': params.status})
          .eq('id', params.partnerId);
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }
}
