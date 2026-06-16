import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/core/usecase/usecase.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/params/login_params.dart';
import 'package:sawa_app/features/auth/domain/repositories/auth_repository.dart';

class LoginUsecase extends UseCase<ApiResult<UserEntity>, LoginParams> {
  final AuthRepository _authRepository;

  LoginUsecase(this._authRepository);

  @override
  Future<ApiResult<UserEntity>> call({LoginParams? params}) async {
    return await _authRepository.login(params!);
  }
}
