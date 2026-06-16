import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/admin/domain/params/get_users_params.dart';
import 'package:sawa_app/features/admin/domain/usecases/get_users_usecase.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';

part 'users_state.dart';

class UsersCubit extends Cubit<UsersState> {
  final GetUsersUsecase _getUsersUsecase;
  Timer? _debounce;

  UsersCubit(this._getUsersUsecase) : super(UsersInitial());

  Future<void> loadUsers({String? query}) async {
    emit(UsersLoading());
    final result = await _getUsersUsecase.call(
      params: GetUsersParams(query: query),
    );
    if (result is Success<List<UserEntity>>) {
      emit(UsersLoaded(users: result.data));
    } else if (result is Failure<List<UserEntity>>) {
      emit(UsersError(message: result.apiErrorModel.message));
    }
  }

  void search(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      loadUsers(query: query.isEmpty ? null : query);
    });
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
