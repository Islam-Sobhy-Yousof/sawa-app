import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/repositories/auth_repository.dart';

class UpdatePasswordUsecase{
  final AuthRepository _repository;

  UpdatePasswordUsecase(this._repository);

  Future<ApiResult<void>> call(String newPassword) {
    return _repository.updatePassword(newPassword);
  }
}
