part of 'users_list_cubit.dart';

abstract class UsersListState {
  const UsersListState();
}

class UsersListInitial extends UsersListState {}

class UsersListLoading extends UsersListState {}

class UsersListLoaded extends UsersListState {
  final UserEntity currentUser;
  final List<UserEntity> users;

  const UsersListLoaded({
    required this.currentUser,
    required this.users,
  });
}

class UsersListError extends UsersListState {
  final String message;
  const UsersListError({required this.message});
}
