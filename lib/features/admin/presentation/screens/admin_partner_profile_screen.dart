import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/common/widgets/error/api_error_retry_view.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/users/domain/entities/partner_entity.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/admin/presentation/cubits/admin_partner_profile_cubit.dart';

class AdminPartnerProfileScreen extends StatelessWidget {
  final String partnerId;

  const AdminPartnerProfileScreen({super.key, required this.partnerId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AdminPartnerProfileCubit>()..load(partnerId),
      child: _AdminPartnerProfileView(partnerId: partnerId),
    );
  }
}

class _AdminPartnerProfileView extends StatelessWidget {
  final String partnerId;
  const _AdminPartnerProfileView({required this.partnerId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<AdminPartnerProfileCubit, AdminPartnerProfileState>(
        builder: (context, state) {
          if (state is AdminPartnerProfileLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is AdminPartnerProfileError) {
            return ApiErrorRetryView(
              message: state.message,
              onRetry: () =>
                  context.read<AdminPartnerProfileCubit>().load(partnerId),
            );
          }
          if (state is AdminPartnerProfileLoaded) {
            return _ProfileContent(
              partner: state.partner,
              posts: state.posts,
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final PartnerEntity partner;
  final List<PostEntity> posts;

  const _ProfileContent({required this.partner, required this.posts});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          title: Text(
            '${partner.firstname} ${partner.lastname}'.trim(),
            style: const TextStyle(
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
        SliverToBoxAdapter(
          child: _ProfileHeader(
              partner: partner, postsCount: posts.length),
        ),
        const SliverToBoxAdapter(
          child: Divider(height: 1, thickness: 0.5),
        ),
        posts.isEmpty
            ? const SliverFillRemaining(
                child: Center(
                  child: Text(
                    'لا توجد منشورات بعد',
                    style:
                        TextStyle(color: Colors.black45, fontSize: 15),
                  ),
                ),
              )
            : SliverPadding(
                padding: const EdgeInsets.all(2),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        _AdminPostGridItem(post: posts[index]),
                    childCount: posts.length,
                  ),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 2,
                    crossAxisSpacing: 2,
                  ),
                ),
              ),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final PartnerEntity partner;
  final int postsCount;

  const _ProfileHeader(
      {required this.partner, required this.postsCount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            backgroundImage: partner.avatarPath != null &&
                    partner.avatarPath!.isNotEmpty
                ? (partner.avatarPath!.startsWith('http')
                        ? NetworkImage(partner.avatarPath!)
                        : AssetImage(partner.avatarPath!))
                    as ImageProvider
                : const AssetImage(AppImages.partnerAvatar1),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatItem(
                  value: postsCount.toString(), label: 'منشور'),
              _StatDivider(),
              _StatItem(
                  value: partner.followersCount.toString(),
                  label: 'متابع'),
              _StatDivider(),
              _RatingStat(rating: partner.rating),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '${partner.firstname} ${partner.lastname}'.trim(),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(label,
            style:
                const TextStyle(fontSize: 12, color: Colors.black54)),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 32, color: Colors.black12);
  }
}

class _RatingStat extends StatelessWidget {
  final double rating;
  const _RatingStat({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
            const SizedBox(width: 2),
            Text(
              rating.toStringAsFixed(1),
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 2),
        const Text('التقييم',
            style: TextStyle(fontSize: 12, color: Colors.black54)),
      ],
    );
  }
}

class _AdminPostGridItem extends StatelessWidget {
  final PostEntity post;
  const _AdminPostGridItem({required this.post});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        ScreenNames.adminPostDetailsScreen,
        arguments: post,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Image or placeholder
          post.imageUrl != null && post.imageUrl!.isNotEmpty
              ? Image.network(post.imageUrl!, fit: BoxFit.cover)
              : Container(
                  color: AppColors.primary.withOpacity(0.08),
                  child: const Icon(Icons.image_rounded,
                      color: AppColors.primary, size: 32),
                ),
          // Bottom overlay
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 4, vertical: 3),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.55),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.favorite_rounded,
                      color: Colors.white, size: 11),
                  const SizedBox(width: 2),
                  Text('${post.likesCount}',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 10)),
                  const SizedBox(width: 6),
                  const Icon(Icons.chat_bubble_rounded,
                      color: Colors.white, size: 11),
                  const SizedBox(width: 2),
                  Text('${post.commentsCount}',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 10)),
                ],
              ),
            ),
          ),
          // Delete icon — top-right
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: () => _confirmDelete(context, post.id),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.55),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.delete_rounded,
                    color: Colors.redAccent, size: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String postId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('حذف المنشور'),
        content: const Text('هل أنت متأكد من حذف هذا المنشور؟'),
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
                  .read<AdminPartnerProfileCubit>()
                  .deletePost(postId);
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}
