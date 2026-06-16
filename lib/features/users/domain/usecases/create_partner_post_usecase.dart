import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class CreatePartnerPostUsecase {
  final UserHomeRepository _repository;

  CreatePartnerPostUsecase(this._repository);

  Future<ApiResult<PostEntity>> call({
    required String content,
    String? imagePath,
  }) {
    return _repository.createPartnerPost(
      content: content,
      imagePath: imagePath,
    );
  }
}
