part of 'other_user_profile_cubit.dart';

abstract class OtherUserProfileState {
  const OtherUserProfileState();
}

class OtherUserProfileInitial extends OtherUserProfileState {}

class OtherUserProfileLoading extends OtherUserProfileState {}

class OtherUserProfileLoaded extends OtherUserProfileState {
  final UserEntity user;
  final List<PostEntity> posts;

  const OtherUserProfileLoaded({
    required this.user,
    required this.posts,
  });
}

class OtherUserProfileError extends OtherUserProfileState {
  final String message;
  const OtherUserProfileError({required this.message});
}
