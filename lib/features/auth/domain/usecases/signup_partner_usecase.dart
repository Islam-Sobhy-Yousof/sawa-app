import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/core/usecase/usecase.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/params/signup_partner_params.dart';
import 'package:sawa_app/features/auth/domain/repositories/auth_repository.dart';

class SignupPartnerUsecase extends UseCase<ApiResult<UserEntity>, SignupPartnerParams> {
  final AuthRepository _authRepository;

  SignupPartnerUsecase(this._authRepository);

  @override
  Future<ApiResult<UserEntity>> call({SignupPartnerParams? params}) async {
    return await _authRepository.signupPartner(params!);
  }
}
