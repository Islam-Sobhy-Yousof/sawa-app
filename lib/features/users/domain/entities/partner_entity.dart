class PartnerEntity {
  final String id;
  final String firstname;
  final String lastname;
  final String? avatarPath;
  final double rating;
  final int followersCount;
  final bool isFollowing;

  const PartnerEntity({
    required this.id,
    required this.firstname,
    required this.lastname,
    this.avatarPath,
    required this.rating,
    required this.followersCount,
    required this.isFollowing,
  });

  PartnerEntity copyWith({bool? isFollowing, int? followersCount}) {
    return PartnerEntity(
      id: id,
      firstname: firstname,
      lastname: lastname,
      avatarPath: avatarPath,
      rating: rating,
      followersCount: followersCount ?? this.followersCount,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }
}
