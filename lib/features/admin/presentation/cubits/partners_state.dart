part of 'partners_cubit.dart';

@immutable
sealed class PartnersState {}

final class PartnersInitial extends PartnersState {}

final class PartnersLoading extends PartnersState {}

final class PartnersLoaded extends PartnersState {
  final List<UserEntity> partners;
  PartnersLoaded({required this.partners});
}

final class PartnersError extends PartnersState {
  final String message;
  PartnersError({required this.message});
}
