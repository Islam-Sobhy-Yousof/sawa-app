import 'package:sawa_app/features/users/domain/entities/partner_entity.dart';

class PartnerModel extends PartnerEntity {
  const PartnerModel({
    required super.id,
    required super.firstname,
    required super.lastname,
    super.avatarPath,
    required super.rating,
    required super.followersCount,
    required super.isFollowing,
  });

  factory PartnerModel.fromMap(
    Map<String, dynamic> map, {
    bool isFollowing = false,
  }) {
    return PartnerModel(
      id: map['id'] as String,
      firstname: map['firstname'] as String,
      lastname: map['lastname'] as String? ?? '',
      avatarPath: map['avatar_path'] as String?,
      rating: (map['rating'] as num? ?? 0).toDouble(),
      followersCount: map['followers_count'] as int? ?? 0,
      isFollowing: isFollowing,
    );
  }
}
