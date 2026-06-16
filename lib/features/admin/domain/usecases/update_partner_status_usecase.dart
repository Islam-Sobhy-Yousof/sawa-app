import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/core/usecase/usecase.dart';
import 'package:sawa_app/features/admin/domain/params/update_partner_status_params.dart';
import 'package:sawa_app/features/admin/domain/repositories/admin_repository.dart';

class UpdatePartnerStatusUsecase
    extends UseCase<ApiResult<void>, UpdatePartnerStatusParams> {
  final AdminRepository _adminRepository;

  UpdatePartnerStatusUsecase(this._adminRepository);

  @override
  Future<ApiResult<void>> call({UpdatePartnerStatusParams? params}) async {
    return await _adminRepository.updatePartnerStatus(params!);
  }
}
