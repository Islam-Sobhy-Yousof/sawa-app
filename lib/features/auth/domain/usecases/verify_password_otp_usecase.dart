import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/repositories/auth_repository.dart';

class VerifyPasswordOtpUsecase {
  final AuthRepository _repository;

  VerifyPasswordOtpUsecase(this._repository);

  Future<ApiResult<void>> call({
    required String email,
    required String otp,
  }) {
    return _repository.verifyPasswordOtp(email: email, otp: otp);
  }
}
