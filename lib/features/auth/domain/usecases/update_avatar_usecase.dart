import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/core/usecase/usecase.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/params/update_avatar_params.dart';
import 'package:sawa_app/features/auth/domain/repositories/auth_repository.dart';

class UpdateAvatarUsecase extends UseCase<ApiResult<UserEntity>, UpdateAvatarParams> {
  final AuthRepository _authRepository;

  UpdateAvatarUsecase(this._authRepository);

  @override
  Future<ApiResult<UserEntity>> call({UpdateAvatarParams? params}) async {
    return await _authRepository.updateAvatar(params!);
  }
}
