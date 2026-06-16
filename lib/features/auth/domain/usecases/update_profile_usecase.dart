import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/params/update_profile_params.dart';
import 'package:sawa_app/features/auth/domain/repositories/auth_repository.dart';

class UpdateProfileUsecase {
  final AuthRepository _repository;

  UpdateProfileUsecase(this._repository);

  Future<ApiResult<UserEntity>> call(UpdateProfileParams params) {
    return _repository.updateProfile(params);
  }
}
