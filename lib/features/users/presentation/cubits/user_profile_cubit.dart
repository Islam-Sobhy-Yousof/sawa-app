import 'package:bloc/bloc.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';
import 'package:sawa_app/features/users/domain/usecases/get_user_posts_usecase.dart';

part 'user_profile_state.dart';

class UserProfileCubit extends Cubit<UserProfileState> {
  final GetCurrentUserUsecase _getCurrentUser;
  final GetUserPostsUsecase _getUserPosts;
  final UserHomeRepository _repo;

  UserProfileCubit(
    this._getCurrentUser,
    this._getUserPosts,
    this._repo,
  ) : super(UserProfileInitial());

  Future<void> load() async {
    emit(UserProfileLoading());

    final userResult = await _getCurrentUser.call();
    if (userResult is! Success<UserEntity?> || userResult.data == null) {
      emit(const UserProfileError(message: 'تعذر تحميل بيانات المستخدم'));
      return;
    }
    final user = userResult.data!;

    final results = await Future.wait([
      _getUserPosts.call(userId: user.id),
      _repo.getFollowingCount(user.id),
    ]);

    final postsResult = results[0] as ApiResult<List<PostEntity>>;
    final followingResult = results[1] as ApiResult<int>;

    final posts = postsResult is Success<List<PostEntity>>
        ? postsResult.data
        : <PostEntity>[];
    final followingCount =
        followingResult is Success<int> ? followingResult.data : 0;

    emit(UserProfileLoaded(
      user: user,
      posts: posts,
      followingCount: followingCount,
    ));
  }

  void updatePost(PostEntity updated) {
    if (state is! UserProfileLoaded) return;
    final loaded = state as UserProfileLoaded;
    emit(UserProfileLoaded(
      user: loaded.user,
      posts: loaded.posts
          .map((p) => p.id == updated.id ? updated : p)
          .toList(),
      followingCount: loaded.followingCount,
    ));
  }
}
