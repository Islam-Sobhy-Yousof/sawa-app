import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/entities/partner_entity.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class GetActivePartnersUsecase {
  final UserHomeRepository _repository;
  GetActivePartnersUsecase(this._repository);

  Future<ApiResult<List<PartnerEntity>>> call() =>
      _repository.getActivePartners();
}
