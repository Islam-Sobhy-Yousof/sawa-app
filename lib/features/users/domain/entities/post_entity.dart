class PostEntity {
  final String id;
  final String userId;
  final String partnerId;
  final String? imageUrl;
  final String? content;
  final int likesCount;
  final int commentsCount;
  final double? ratingGiven;
  final DateTime createdAt;
  final bool isLikedByMe;

  const PostEntity({
    required this.id,
    required this.userId,
    required this.partnerId,
    this.imageUrl,
    this.content,
    required this.likesCount,
    required this.commentsCount,
    this.ratingGiven,
    required this.createdAt,
    this.isLikedByMe = false,
  });

  PostEntity copyWith({
    int? likesCount,
    int? commentsCount,
    bool? isLikedByMe,
  }) {
    return PostEntity(
      id: id,
      userId: userId,
      partnerId: partnerId,
      imageUrl: imageUrl,
      content: content,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      ratingGiven: ratingGiven,
      createdAt: createdAt,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
    );
  }
}
