import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class ToggleCommentLikeUsecase {
  final UserHomeRepository _repository;

  ToggleCommentLikeUsecase(this._repository);

  Future<ApiResult<void>> call({
    required String commentId,
    required bool isCurrentlyLiked,
  }) {
    return _repository.toggleCommentLike(
      commentId: commentId,
      isCurrentlyLiked: isCurrentlyLiked,
    );
  }
}
