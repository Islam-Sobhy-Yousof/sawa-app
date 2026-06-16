import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/redeem_reward_usecase.dart';

part 'rewards_state.dart';

class RewardsCubit extends Cubit<RewardsState> {
  final GetCurrentUserUsecase _getCurrentUser;
  final RedeemRewardUsecase _redeemReward;

  RewardsCubit(this._getCurrentUser, this._redeemReward)
      : super(RewardsInitial());

  Future<void> load() async {
    emit(RewardsLoading());
    final result = await _getCurrentUser.call();
    if (result is Success<UserEntity?> && result.data != null) {
      emit(RewardsLoaded(points: result.data!.points));
    } else if (result is Failure<UserEntity?>) {
      emit(RewardsError(result.apiErrorModel.message));
    } else {
      emit(const RewardsError('تعذر تحميل البيانات'));
    }
  }

  Future<void> redeem({required int cost, required String rewardTitle}) async {
    final current = state;
    if (current is! RewardsLoaded) return;

    emit(RewardsRedeeming(points: current.points));
    final result = await _redeemReward.call(cost: cost);

    if (result is Success<int>) {
      emit(RewardsRedeemSuccess(
        newPoints: result.data,
        rewardTitle: rewardTitle,
      ));
    } else if (result is Failure<int>) {
      emit(RewardsRedeemFailure(
        points: current.points,
        message: result.apiErrorModel.message,
      ));
    }
  }

  void restoreLoaded(int points) => emit(RewardsLoaded(points: points));
}
