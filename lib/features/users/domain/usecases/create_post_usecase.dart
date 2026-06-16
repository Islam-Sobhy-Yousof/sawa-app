import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class CreatePostUsecase {
  final UserHomeRepository _repository;

  CreatePostUsecase(this._repository);

  Future<ApiResult<PostEntity>> call({
    required String partnerId,
    required String content,
    required double rating,
    String? imagePath,
  }) {
    return _repository.createPost(
      partnerId: partnerId,
      content: content,
      rating: rating,
      imagePath: imagePath,
    );
  }
}
