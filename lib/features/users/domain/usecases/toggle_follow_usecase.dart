import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/params/toggle_follow_params.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class ToggleFollowUsecase {
  final UserHomeRepository _repository;
  ToggleFollowUsecase(this._repository);

  Future<ApiResult<void>> call({required ToggleFollowParams params}) {
    if (params.currentlyFollowing) {
      return _repository.unfollowPartner(params.partnerId);
    } else {
      return _repository.followPartner(params.partnerId);
    }
  }
}
