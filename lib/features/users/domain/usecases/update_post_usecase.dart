import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class UpdatePostUsecase {
  final UserHomeRepository _repository;

  UpdatePostUsecase(this._repository);

  Future<ApiResult<PostEntity>> call({
    required String postId,
    required String content,
    String? imagePath,
    bool removeImage = false,
  }) {
    return _repository.updatePost(
      postId: postId,
      content: content,
      imagePath: imagePath,
      removeImage: removeImage,
    );
  }
}
