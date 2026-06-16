import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/entities/partner_entity.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class GetPartnerByIdUsecase {
  final UserHomeRepository _repository;
  GetPartnerByIdUsecase(this._repository);

  Future<ApiResult<PartnerEntity>> call({required String partnerId}) =>
      _repository.getPartnerById(partnerId);
}
