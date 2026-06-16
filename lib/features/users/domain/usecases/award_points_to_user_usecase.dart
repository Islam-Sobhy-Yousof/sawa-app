import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class AwardPointsToUserUsecase {
  final UserHomeRepository _repository;
  AwardPointsToUserUsecase(this._repository);

  Future<ApiResult<void>> call({required String userId, required int points}) =>
      _repository.awardPointsToUser(userId: userId, points: points);
}
