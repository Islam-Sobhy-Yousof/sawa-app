import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/admin/domain/params/update_partner_status_params.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';

abstract class AdminRepository {
  Future<ApiResult<List<UserEntity>>> getUsers({String? query});
  Future<ApiResult<List<UserEntity>>> getPartners({String? query});
  Future<ApiResult<List<UserEntity>>> getPendingPartners();
  Future<ApiResult<void>> updatePartnerStatus(UpdatePartnerStatusParams params);
}
