import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:sawa_app/features/users/domain/entities/comment_entity.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/domain/usecases/add_comment_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/get_post_by_id_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/get_post_comments_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/toggle_comment_like_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/toggle_post_like_usecase.dart';

part 'post_details_state.dart';

class PostDetailsCubit extends Cubit<PostDetailsState> {
  final GetPostByIdUsecase _getPostById;
  final GetPostCommentsUsecase _getPostComments;
  final AddCommentUsecase _addComment;
  final ToggleCommentLikeUsecase _toggleCommentLike;
  final TogglePostLikeUsecase _togglePostLike;
  final GetCurrentUserUsecase _getCurrentUser;

  PostDetailsCubit(
    this._getPostById,
    this._getPostComments,
    this._addComment,
    this._toggleCommentLike,
    this._togglePostLike,
    this._getCurrentUser,
  ) : super(PostDetailsInitial());

  Future<void> loadComments(PostEntity post) async {
    emit(PostDetailsLoading());

    final userResult = await _getCurrentUser(params: null);
    final currentUserId = userResult is Success<UserEntity?>
        ? (userResult.data?.id ?? '')
        : '';

    // Fetch fresh post data so likes_count is always up-to-date
    final postResult = await _getPostById(post.id);
    final freshPost = postResult is Success<PostEntity>
        ? postResult.data
        : post;

    final result = await _getPostComments(post.id);
    if (result is Success<List<CommentEntity>>) {
      emit(PostDetailsLoaded(
        post: freshPost,
        comments: result.data,
        currentUserId: currentUserId,
      ));
    } else if (result is Failure<List<CommentEntity>>) {
      emit(PostDetailsError(result.apiErrorModel.message));
    }
  }

  Future<void> addComment(String content) async {
    final current = state;
    if (current is! PostDetailsLoaded) return;

    emit(PostDetailsAddingComment(
      post: current.post,
      comments: current.comments,
      currentUserId: current.currentUserId,
    ));

    final result =
        await _addComment(postId: current.post.id, content: content);
    if (result is Success<CommentEntity>) {
      emit(PostDetailsLoaded(
        post: current.post.copyWith(
          commentsCount: current.post.commentsCount + 1,
        ),
        comments: [...current.comments, result.data],
        currentUserId: current.currentUserId,
      ));
    } else {
      emit(PostDetailsLoaded(
        post: current.post,
        comments: current.comments,
        currentUserId: current.currentUserId,
      ));
    }
  }

  void toggleCommentLike(String commentId) {
    final current = state;
    if (current is! PostDetailsLoaded) return;

    final comment = current.comments.firstWhere((c) => c.id == commentId);
    final wasLiked = comment.isLikedByMe;

    final updated = current.comments.map((c) {
      if (c.id == commentId) {
        return c.copyWith(
          isLikedByMe: !wasLiked,
          likesCount: wasLiked ? c.likesCount - 1 : c.likesCount + 1,
        );
      }
      return c;
    }).toList();

    emit(PostDetailsLoaded(
      post: current.post,
      comments: updated,
      currentUserId: current.currentUserId,
    ));

    // Fire-and-forget — DB trigger handles likes_count
    _toggleCommentLike(commentId: commentId, isCurrentlyLiked: wasLiked);
  }

  void togglePostLike() {
    final current = state;
    if (current is! PostDetailsLoaded) return;

    final wasLiked = current.post.isLikedByMe;
    final updatedPost = current.post.copyWith(
      isLikedByMe: !wasLiked,
      likesCount: wasLiked
          ? current.post.likesCount - 1
          : current.post.likesCount + 1,
    );

    emit(PostDetailsLoaded(
      post: updatedPost,
      comments: current.comments,
      currentUserId: current.currentUserId,
    ));

    // Await result and revert optimistic update on failure
    _togglePostLike(postId: current.post.id, isCurrentlyLiked: wasLiked)
        .then((result) {
      if (result is Failure) {
        final s = state;
        if (s is PostDetailsLoaded) {
          emit(PostDetailsLoaded(
            post: s.post.copyWith(
              isLikedByMe: wasLiked,
              likesCount: wasLiked
                  ? s.post.likesCount + 1
                  : s.post.likesCount - 1,
            ),
            comments: s.comments,
            currentUserId: s.currentUserId,
          ));
        }
      }
    });
  }
}
