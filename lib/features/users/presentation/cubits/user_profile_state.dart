part of 'user_profile_cubit.dart';

abstract class UserProfileState {
  const UserProfileState();
}

class UserProfileInitial extends UserProfileState {}

class UserProfileLoading extends UserProfileState {}

class UserProfileLoaded extends UserProfileState {
  final UserEntity user;
  final List<PostEntity> posts;
  final int followingCount;

  const UserProfileLoaded({
    required this.user,
    required this.posts,
    required this.followingCount,
  });
}

class UserProfileError extends UserProfileState {
  final String message;
  const UserProfileError({required this.message});
}
