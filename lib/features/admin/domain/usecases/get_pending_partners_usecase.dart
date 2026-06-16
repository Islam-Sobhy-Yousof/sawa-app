import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/core/usecase/usecase.dart';
import 'package:sawa_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';

class GetPendingPartnersUsecase
    extends UseCase<ApiResult<List<UserEntity>>, void> {
  final AdminRepository _adminRepository;

  GetPendingPartnersUsecase(this._adminRepository);

  @override
  Future<ApiResult<List<UserEntity>>> call({void params}) async {
    return await _adminRepository.getPendingPartners();
  }
}
