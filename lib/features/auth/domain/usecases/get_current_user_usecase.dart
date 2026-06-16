import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/core/usecase/usecase.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUserUsecase extends UseCase<ApiResult<UserEntity?>, void> {
  final AuthRepository _authRepository;

  GetCurrentUserUsecase(this._authRepository);

  @override
  Future<ApiResult<UserEntity?>> call({void params}) async {
    return await _authRepository.getCurrentUser();
  }
}
