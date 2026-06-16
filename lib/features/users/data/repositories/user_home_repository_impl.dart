import 'dart:developer';
import 'dart:io';

import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/data/models/user_model.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/users/data/models/comment_model.dart';
import 'package:sawa_app/features/users/data/models/partner_model.dart';
import 'package:sawa_app/features/users/data/models/post_model.dart';
import 'package:sawa_app/features/users/domain/entities/comment_entity.dart';
import 'package:sawa_app/features/users/domain/entities/partner_entity.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserHomeRepositoryImpl implements UserHomeRepository {
  final SupabaseClient _supabase;

  UserHomeRepositoryImpl(this._supabase);

  Map<String, dynamic> _defaultChallengeProgress(String userId) {
    return {
      'user_id': userId,
      'follow_target': 3,
      'follow_progress': 0,
      'follow_reward': 60,
      'post_target': 5,
      'post_progress': 0,
      'post_reward': 180,
    };
  }

  Future<Map<String, dynamic>> _getOrCreateChallengeProgress(
      String userId) async {
    try {
      final row = await _supabase
          .from('user_challenges')
          .select()
          .eq('user_id', userId)
          .single();
      return row;
    } catch (_) {
      final inserted = await _supabase
          .from('user_challenges')
          .insert(_defaultChallengeProgress(userId))
          .select()
          .single();
      return inserted;
    }
  }

  Future<void> _processFollowPartnersChallenge(String userId) async {
    final row = await _getOrCreateChallengeProgress(userId);

    int target = (row['follow_target'] as int?) ?? 3;
    int progress = ((row['follow_progress'] as int?) ?? 0) + 1;
    int reward = (row['follow_reward'] as int?) ?? 60;

    if (progress >= target) {
      final award = await addPoints(userId: userId, points: reward);
      if (award is Failure<void>) {
        throw Exception(award.apiErrorModel.message);
      }
      progress = 0;
      target = target * 2;
      reward = reward * 2;
    }

    await _supabase.from('user_challenges').update({
      'follow_target': target,
      'follow_progress': progress,
      'follow_reward': reward,
    }).eq('user_id', userId);
  }

  Future<void> _processPostsChallenge(String userId) async {
    final row = await _getOrCreateChallengeProgress(userId);

    int target = (row['post_target'] as int?) ?? 5;
    int progress = ((row['post_progress'] as int?) ?? 0) + 1;
    int reward = (row['post_reward'] as int?) ?? 180;

    if (progress >= target) {
      final award = await addPoints(userId: userId, points: reward);
      if (award is Failure<void>) {
        throw Exception(award.apiErrorModel.message);
      }
      progress = 0;
      target = target * 2;
      reward = reward * 2;
    }

    await _supabase.from('user_challenges').update({
      'post_target': target,
      'post_progress': progress,
      'post_reward': reward,
    }).eq('user_id', userId);
  }

  @override
  Future<ApiResult<List<PartnerEntity>>> getActivePartners() async {
    try {
      final data = await _supabase
          .from('profiles')
          .select()
          .eq('role', 'partner')
          .eq('status', 'active');

      final partners = data.map((row) => PartnerModel.fromMap(row)).toList();
      return Success(partners);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<PartnerEntity>> getPartnerById(String partnerId) async {
    try {
      final row = await _supabase
          .from('profiles')
          .select()
          .eq('id', partnerId)
          .single();
      return Success(PartnerModel.fromMap(row));
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  Future<Set<String>> _getLikedPostIds(List<String> postIds) async {
    if (postIds.isEmpty) return {};
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return {};
    final data = await _supabase
        .from('post_likes')
        .select('post_id')
        .eq('user_id', userId)
        .inFilter('post_id', postIds);
    return data.map((row) => row['post_id'] as String).toSet();
  }

  @override
  Future<ApiResult<PostEntity>> getPostById(String postId) async {
    try {
      final row = await _supabase
          .from('posts')
          .select()
          .eq('id', postId)
          .single();
      final likedIds = await _getLikedPostIds([postId]);
      return Success(PostModel.fromMap(row, isLikedByMe: likedIds.contains(postId)));
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<List<PostEntity>>> getPartnerPosts(
      String partnerId) async {
    try {
      final data = await _supabase
          .from('posts')
          .select()
          .eq('partner_id', partnerId)
          .order('created_at', ascending: false);

      final postIds = data.map((row) => row['id'] as String).toList();
      final likedIds = await _getLikedPostIds(postIds);
      final posts = data
          .map((row) => PostModel.fromMap(row,
              isLikedByMe: likedIds.contains(row['id'] as String)))
          .toList();
      return Success(posts);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<List<PostEntity>>> getUserPosts(String userId) async {
    try {
      final data = await _supabase
          .from('posts')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final postIds = data.map((row) => row['id'] as String).toList();
      final likedIds = await _getLikedPostIds(postIds);
      final posts = data
          .map((row) => PostModel.fromMap(row,
              isLikedByMe: likedIds.contains(row['id'] as String)))
          .toList();
      return Success(posts);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<int>> getFollowingCount(String userId) async {
    try {
      final data = await _supabase
          .from('follows')
          .select('id')
          .eq('user_id', userId);

      return Success(data.length);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<Set<String>>> getFollowedPartnerIds() async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      final data = await _supabase
          .from('follows')
          .select('partner_id')
          .eq('user_id', userId);

      final ids = data.map((row) => row['partner_id'] as String).toSet();
      return Success(ids);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<bool>> isFollowingPartner(String partnerId) async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      final data = await _supabase
          .from('follows')
          .select('id')
          .eq('user_id', userId)
          .eq('partner_id', partnerId);

      return Success(data.isNotEmpty);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<void>> followPartner(String partnerId) async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      await _supabase.from('follows').insert({
        'user_id': userId,
        'partner_id': partnerId,
      });

      // Progress challenge: follow partners (3, then 6, then 12, ...)
      await _processFollowPartnersChallenge(userId);

      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<void>> unfollowPartner(String partnerId) async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      await _supabase
          .from('follows')
          .delete()
          .eq('user_id', userId)
          .eq('partner_id', partnerId);
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<PostEntity>> createPost({
    required String partnerId,
    required String content,
    required double rating,
    String? imagePath,
  }) async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      String? publicUrl;

      if (imagePath != null) {
        final bytes = await File(imagePath).readAsBytes();
        final fileName = '$userId/${DateTime.now().millisecondsSinceEpoch}.jpg';
        await _supabase.storage
            .from('post-images')
            .uploadBinary(fileName, bytes,
                fileOptions: const FileOptions(contentType: 'image/jpeg'));
        publicUrl = _supabase.storage
            .from('post-images')
            .getPublicUrl(fileName);
      }

      final data = await _supabase.from('posts').insert({
        'user_id': userId,
        'partner_id': partnerId,
        'content': content,
        'rating_given': rating,
        if (publicUrl != null) 'image_url': publicUrl,
      }).select().single();

      // Progress challenge: add posts (5, then 10, then 20, ...)
      await _processPostsChallenge(userId);

      return Success(PostModel.fromMap(data));
    } catch (e) {
      log('wewe!!! there is a big problemm: $e');
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<void>> addPoints({
    required String userId,
    required int points,
  }) async {
    try {
      await _supabase.rpc(
        'increment_user_points',
        params: {'uid': userId, 'amount': points},
      );
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<List<CommentEntity>>> getPostComments(
      String postId) async {
    try {
      final userId = _supabase.auth.currentUser!.id;

      final data = await _supabase
          .from('comments')
          .select('*, profiles!user_id(firstname, lastname, avatar_path)')
          .eq('post_id', postId)
          .order('created_at', ascending: true);

      if (data.isEmpty) return const Success([]);

      final commentIds =
          data.map((row) => row['id'] as String).toList();

      final likedData = await _supabase
          .from('comment_likes')
          .select('comment_id')
          .eq('user_id', userId)
          .inFilter('comment_id', commentIds);

      final likedIds =
          likedData.map((row) => row['comment_id'] as String).toSet();

      final comments = data
          .map((row) => CommentModel.fromMap(
                row,
                isLikedByMe: likedIds.contains(row['id'] as String),
              ))
          .toList();

      return Success(comments);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<CommentEntity>> addComment({
    required String postId,
    required String content,
  }) async {
    try {
      final userId = _supabase.auth.currentUser!.id;

      final data = await _supabase
          .from('comments')
          .insert({
            'post_id': postId,
            'user_id': userId,
            'content': content,
          })
          .select('*, profiles!user_id(firstname, lastname, avatar_path)')
          .single();

      // Fixed challenge reward for each comment
      await addPoints(userId: userId, points: 40);

      return Success(CommentModel.fromMap(data, isLikedByMe: false));
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<void>> toggleCommentLike({
    required String commentId,
    required bool isCurrentlyLiked,
  }) async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      if (isCurrentlyLiked) {
        await _supabase
            .from('comment_likes')
            .delete()
            .eq('comment_id', commentId)
            .eq('user_id', userId);
      } else {
        await _supabase.from('comment_likes').insert({
          'comment_id': commentId,
          'user_id': userId,
        });
      }
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<void>> deletePost(String postId) async {
    try {
      await _supabase.from('posts').delete().eq('id', postId);
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<void>> deleteComment(String commentId) async {
    try {
      await _supabase.from('comments').delete().eq('id', commentId);
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<PostEntity>> createPartnerPost({
    required String content,
    String? imagePath,
  }) async {
    try {
      final partnerId = _supabase.auth.currentUser!.id;
      String? publicUrl;

      if (imagePath != null) {
        final bytes = await File(imagePath).readAsBytes();
        final fileName =
            '$partnerId/${DateTime.now().millisecondsSinceEpoch}.jpg';
        await _supabase.storage
            .from('post-images')
            .uploadBinary(fileName, bytes,
                fileOptions: const FileOptions(contentType: 'image/jpeg'));
        publicUrl =
            _supabase.storage.from('post-images').getPublicUrl(fileName);
      }

      final data = await _supabase.from('posts').insert({
        'user_id': partnerId,
        'partner_id': partnerId,
        'content': content,
        if (publicUrl != null) 'image_url': publicUrl,
      }).select().single();

      return Success(PostModel.fromMap(data));
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<PostEntity>> updatePost({
    required String postId,
    required String content,
    String? imagePath,
    bool removeImage = false,
  }) async {
    try {
      final partnerId = _supabase.auth.currentUser!.id;
      String? publicUrl;

      if (imagePath != null) {
        final bytes = await File(imagePath).readAsBytes();
        final fileName =
            '$partnerId/${DateTime.now().millisecondsSinceEpoch}.jpg';
        await _supabase.storage
            .from('post-images')
            .uploadBinary(fileName, bytes,
                fileOptions: const FileOptions(contentType: 'image/jpeg'));
        publicUrl =
            _supabase.storage.from('post-images').getPublicUrl(fileName);
      }

      final updateMap = <String, dynamic>{
        'content': content,
        if (imagePath != null) 'image_url': publicUrl,
        if (removeImage && imagePath == null) 'image_url': null,
      };

      await _supabase
          .from('posts')
          .update(updateMap)
          .eq('id', postId);

      final data = await _supabase
          .from('posts')
          .select()
          .eq('id', postId)
          .single();

      return Success(PostModel.fromMap(data));
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<List<UserEntity>>> getLeaderboard() async {
    try {
      final data = await _supabase
          .from('profiles')
          .select()
          .eq('role', 'user')
          .order('points', ascending: false)
          .limit(3);
      final users = data.map((row) => UserModel.fromMap(row)).toList();
      return Success(users);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<int>> redeemReward({required int cost}) async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      // Read current points
      final row = await _supabase
          .from('profiles')
          .select('points')
          .eq('id', userId)
          .single();
      final currentPoints = (row['points'] as int?) ?? 0;
      if (currentPoints < cost) {
        return Failure(ApiErrorModel(
            message: 'Ù†Ù‚Ø§Ø·Ùƒ ØºÙŠØ± ÙƒØ§ÙÙŠØ© Ù„Ø§Ø³ØªØ±Ø¯Ø§Ø¯ Ù‡Ø°Ø§ Ø§Ù„Ø¹Ø±Ø¶'));
      }
      // Deduct using the same RPC with a negative amount
      await _supabase.rpc(
        'increment_user_points',
        params: {'uid': userId, 'amount': -cost},
      );
      return Success(currentPoints - cost);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<void>> awardPointsToUser({
    required String userId,
    required int points,
  }) async {
    try {
      // Verify the scanned ID belongs to a real user (role = 'user')
      final rows = await _supabase
          .from('profiles')
          .select('id, points')
          .eq('id', userId)
          .eq('role', 'user')
          .limit(1);
      if (rows.isEmpty) {
        return Failure(ApiErrorModel(message: 'الرمز غير صالح'));
      }

      // If deducting points (points < 0), check if user has enough
      if (points < 0) {
        final currentPoints = (rows.first['points'] as int?) ?? 0;
        if (currentPoints < (-points)) {
          return Failure(ApiErrorModel(message: 'نقاط المستخدم غير كافية'));
        }
      }

      await _supabase.rpc(
        'increment_user_points',
        params: {'uid': userId, 'amount': points},
      );
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<void>> togglePostLike({
    required String postId,
    required bool isCurrentlyLiked,
  }) async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      if (isCurrentlyLiked) {
        await _supabase
            .from('post_likes')
            .delete()
            .eq('post_id', postId)
            .eq('user_id', userId);
      } else {
        await _supabase.from('post_likes').insert({
          'post_id': postId,
          'user_id': userId,
        });
      }
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<List<UserEntity>>> getActiveUsers() async {
    try {
      final currentUserId = _supabase.auth.currentUser!.id;
      final data = await _supabase
          .from('profiles')
          .select()
          .eq('role', 'user')
          .eq('status', 'active')
          .neq('id', currentUserId);

      final users = data.map((row) => UserModel.fromMap(row)).toList();
      return Success(users);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<UserEntity>> getUserById(String userId) async {
    try {
      final data = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();

      return Success(UserModel.fromMap(data));
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<Set<String>>> getFollowedUserIds() async {
    try {
      final followerId = _supabase.auth.currentUser!.id;
      final data = await _supabase
          .from('user_follows')
          .select('following_id')
          .eq('follower_id', followerId);

      final ids = data.map((row) => row['following_id'] as String).toSet();
      return Success(ids);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<void>> followUser(String userId) async {
    try {
      final followerId = _supabase.auth.currentUser!.id;
      await _supabase.from('user_follows').insert({
        'follower_id': followerId,
        'following_id': userId,
      });
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<void>> unfollowUser(String userId) async {
    try {
      final followerId = _supabase.auth.currentUser!.id;
      await _supabase
          .from('user_follows')
          .delete()
          .eq('follower_id', followerId)
          .eq('following_id', userId);
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }

  @override
  Future<ApiResult<Map<String, int>>> getChallengesSnapshot() async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      final row = await _getOrCreateChallengeProgress(userId);

      return Success({
        'follow_target': (row['follow_target'] as int?) ?? 3,
        'follow_reward': (row['follow_reward'] as int?) ?? 60,
        'post_target': (row['post_target'] as int?) ?? 5,
        'post_reward': (row['post_reward'] as int?) ?? 180,
        'comment_reward': 40,
      });
    } catch (e) {
      return Failure(ApiErrorModel.fromSupabaseException(e));
    }
  }
}

