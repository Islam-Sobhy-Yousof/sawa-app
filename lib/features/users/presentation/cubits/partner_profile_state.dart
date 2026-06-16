part of 'partner_profile_cubit.dart';

abstract class PartnerProfileState {
  const PartnerProfileState();
}

class PartnerProfileInitial extends PartnerProfileState {}

class PartnerProfileLoading extends PartnerProfileState {}

class PartnerProfileLoaded extends PartnerProfileState {
  final PartnerEntity partner;
  final List<PostEntity> posts;

  const PartnerProfileLoaded({
    required this.partner,
    required this.posts,
  });

  PartnerProfileLoaded copyWith({
    PartnerEntity? partner,
    List<PostEntity>? posts,
  }) {
    return PartnerProfileLoaded(
      partner: partner ?? this.partner,
      posts: posts ?? this.posts,
    );
  }
}

class PartnerProfileError extends PartnerProfileState {
  final String message;
  const PartnerProfileError({required this.message});
}
