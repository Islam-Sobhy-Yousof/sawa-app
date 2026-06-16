part of 'leaderboard_cubit.dart';

abstract class LeaderboardState {
  const LeaderboardState();
}

class LeaderboardInitial extends LeaderboardState {}

class LeaderboardLoading extends LeaderboardState {}

class LeaderboardLoaded extends LeaderboardState {
  final List<UserEntity> topUsers;
  const LeaderboardLoaded(this.topUsers);
}

class LeaderboardError extends LeaderboardState {
  final String message;
  const LeaderboardError(this.message);
}
