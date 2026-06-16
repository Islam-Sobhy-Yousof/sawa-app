part of 'user_home_cubit.dart';

abstract class UserHomeState {
  const UserHomeState();
}

class UserHomeInitial extends UserHomeState {}

class UserHomeLoading extends UserHomeState {}

class UserHomeLoaded extends UserHomeState {
  final UserEntity currentUser;
  final List<PartnerEntity> partners;

  const UserHomeLoaded({
    required this.currentUser,
    required this.partners,
  });
}

class UserHomeError extends UserHomeState {
  final String message;
  const UserHomeError({required this.message});
}
