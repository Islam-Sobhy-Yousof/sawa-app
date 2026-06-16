import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class TogglePostLikeUsecase {
  final UserHomeRepository _repository;

  TogglePostLikeUsecase(this._repository);

  Future<ApiResult<void>> call({
    required String postId,
    required bool isCurrentlyLiked,
  }) {
    return _repository.togglePostLike(
      postId: postId,
      isCurrentlyLiked: isCurrentlyLiked,
    );
  }
}
