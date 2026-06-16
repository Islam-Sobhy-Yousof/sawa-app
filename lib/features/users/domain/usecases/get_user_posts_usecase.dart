import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class GetUserPostsUsecase {
  final UserHomeRepository _repository;
  GetUserPostsUsecase(this._repository);

  Future<ApiResult<List<PostEntity>>> call({required String userId}) =>
      _repository.getUserPosts(userId);
}
