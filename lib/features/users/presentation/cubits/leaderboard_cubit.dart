import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/users/domain/usecases/get_leaderboard_usecase.dart';

part 'leaderboard_state.dart';

class LeaderboardCubit extends Cubit<LeaderboardState> {
  final GetLeaderboardUsecase _getLeaderboard;

  LeaderboardCubit(this._getLeaderboard) : super(LeaderboardInitial());

  Future<void> load() async {
    emit(LeaderboardLoading());
    final result = await _getLeaderboard.call();
    if (result is Success<List<UserEntity>>) {
      emit(LeaderboardLoaded(result.data));
    } else if (result is Failure<List<UserEntity>>) {
      emit(LeaderboardError(result.apiErrorModel.message));
    }
  }
}
