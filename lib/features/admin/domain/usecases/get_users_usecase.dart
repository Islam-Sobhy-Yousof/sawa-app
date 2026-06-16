import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/core/usecase/usecase.dart';
import 'package:sawa_app/features/admin/domain/params/get_users_params.dart';
import 'package:sawa_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';

class GetUsersUsecase
    extends UseCase<ApiResult<List<UserEntity>>, GetUsersParams> {
  final AdminRepository _adminRepository;

  GetUsersUsecase(this._adminRepository);

  @override
  Future<ApiResult<List<UserEntity>>> call({GetUsersParams? params}) async {
    return await _adminRepository.getUsers(query: params?.query);
  }
}
