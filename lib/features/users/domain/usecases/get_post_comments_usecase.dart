import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/entities/comment_entity.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class GetPostCommentsUsecase {
  final UserHomeRepository _repository;

  GetPostCommentsUsecase(this._repository);

  Future<ApiResult<List<CommentEntity>>> call(String postId) {
    return _repository.getPostComments(postId);
  }
}
