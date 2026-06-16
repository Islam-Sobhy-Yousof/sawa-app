import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class DeletePostUsecase {
  final UserHomeRepository _repository;

  DeletePostUsecase(this._repository);

  Future<ApiResult<void>> call(String postId) {
    return _repository.deletePost(postId);
  }
}
