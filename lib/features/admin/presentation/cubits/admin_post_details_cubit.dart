import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/entities/comment_entity.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/domain/usecases/delete_comment_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/get_post_comments_usecase.dart';

part 'admin_post_details_state.dart';

class AdminPostDetailsCubit extends Cubit<AdminPostDetailsState> {
  final GetPostCommentsUsecase _getPostComments;
  final DeleteCommentUsecase _deleteComment;

  AdminPostDetailsCubit(
    this._getPostComments,
    this._deleteComment,
  ) : super(AdminPostDetailsInitial());

  Future<void> loadComments(PostEntity post) async {
    emit(AdminPostDetailsLoading());

    final result = await _getPostComments(post.id);
    if (result is Success<List<CommentEntity>>) {
      emit(AdminPostDetailsLoaded(post: post, comments: result.data));
    } else if (result is Failure<List<CommentEntity>>) {
      emit(AdminPostDetailsError(result.apiErrorModel.message));
    }
  }

  Future<void> deleteComment(String commentId) async {
    final current = state;
    if (current is! AdminPostDetailsLoaded) return;

    // Optimistic update
    final updatedComments =
        current.comments.where((c) => c.id != commentId).toList();
    emit(AdminPostDetailsLoaded(post: current.post, comments: updatedComments));

    await _deleteComment(commentId);
  }
}
