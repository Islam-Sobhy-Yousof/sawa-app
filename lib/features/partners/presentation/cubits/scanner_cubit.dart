import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/usecases/award_points_to_user_usecase.dart';

part 'scanner_state.dart';

class ScannerCubit extends Cubit<ScannerState> {
  final AwardPointsToUserUsecase _awardPoints;

  ScannerCubit(this._awardPoints) : super(ScannerIdle());

  Future<void> processQrCode(String scannedData) async {
    if (state is ScannerProcessing) return;
    emit(ScannerProcessing());
    
    // Check if it's a redeem code
    if (scannedData.startsWith('redeem:')) {
      final parts = scannedData.split(':');
      if (parts.length >= 4) {
        final userId = parts[1];
        final costStr = parts[2];
        final cost = int.tryParse(costStr) ?? 0;
        final rewardTitle = parts.sublist(3).join(':');

        if (cost <= 0) {
          emit(const ScannerFailure('بيانات الباركود غير صالحة'));
          return;
        }

        final result = await _awardPoints.call(
          userId: userId,
          points: -cost, // Deduct points
        );

        if (result is Success<void>) {
          emit(ScannerSuccess(isRedeem: true, rewardTitle: rewardTitle, cost: cost));
        } else if (result is Failure<void>) {
          emit(ScannerFailure(result.apiErrorModel.message));
        }
        return;
      }
    }

    // Normal scan to award points
    final result = await _awardPoints.call(
      userId: scannedData,
      points: 100,
    );
    if (result is Success<void>) {
      emit(ScannerSuccess());
    } else if (result is Failure<void>) {
      emit(ScannerFailure(result.apiErrorModel.message));
    }
  }

  void reset() => emit(ScannerIdle());
}

