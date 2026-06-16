import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class GetPostByIdUsecase {
  final UserHomeRepository _repository;

  GetPostByIdUsecase(this._repository);

  Future<ApiResult<PostEntity>> call(String postId) {
    return _repository.getPostById(postId);
  }
}
