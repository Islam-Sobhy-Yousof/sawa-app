part of 'partner_home_cubit.dart';

abstract class PartnerHomeState {
  const PartnerHomeState();
}

class PartnerHomeInitial extends PartnerHomeState {}

class PartnerHomeLoading extends PartnerHomeState {}

class PartnerHomeLoaded extends PartnerHomeState {
  final PartnerEntity partner;
  final List<PostEntity> posts;

  const PartnerHomeLoaded({required this.partner, required this.posts});
}

class PartnerHomeError extends PartnerHomeState {
  final String message;
  const PartnerHomeError({required this.message});
}
