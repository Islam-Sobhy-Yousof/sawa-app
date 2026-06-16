import 'package:bloc/bloc.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/entities/partner_entity.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/domain/params/toggle_follow_params.dart';
import 'package:sawa_app/features/users/domain/usecases/get_partner_by_id_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/get_partner_posts_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/toggle_follow_usecase.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

part 'partner_profile_state.dart';

class PartnerProfileCubit extends Cubit<PartnerProfileState> {
  final GetPartnerByIdUsecase _getPartnerById;
  final GetPartnerPostsUsecase _getPartnerPosts;
  final ToggleFollowUsecase _toggleFollow;
  final UserHomeRepository _repo;

  String? _partnerId;

  PartnerProfileCubit(
    this._getPartnerById,
    this._getPartnerPosts,
    this._toggleFollow,
    this._repo,
  ) : super(PartnerProfileInitial());

  Future<void> load(String partnerId) async {
    _partnerId = partnerId;
    emit(PartnerProfileLoading());

    final results = await Future.wait([
      _getPartnerById.call(partnerId: partnerId),
      _getPartnerPosts.call(partnerId: partnerId),
      _repo.isFollowingPartner(partnerId),
    ]);

    final profileResult = results[0] as ApiResult<PartnerEntity>;
    final postsResult = results[1] as ApiResult<List<PostEntity>>;
    final followResult = results[2] as ApiResult<bool>;

    if (profileResult is Failure<PartnerEntity>) {
      emit(PartnerProfileError(
          message: (profileResult).apiErrorModel.message));
      return;
    }

    final partner = (profileResult as Success<PartnerEntity>).data;
    final posts = postsResult is Success<List<PostEntity>>
        ? postsResult.data
        : <PostEntity>[];
    final isFollowing =
        followResult is Success<bool> ? followResult.data : false;

    emit(PartnerProfileLoaded(
      partner: partner.copyWith(isFollowing: isFollowing),
      posts: posts,
    ));
  }

  Future<void> toggleFollow() async {
    if (state is! PartnerProfileLoaded) return;
    final loaded = state as PartnerProfileLoaded;
    final partner = loaded.partner;
    final nowFollowing = !partner.isFollowing;
    final delta = nowFollowing ? 1 : -1;

    // Optimistic update
    emit(loaded.copyWith(
      partner: partner.copyWith(
        isFollowing: nowFollowing,
        followersCount: (partner.followersCount + delta).clamp(0, 999999),
      ),
    ));

    final result = await _toggleFollow.call(
      params: ToggleFollowParams(
        partnerId: partner.id,
        currentlyFollowing: partner.isFollowing,
      ),
    );

    if (result is Failure) {
      // Revert on error
      emit(loaded.copyWith(partner: partner));
    }
  }

  Future<void> reload() async {
    if (_partnerId != null) await load(_partnerId!);
  }

  void updatePost(PostEntity updated) {
    if (state is! PartnerProfileLoaded) return;
    final loaded = state as PartnerProfileLoaded;
    emit(loaded.copyWith(
      posts: loaded.posts
          .map((p) => p.id == updated.id ? updated : p)
          .toList(),
    ));
  }
}
