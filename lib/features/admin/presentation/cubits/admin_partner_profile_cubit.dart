import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/entities/partner_entity.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/domain/usecases/delete_post_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/get_partner_by_id_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/get_partner_posts_usecase.dart';

part 'admin_partner_profile_state.dart';

class AdminPartnerProfileCubit extends Cubit<AdminPartnerProfileState> {
  final GetPartnerByIdUsecase _getPartnerById;
  final GetPartnerPostsUsecase _getPartnerPosts;
  final DeletePostUsecase _deletePost;

  AdminPartnerProfileCubit(
    this._getPartnerById,
    this._getPartnerPosts,
    this._deletePost,
  ) : super(AdminPartnerProfileInitial());

  Future<void> load(String partnerId) async {
    emit(AdminPartnerProfileLoading());

    final results = await Future.wait([
      _getPartnerById.call(partnerId: partnerId),
      _getPartnerPosts.call(partnerId: partnerId),
    ]);

    final profileResult = results[0] as ApiResult<PartnerEntity>;
    final postsResult = results[1] as ApiResult<List<PostEntity>>;

    if (profileResult is Failure<PartnerEntity>) {
      emit(AdminPartnerProfileError(
          message: (profileResult).apiErrorModel.message));
      return;
    }

    final partner = (profileResult as Success<PartnerEntity>).data;
    final posts = postsResult is Success<List<PostEntity>>
        ? postsResult.data
        : <PostEntity>[];

    emit(AdminPartnerProfileLoaded(partner: partner, posts: posts));
  }

  Future<void> deletePost(String postId) async {
    final current = state;
    if (current is! AdminPartnerProfileLoaded) return;

    // Optimistic update
    final updatedPosts =
        current.posts.where((p) => p.id != postId).toList();
    emit(AdminPartnerProfileLoaded(
        partner: current.partner, posts: updatedPosts));

    await _deletePost(postId);
  }
}
