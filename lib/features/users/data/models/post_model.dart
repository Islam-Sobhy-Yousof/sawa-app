import 'package:sawa_app/features/users/domain/entities/post_entity.dart';

class PostModel extends PostEntity {
  const PostModel({
    required super.id,
    required super.userId,
    required super.partnerId,
    super.imageUrl,
    super.content,
    required super.likesCount,
    required super.commentsCount,
    super.ratingGiven,
    required super.createdAt,
    super.isLikedByMe = false,
  });

  factory PostModel.fromMap(Map<String, dynamic> map, {bool isLikedByMe = false}) {
    return PostModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      partnerId: map['partner_id'] as String,
      imageUrl: map['image_url'] as String?,
      content: map['content'] as String?,
      likesCount: map['likes_count'] as int? ?? 0,
      commentsCount: map['comments_count'] as int? ?? 0,
      ratingGiven: (map['rating_given'] as num?)?.toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
      isLikedByMe: isLikedByMe,
    );
  }
}
