part of 'admin_partner_profile_cubit.dart';

sealed class AdminPartnerProfileState {}

class AdminPartnerProfileInitial extends AdminPartnerProfileState {}

class AdminPartnerProfileLoading extends AdminPartnerProfileState {}

class AdminPartnerProfileLoaded extends AdminPartnerProfileState {
  final PartnerEntity partner;
  final List<PostEntity> posts;

  AdminPartnerProfileLoaded({required this.partner, required this.posts});
}

class AdminPartnerProfileError extends AdminPartnerProfileState {
  final String message;
  AdminPartnerProfileError({required this.message});
}
