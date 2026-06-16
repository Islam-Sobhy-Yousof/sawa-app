part of 'rewards_cubit.dart';

abstract class RewardsState {
  const RewardsState();
}

class RewardsInitial extends RewardsState {}

class RewardsLoading extends RewardsState {}

class RewardsLoaded extends RewardsState {
  final int points;
  const RewardsLoaded({required this.points});
}

class RewardsRedeeming extends RewardsState {
  final int points;
  const RewardsRedeeming({required this.points});
}

class RewardsRedeemSuccess extends RewardsState {
  final int newPoints;
  final String rewardTitle;
  const RewardsRedeemSuccess({required this.newPoints, required this.rewardTitle});
}

class RewardsRedeemFailure extends RewardsState {
  final int points;
  final String message;
  const RewardsRedeemFailure({required this.points, required this.message});
}

class RewardsError extends RewardsState {
  final String message;
  const RewardsError(this.message);
}
