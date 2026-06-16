part of 'partners_management_cubit.dart';

@immutable
sealed class PartnersManagementState {}

final class PartnersManagementInitial extends PartnersManagementState {}

final class PartnersManagementLoading extends PartnersManagementState {}

final class PartnersManagementLoaded extends PartnersManagementState {
  final List<UserEntity> partners;
  final Set<String> processingIds;
  PartnersManagementLoaded({required this.partners, required this.processingIds});
}

final class PartnersManagementError extends PartnersManagementState {
  final String message;
  PartnersManagementError({required this.message});
}

final class PartnersManagementActionError extends PartnersManagementState {
  final String message;
  final List<UserEntity> partners;
  final Set<String> processingIds;
  PartnersManagementActionError({
    required this.message,
    required this.partners,
    required this.processingIds,
  });
}
