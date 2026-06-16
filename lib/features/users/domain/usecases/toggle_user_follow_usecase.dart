import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/params/toggle_user_follow_params.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class ToggleUserFollowUsecase {
  final UserHomeRepository _repository;
  ToggleUserFollowUsecase(this._repository);

  Future<ApiResult<void>> call({required ToggleUserFollowParams params}) {
    if (params.currentlyFollowing) {
      return _repository.unfollowUser(params.userId);
    } else {
      return _repository.followUser(params.userId);
    }
  }
}
