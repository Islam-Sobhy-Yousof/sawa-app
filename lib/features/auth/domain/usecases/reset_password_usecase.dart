import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/repositories/auth_repository.dart';

class ResetPasswordUsecase {
  final AuthRepository _repository;

  ResetPasswordUsecase(this._repository);

  Future<ApiResult<void>> call(String email) {
    return _repository.resetPassword(email);
  }
}
