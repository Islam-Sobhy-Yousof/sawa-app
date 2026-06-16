part of 'post_details_cubit.dart';

sealed class PostDetailsState {}

class PostDetailsInitial extends PostDetailsState {}

class PostDetailsLoading extends PostDetailsState {}

class PostDetailsLoaded extends PostDetailsState {
  final PostEntity post;
  final List<CommentEntity> comments;
  final String currentUserId;

  PostDetailsLoaded({
    required this.post,
    required this.comments,
    required this.currentUserId,
  });
}

class PostDetailsAddingComment extends PostDetailsState {
  final PostEntity post;
  final List<CommentEntity> comments;
  final String currentUserId;

  PostDetailsAddingComment({
    required this.post,
    required this.comments,
    required this.currentUserId,
  });
}

class PostDetailsError extends PostDetailsState {
  final String message;
  PostDetailsError(this.message);
}
