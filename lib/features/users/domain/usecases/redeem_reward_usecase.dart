import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class RedeemRewardUsecase {
  final UserHomeRepository _repository;
  RedeemRewardUsecase(this._repository);

  Future<ApiResult<int>> call({required int cost}) =>
      _repository.redeemReward(cost: cost);
}
