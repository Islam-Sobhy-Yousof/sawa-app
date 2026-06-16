part of 'reset_password_cubit.dart';

enum ResetPasswordStep { email, otp, newPassword }

sealed class ResetPasswordState {}

class ResetPasswordInitial extends ResetPasswordState {}

class ResetPasswordLoading extends ResetPasswordState {}

/// OTP was sent — show OTP input
class ResetPasswordOtpSent extends ResetPasswordState {}

/// OTP verified — show new password input
class ResetPasswordOtpVerified extends ResetPasswordState {}

/// Password updated successfully
class ResetPasswordSuccess extends ResetPasswordState {}

/// Error — carries which step to return to
class ResetPasswordError extends ResetPasswordState {
  final String message;
  final ResetPasswordStep step;
  ResetPasswordError(this.message, this.step);
}
