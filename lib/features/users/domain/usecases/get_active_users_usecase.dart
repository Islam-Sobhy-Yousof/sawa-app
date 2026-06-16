import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

class GetActiveUsersUsecase {
  final UserHomeRepository _repository;
  GetActiveUsersUsecase(this._repository);

  Future<ApiResult<List<UserEntity>>> call() => _repository.getActiveUsers();
}
