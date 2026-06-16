import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:sawa_app/features/users/domain/entities/partner_entity.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/domain/usecases/get_partner_by_id_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/get_partner_posts_usecase.dart';

part 'partner_home_state.dart';

class PartnerHomeCubit extends Cubit<PartnerHomeState> {
  final GetCurrentUserUsecase _getCurrentUser;
  final GetPartnerByIdUsecase _getPartnerById;
  final GetPartnerPostsUsecase _getPartnerPosts;

  PartnerHomeCubit(
    this._getCurrentUser,
    this._getPartnerById,
    this._getPartnerPosts,
  ) : super(PartnerHomeInitial());

  Future<void> load() async {
    emit(PartnerHomeLoading());

    final userResult = await _getCurrentUser.call();
    if (userResult is! Success<UserEntity?> || userResult.data == null) {
      emit(const PartnerHomeError(message: 'تعذر تحميل بيانات الحساب'));
      return;
    }
    final currentUser = userResult.data!;

    final results = await Future.wait([
      _getPartnerById.call(partnerId: currentUser.id),
      _getPartnerPosts.call(partnerId: currentUser.id),
    ]);

    final profileResult = results[0] as ApiResult<PartnerEntity>;
    final postsResult = results[1] as ApiResult<List<PostEntity>>;

    if (profileResult is Failure<PartnerEntity>) {
      emit(PartnerHomeError(
          message: (profileResult).apiErrorModel.message));
      return;
    }

    final partner =
        (profileResult as Success<PartnerEntity>).data;
    final posts = postsResult is Success<List<PostEntity>>
        ? postsResult.data
        : <PostEntity>[];

    emit(PartnerHomeLoaded(partner: partner, posts: posts));
  }
}
