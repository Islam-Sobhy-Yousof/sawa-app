import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/entities/comment_entity.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class AddCommentUsecase {
  final UserHomeRepository _repository;

  AddCommentUsecase(this._repository);

  Future<ApiResult<CommentEntity>> call({
    required String postId,
    required String content,
  }) {
    return _repository.addComment(postId: postId, content: content);
  }
}
