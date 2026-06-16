import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class GetPartnerPostsUsecase {
  final UserHomeRepository _repository;
  GetPartnerPostsUsecase(this._repository);

  Future<ApiResult<List<PostEntity>>> call({required String partnerId}) =>
      _repository.getPartnerPosts(partnerId);
}
