import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class DeleteCommentUsecase {
  final UserHomeRepository _repository;

  DeleteCommentUsecase(this._repository);

  Future<ApiResult<void>> call(String commentId) {
    return _repository.deleteComment(commentId);
  }
}
