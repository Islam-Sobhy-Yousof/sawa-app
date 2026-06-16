part of 'scanner_cubit.dart';

abstract class ScannerState {
  const ScannerState();
}

class ScannerIdle extends ScannerState {}

class ScannerProcessing extends ScannerState {}

class ScannerSuccess extends ScannerState {
  final bool isRedeem;
  final String? rewardTitle;
  final int? cost;

  const ScannerSuccess({
    this.isRedeem = false,
    this.rewardTitle,
    this.cost,
  });
}

class ScannerFailure extends ScannerState {
  final String message;
  const ScannerFailure(this.message);
}
