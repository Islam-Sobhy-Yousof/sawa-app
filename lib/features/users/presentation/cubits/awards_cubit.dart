import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/core/configs/assets/app_vectors.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/usecases/get_current_user_usecase.dart';

part 'awards_state.dart';

class AwardsCubit extends Cubit<AwardsState> {
  final GetCurrentUserUsecase _getCurrentUser;

  AwardsCubit(this._getCurrentUser) : super(AwardsInitial());

  Future<void> load() async {
    emit(AwardsLoading());
    final result = await _getCurrentUser.call();
    if (result is Success<UserEntity?> && result.data != null) {
      emit(AwardsLoaded(user: result.data!));
    } else if (result is Failure<UserEntity?>) {
      emit(AwardsError(message: result.apiErrorModel.message));
    } else {
      emit(const AwardsError(message: 'تعذر تحميل البيانات'));
    }
  }
}
