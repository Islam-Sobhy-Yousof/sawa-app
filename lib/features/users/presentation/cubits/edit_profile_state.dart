part of 'edit_profile_cubit.dart';

sealed class EditProfileState {
  const EditProfileState();
}

class EditProfileInitial extends EditProfileState {}

class EditProfileLoading extends EditProfileState {}

class EditProfileLoaded extends EditProfileState {
  final UserEntity user;
  const EditProfileLoaded({required this.user});
}

class EditProfileSaving extends EditProfileState {}

class EditProfileSaved extends EditProfileState {
  final UserEntity user;
  const EditProfileSaved({required this.user});
}

class EditProfileError extends EditProfileState {
  final String message;
  const EditProfileError(this.message);
}
