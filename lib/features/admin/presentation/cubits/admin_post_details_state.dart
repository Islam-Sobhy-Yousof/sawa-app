part of 'admin_post_details_cubit.dart';

sealed class AdminPostDetailsState {}

class AdminPostDetailsInitial extends AdminPostDetailsState {}

class AdminPostDetailsLoading extends AdminPostDetailsState {}

class AdminPostDetailsLoaded extends AdminPostDetailsState {
  final PostEntity post;
  final List<CommentEntity> comments;

  AdminPostDetailsLoaded({required this.post, required this.comments});
}

class AdminPostDetailsError extends AdminPostDetailsState {
  final String message;
  AdminPostDetailsError(this.message);
}
