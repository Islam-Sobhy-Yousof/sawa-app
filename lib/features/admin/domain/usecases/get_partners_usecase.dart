import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/core/usecase/usecase.dart';
import 'package:sawa_app/features/admin/domain/params/get_partners_params.dart';
import 'package:sawa_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';

class GetPartnersUsecase
    extends UseCase<ApiResult<List<UserEntity>>, GetPartnersParams> {
  final AdminRepository _adminRepository;

  GetPartnersUsecase(this._adminRepository);

  @override
  Future<ApiResult<List<UserEntity>>> call({GetPartnersParams? params}) async {
    return await _adminRepository.getPartners(query: params?.query);
  }
}
