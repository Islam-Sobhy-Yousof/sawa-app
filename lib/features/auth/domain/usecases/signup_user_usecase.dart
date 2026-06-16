import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/core/usecase/usecase.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/params/signup_user_params.dart';
import 'package:sawa_app/features/auth/domain/repositories/auth_repository.dart';

class SignupUserUsecase extends UseCase<ApiResult<UserEntity>, SignupUserParams> {
  final AuthRepository _authRepository;

  SignupUserUsecase(this._authRepository);

  @override
  Future<ApiResult<UserEntity>> call({SignupUserParams? params}) async {
    return await _authRepository.signupUser(params!);
  }
}
