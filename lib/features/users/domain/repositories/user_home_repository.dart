import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/users/domain/entities/comment_entity.dart';
import 'package:sawa_app/features/users/domain/entities/partner_entity.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';

abstract class UserHomeRepository {
  Future<ApiResult<List<PartnerEntity>>> getActivePartners();
  Future<ApiResult<PartnerEntity>> getPartnerById(String partnerId);
  Future<ApiResult<PostEntity>> getPostById(String postId);
  Future<ApiResult<List<PostEntity>>> getPartnerPosts(String partnerId);
  Future<ApiResult<List<PostEntity>>> getUserPosts(String userId);
  Future<ApiResult<int>> getFollowingCount(String userId);
  Future<ApiResult<Set<String>>> getFollowedPartnerIds();
  Future<ApiResult<bool>> isFollowingPartner(String partnerId);
  Future<ApiResult<void>> followPartner(String partnerId);
  Future<ApiResult<void>> unfollowPartner(String partnerId);
  Future<ApiResult<PostEntity>> createPost({
    required String partnerId,
    required String content,
    required double rating,
    String? imagePath,
  });
  Future<ApiResult<void>> addPoints({
    required String userId,
    required int points,
  });
  Future<ApiResult<List<CommentEntity>>> getPostComments(String postId);
  Future<ApiResult<CommentEntity>> addComment({
    required String postId,
    required String content,
  });
  Future<ApiResult<void>> toggleCommentLike({
    required String commentId,
    required bool isCurrentlyLiked,
  });
  Future<ApiResult<void>> deletePost(String postId);
  Future<ApiResult<void>> deleteComment(String commentId);
  Future<ApiResult<PostEntity>> createPartnerPost({
    required String content,
    String? imagePath,
  });
  Future<ApiResult<PostEntity>> updatePost({
    required String postId,
    required String content,
    String? imagePath,
    bool removeImage = false,
  });
  Future<ApiResult<List<UserEntity>>> getLeaderboard();
  Future<ApiResult<int>> redeemReward({required int cost});
  Future<ApiResult<void>> awardPointsToUser({required String userId, required int points});
  Future<ApiResult<void>> togglePostLike({
    required String postId,
    required bool isCurrentlyLiked,
  });

  // User-to-user follows
  Future<ApiResult<List<UserEntity>>> getActiveUsers();
  Future<ApiResult<UserEntity>> getUserById(String userId);
  Future<ApiResult<Set<String>>> getFollowedUserIds();
  Future<ApiResult<void>> followUser(String userId);
  Future<ApiResult<void>> unfollowUser(String userId);

  // Dynamic challenge state for the current user
  Future<ApiResult<Map<String, int>>> getChallengesSnapshot();
}
