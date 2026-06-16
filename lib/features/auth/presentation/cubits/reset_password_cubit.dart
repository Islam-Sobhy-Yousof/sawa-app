import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:sawa_app/features/auth/domain/usecases/update_password_usecase.dart';
import 'package:sawa_app/features/auth/domain/usecases/verify_password_otp_usecase.dart';

part 'reset_password_state.dart';

class ResetPasswordCubit extends Cubit<ResetPasswordState> {
  final ResetPasswordUsecase _resetPassword;
  final VerifyPasswordOtpUsecase _verifyOtp;
  final UpdatePasswordUsecase _updatePassword;

  String _email = '';

  ResetPasswordCubit(
    this._resetPassword,
    this._verifyOtp,
    this._updatePassword,
  ) : super(ResetPasswordInitial());

  Future<void> sendOtp(String email) async {
    _email = email;
    emit(ResetPasswordLoading());
    final result = await _resetPassword(email);
    if (result is Success<void>) {
      emit(ResetPasswordOtpSent());
    } else if (result is Failure<void>) {
      emit(ResetPasswordError(result.apiErrorModel.message, ResetPasswordStep.email));
    }
  }

  Future<void> verifyOtp(String otp) async {
    emit(ResetPasswordLoading());
    final result = await _verifyOtp(email: _email, otp: otp);
    if (result is Success<void>) {
      emit(ResetPasswordOtpVerified());
    } else if (result is Failure<void>) {
      emit(ResetPasswordError(result.apiErrorModel.message, ResetPasswordStep.otp));
    }
  }

  Future<void> updatePassword(String newPassword) async {
    emit(ResetPasswordLoading());
    final result = await _updatePassword(newPassword);
    if (result is Success<void>) {
      emit(ResetPasswordSuccess());
    } else if (result is Failure<void>) {
      emit(ResetPasswordError(result.apiErrorModel.message, ResetPasswordStep.newPassword));
    }
  }
}
