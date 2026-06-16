import 'package:sawa_app/features/users/domain/entities/comment_entity.dart';

class CommentModel extends CommentEntity {
  const CommentModel({
    required super.id,
    required super.postId,
    required super.userId,
    required super.content,
    required super.likesCount,
    required super.isLikedByMe,
    required super.createdAt,
    required super.authorFirstname,
    required super.authorLastname,
    super.authorAvatarPath,
  });

  factory CommentModel.fromMap(
    Map<String, dynamic> map, {
    bool isLikedByMe = false,
  }) {
    final profile = map['profiles'] as Map<String, dynamic>? ?? {};
    return CommentModel(
      id: map['id'] as String,
      postId: map['post_id'] as String,
      userId: map['user_id'] as String,
      content: map['content'] as String,
      likesCount: map['likes_count'] as int? ?? 0,
      isLikedByMe: isLikedByMe,
      createdAt: DateTime.parse(map['created_at'] as String),
      authorFirstname: profile['firstname'] as String? ?? '',
      authorLastname: profile['lastname'] as String? ?? '',
      authorAvatarPath: profile['avatar_path'] as String?,
    );
  }
}
