import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/params/update_profile_params.dart';
import 'package:sawa_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:sawa_app/features/auth/domain/usecases/update_profile_usecase.dart';

part 'edit_profile_state.dart';

class EditProfileCubit extends Cubit<EditProfileState> {
  final GetCurrentUserUsecase _getCurrentUser;
  final UpdateProfileUsecase _updateProfile;

  EditProfileCubit(this._getCurrentUser, this._updateProfile)
      : super(EditProfileInitial());

  Future<void> load() async {
    emit(EditProfileLoading());
    final result = await _getCurrentUser.call();
    if (result is Success<UserEntity?> && result.data != null) {
      emit(EditProfileLoaded(user: result.data!));
    } else {
      emit(const EditProfileError('تعذر تحميل بيانات الحساب'));
    }
  }

  Future<void> save({
    required String firstname,
    required String lastname,
    required String phone,
    required String city,
    String? avatarPath,
  }) async {
    final current = state;
    if (current is! EditProfileLoaded) return;

    emit(EditProfileSaving());

    final result = await _updateProfile.call(UpdateProfileParams(
      userId: current.user.id,
      firstname: firstname,
      lastname: lastname,
      phone: phone,
      city: city,
      avatarPath: avatarPath,
    ));

    if (result is Success<UserEntity>) {
      emit(EditProfileSaved(user: result.data));
    } else if (result is Failure<UserEntity>) {
      emit(EditProfileError(result.apiErrorModel.message));
    }
  }
}
