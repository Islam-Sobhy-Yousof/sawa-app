class CommentEntity {
  final String id;
  final String postId;
  final String userId;
  final String content;
  final int likesCount;
  final bool isLikedByMe;
  final DateTime createdAt;
  final String authorFirstname;
  final String authorLastname;
  final String? authorAvatarPath;

  const CommentEntity({
    required this.id,
    required this.postId,
    required this.userId,
    required this.content,
    required this.likesCount,
    required this.isLikedByMe,
    required this.createdAt,
    required this.authorFirstname,
    required this.authorLastname,
    this.authorAvatarPath,
  });

  CommentEntity copyWith({bool? isLikedByMe, int? likesCount}) {
    return CommentEntity(
      id: id,
      postId: postId,
      userId: userId,
      content: content,
      likesCount: likesCount ?? this.likesCount,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      createdAt: createdAt,
      authorFirstname: authorFirstname,
      authorLastname: authorLastname,
      authorAvatarPath: authorAvatarPath,
    );
  }
}
