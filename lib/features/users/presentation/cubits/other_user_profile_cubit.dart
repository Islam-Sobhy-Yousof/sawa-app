import 'package:bloc/bloc.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/domain/params/toggle_user_follow_params.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';
import 'package:sawa_app/features/users/domain/usecases/get_user_posts_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/toggle_user_follow_usecase.dart';

part 'other_user_profile_state.dart';

class OtherUserProfileCubit extends Cubit<OtherUserProfileState> {
  final GetUserPostsUsecase _getUserPosts;
  final ToggleUserFollowUsecase _toggleFollow;
  final UserHomeRepository _repo;

  UserEntity? _user;
  String? _userId;

  OtherUserProfileCubit(
    this._getUserPosts,
    this._toggleFollow,
    this._repo,
  ) : super(OtherUserProfileInitial());

  Future<void> load(String userId) async {
    _userId = userId;
    emit(OtherUserProfileLoading());

    final userResult = await _repo.getUserById(userId);
    if (userResult is Failure<UserEntity>) {
      emit(OtherUserProfileError(
          message: userResult.apiErrorModel.message));
      return;
    }

    final postsResult = await _getUserPosts.call(userId: userId);
    if (postsResult is Failure<List<PostEntity>>) {
      emit(OtherUserProfileError(
          message: postsResult.apiErrorModel.message));
      return;
    }

    final followedResult = await _repo.getFollowedUserIds();
    final followedIds = followedResult is Success<Set<String>>
        ? followedResult.data
        : <String>{};

    _user = (userResult as Success<UserEntity>)
        .data
        .copyWith(isFollowing: followedIds.contains(userId));

    emit(OtherUserProfileLoaded(
      user: _user!,
      posts: (postsResult as Success<List<PostEntity>>).data,
    ));
  }

  Future<void> toggleFollow() async {
    if (state is! OtherUserProfileLoaded || _user == null) return;
    final loaded = state as OtherUserProfileLoaded;
    final wasFollowing = _user!.isFollowing;
    final nowFollowing = !wasFollowing;

    _user = _user!.copyWith(isFollowing: nowFollowing);
    emit(OtherUserProfileLoaded(user: _user!, posts: loaded.posts));

    final result = await _toggleFollow.call(
      params: ToggleUserFollowParams(
        userId: _user!.id,
        currentlyFollowing: wasFollowing,
      ),
    );

    if (result is Failure) {
      _user = _user!.copyWith(isFollowing: wasFollowing);
      emit(OtherUserProfileLoaded(user: _user!, posts: loaded.posts));
    }
  }

  Future<void> reload() async {
    if (_userId != null) await load(_userId!);
  }

  void updatePost(PostEntity updated) {
    if (state is! OtherUserProfileLoaded) return;
    final loaded = state as OtherUserProfileLoaded;
    emit(OtherUserProfileLoaded(
      user: loaded.user,
      posts: loaded.posts
          .map((p) => p.id == updated.id ? updated : p)
          .toList(),
    ));
  }
}
