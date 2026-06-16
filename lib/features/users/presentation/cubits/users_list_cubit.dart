import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:sawa_app/features/users/domain/params/toggle_user_follow_params.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';
import 'package:sawa_app/features/users/domain/usecases/get_active_users_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/toggle_user_follow_usecase.dart';

part 'users_list_state.dart';

class UsersListCubit extends Cubit<UsersListState> {
  final GetActiveUsersUsecase _getActiveUsers;
  final ToggleUserFollowUsecase _toggleFollow;
  final GetCurrentUserUsecase _getCurrentUser;
  final UserHomeRepository _repo;

  List<UserEntity> _allUsers = [];
  UserEntity? _currentUser;
  Timer? _debounce;

  UsersListCubit(
    this._getActiveUsers,
    this._toggleFollow,
    this._getCurrentUser,
    this._repo,
  ) : super(UsersListInitial());

  Future<void> load() async {
    emit(UsersListLoading());

    final userResult = await _getCurrentUser.call();
    if (userResult is! Success<UserEntity?> || userResult.data == null) {
      emit(const UsersListError(message: 'تعذر تحميل بيانات المستخدم'));
      return;
    }
    _currentUser = userResult.data!;

    final usersResult = await _getActiveUsers.call();
    if (usersResult is Failure<List<UserEntity>>) {
      emit(UsersListError(message: usersResult.apiErrorModel.message));
      return;
    }

    final followedResult = await _repo.getFollowedUserIds();
    final followedIds = followedResult is Success<Set<String>>
        ? followedResult.data
        : <String>{};

    final users = (usersResult as Success<List<UserEntity>>).data;
    _allUsers = users
        .map((u) => u.copyWith(isFollowing: followedIds.contains(u.id)))
        .toList();

    emit(UsersListLoaded(currentUser: _currentUser!, users: _allUsers));
  }

  void search(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (_currentUser == null) return;
      final lower = query.trim().toLowerCase();
      if (lower.isEmpty) {
        emit(UsersListLoaded(currentUser: _currentUser!, users: _allUsers));
        return;
      }
      final filtered = _allUsers
          .where((u) =>
              u.firstname.toLowerCase().contains(lower) ||
              u.lastname.toLowerCase().contains(lower))
          .toList();
      emit(UsersListLoaded(currentUser: _currentUser!, users: filtered));
    });
  }

  void syncFollow({required String userId, required bool isFollowing}) {
    _allUsers = _allUsers.map((u) {
      if (u.id != userId) return u;
      return u.copyWith(isFollowing: isFollowing);
    }).toList();

    if (state is UsersListLoaded) {
      final current = state as UsersListLoaded;
      final updated = current.users.map((u) {
        if (u.id != userId) return u;
        return u.copyWith(isFollowing: isFollowing);
      }).toList();
      emit(UsersListLoaded(currentUser: current.currentUser, users: updated));
    }
  }

  Future<void> toggleFollow(String userId) async {
    if (state is! UsersListLoaded) return;
    final loaded = state as UsersListLoaded;

    final user = loaded.users.firstWhere((u) => u.id == userId);
    final nowFollowing = !user.isFollowing;

    _applyFollowChange(userId, nowFollowing);

    final result = await _toggleFollow.call(
      params: ToggleUserFollowParams(
        userId: userId,
        currentlyFollowing: user.isFollowing,
      ),
    );

    if (result is Failure) {
      _applyFollowChange(userId, user.isFollowing);
    }
  }

  void _applyFollowChange(String userId, bool isFollowing) {
    _allUsers = _allUsers.map((u) {
      if (u.id != userId) return u;
      return u.copyWith(isFollowing: isFollowing);
    }).toList();

    if (state is UsersListLoaded) {
      final currentList = (state as UsersListLoaded).users;
      final updatedList = currentList.map((u) {
        if (u.id != userId) return u;
        return u.copyWith(isFollowing: isFollowing);
      }).toList();
      emit(UsersListLoaded(
          currentUser: (state as UsersListLoaded).currentUser,
          users: updatedList));
    }
  }
}
