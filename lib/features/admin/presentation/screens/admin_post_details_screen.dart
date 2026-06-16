import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/common/widgets/error/api_error_retry_view.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/users/domain/entities/comment_entity.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/admin/presentation/cubits/admin_post_details_cubit.dart';

class AdminPostDetailsScreen extends StatelessWidget {
  final PostEntity post;

  const AdminPostDetailsScreen({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AdminPostDetailsCubit>()..loadComments(post),
      child: _AdminPostDetailsView(post: post),
    );
  }
}

class _AdminPostDetailsView extends StatelessWidget {
  final PostEntity post;
  const _AdminPostDetailsView({required this.post});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'تفاصيل المنشور',
          style: TextStyle(
            color: AppColors.primary2,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.primary2),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocBuilder<AdminPostDetailsCubit, AdminPostDetailsState>(
        builder: (context, state) {
          if (state is AdminPostDetailsLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (state is AdminPostDetailsError) {
            return ApiErrorRetryView(
              message: state.message,
              onRetry: () =>
                  context.read<AdminPostDetailsCubit>().loadComments(post),
            );
          }
          if (state is AdminPostDetailsLoaded) {
            return CustomScrollView(
              slivers: [
                // Post image
                if (state.post.imageUrl != null &&
                    state.post.imageUrl!.isNotEmpty)
                  SliverToBoxAdapter(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Image.network(
                        state.post.imageUrl!,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                // Post content
                SliverToBoxAdapter(
                  child: _PostContentSection(post: state.post),
                ),

                // Comments header
                SliverToBoxAdapter(
                  child: _CommentsHeader(count: state.comments.length),
                ),

                // Comments list
                if (state.comments.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.chat_bubble_outline_rounded,
                                size: 48, color: Colors.black12),
                            SizedBox(height: 12),
                            Text(
                              'لا توجد تعليقات',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.black38, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverList.separated(
                    itemCount: state.comments.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, indent: 72),
                    itemBuilder: (context, index) {
                      final comment = state.comments[index];
                      return _AdminCommentTile(
                        comment: comment,
                        onDeleteTap: () =>
                            _confirmDeleteComment(context, comment.id),
                      );
                    },
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _confirmDeleteComment(BuildContext context, String commentId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('حذف التعليق'),
        content: const Text('هل أنت متأكد من حذف هذا التعليق؟'),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
              context
                  .read<AdminPostDetailsCubit>()
                  .deleteComment(commentId);
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}

// ─── Post content section ──────────────────────────────────────────────────

class _PostContentSection extends StatelessWidget {
  final PostEntity post;

  const _PostContentSection({required this.post});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (post.ratingGiven != null) ...[
            _StarRating(rating: post.ratingGiven!),
            const SizedBox(height: 10),
          ],
          if (post.content != null && post.content!.isNotEmpty) ...[
            Text(
              post.content!,
              style: const TextStyle(
                  fontSize: 14, color: Colors.black87, height: 1.6),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 10),
          ],
          Text(
            _formatDate(post.createdAt),
            style: const TextStyle(fontSize: 11, color: Colors.black38),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }
}

class _StarRating extends StatelessWidget {
  final double rating;

  const _StarRating({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final IconData icon;
        if (i < rating.floor()) {
          icon = Icons.star_rounded;
        } else if (i < rating) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(icon, color: Colors.amber, size: 18);
      }),
    );
  }
}

// ─── Comments header ───────────────────────────────────────────────────────

class _CommentsHeader extends StatelessWidget {
  final int count;

  const _CommentsHeader({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: const Border(
          top: BorderSide(color: Colors.black12),
          bottom: BorderSide(color: Colors.black12),
        ),
      ),
      child: Text(
        'التعليقات ($count)',
        textDirection: TextDirection.rtl,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.primary2,
        ),
      ),
    );
  }
}

// ─── Admin comment tile ────────────────────────────────────────────────────

class _AdminCommentTile extends StatelessWidget {
  final CommentEntity comment;
  final VoidCallback onDeleteTap;

  const _AdminCommentTile(
      {required this.comment, required this.onDeleteTap});

  @override
  Widget build(BuildContext context) {
    final avatarPath = comment.authorAvatarPath;
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author avatar
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            backgroundImage: avatarPath != null && avatarPath.isNotEmpty
                ? (avatarPath.startsWith('http')
                        ? NetworkImage(avatarPath)
                        : AssetImage(avatarPath))
                    as ImageProvider
                : const AssetImage(AppImages.userAvatar1),
          ),
          const SizedBox(width: 10),

          // Comment content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${comment.authorFirstname} ${comment.authorLastname}'
                      .trim(),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  comment.content,
                  style: const TextStyle(
                      fontSize: 13, color: Colors.black87, height: 1.45),
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // Delete icon (replaces the like button)
          GestureDetector(
            onTap: onDeleteTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                Icons.delete_outline_rounded,
                color: Colors.red.shade400,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
