import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/common/widgets/error/api_error_retry_view.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/users/domain/entities/partner_entity.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/presentation/cubits/partner_profile_cubit.dart';

class PartnerProfileScreen extends StatelessWidget {
  final String partnerId;
  const PartnerProfileScreen({super.key, required this.partnerId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PartnerProfileCubit>()..load(partnerId),
      child: _PartnerProfileView(partnerId: partnerId),
    );
  }
}

class _PartnerProfileView extends StatelessWidget {
  final String partnerId;
  const _PartnerProfileView({required this.partnerId});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final s = context.read<PartnerProfileCubit>().state;
        if (s is PartnerProfileLoaded) {
          Navigator.of(context).pop({
            'partnerId': s.partner.id,
            'isFollowing': s.partner.isFollowing,
            'followersCount': s.partner.followersCount,
          });
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        body: BlocBuilder<PartnerProfileCubit, PartnerProfileState>(
          builder: (context, state) {
            if (state is PartnerProfileLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is PartnerProfileError) {
              return ApiErrorRetryView(
                message: state.message,
                onRetry: () =>
                    context.read<PartnerProfileCubit>().load(partnerId),
              );
            }
            if (state is PartnerProfileLoaded) {
              return _ProfileContent(
                partner: state.partner,
                posts: state.posts,
              );
            }
            return const SizedBox.shrink();
          },
        ),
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
    final partnerPosts = posts.where((p) => p.userId == partner.id).toList();
    final reviews = posts.where((p) => p.userId != partner.id).toList();

    return DefaultTabController(
      length: 2,
      child: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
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
              onPressed: () {
                final state = context.read<PartnerProfileCubit>().state;
                if (state is PartnerProfileLoaded) {
                  Navigator.pop(context, {
                    'partnerId': state.partner.id,
                    'isFollowing': state.partner.isFollowing,
                    'followersCount': state.partner.followersCount,
                  });
                } else {
                  Navigator.pop(context);
                }
              },
            ),
          ),
          SliverToBoxAdapter(
            child:
                _ProfileHeader(partner: partner, postsCount: partnerPosts.length),
          ),
          const SliverToBoxAdapter(
            child: Divider(height: 1, thickness: 0.5),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabBarHeaderDelegate(
              const TabBar(
                labelColor: AppColors.primary2,
                unselectedLabelColor: Colors.black54,
                indicatorColor: AppColors.primary,
                tabs: [
                  Tab(text: 'المنشورات'),
                  Tab(text: 'المراجعات'),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          children: [
            _PostsTab(
              posts: partnerPosts,
              onRefresh: () => context.read<PartnerProfileCubit>().reload(),
            ),
            _ReviewsTab(
              reviews: reviews,
              onRefresh: () => context.read<PartnerProfileCubit>().reload(),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabBarHeaderDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _TabBarHeaderDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: Colors.white, child: tabBar);
  }

  @override
  bool shouldRebuild(covariant _TabBarHeaderDelegate oldDelegate) => false;
}

class _PostsTab extends StatelessWidget {
  final List<PostEntity> posts;
  final Future<void> Function() onRefresh;

  const _PostsTab({required this.posts, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 220),
            Center(
              child: Text(
                'لا توجد منشورات بعد',
                style: TextStyle(color: Colors.black45, fontSize: 15),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(2),
        itemCount: posts.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 2,
          crossAxisSpacing: 2,
        ),
        itemBuilder: (context, index) => _PostGridItem(post: posts[index]),
      ),
    );
  }
}

class _ReviewsTab extends StatelessWidget {
  final List<PostEntity> reviews;
  final Future<void> Function() onRefresh;

  const _ReviewsTab({required this.reviews, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 220),
            Center(
              child: Text(
                'لا توجد مراجعات بعد',
                style: TextStyle(color: Colors.black45, fontSize: 15),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: reviews.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final post = reviews[index];
          return ListTile(
            onTap: () async {
              final result = await Navigator.pushNamed(
                context,
                ScreenNames.postDetailsScreen,
                arguments: post,
              );
              if (result is PostEntity && context.mounted) {
                context.read<PartnerProfileCubit>().updatePost(result);
              }
            },
            leading: post.imageUrl != null && post.imageUrl!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      post.imageUrl!,
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                    ),
                  )
                : Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.rate_review_rounded,
                      color: AppColors.primary,
                    ),
                  ),
            title: Text(
              post.content?.isNotEmpty == true ? post.content! : 'مراجعة بدون نص',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13),
              textDirection: TextDirection.rtl,
            ),
            subtitle: Row(
              children: [
                const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                const SizedBox(width: 3),
                Text((post.ratingGiven ?? 0).toStringAsFixed(1)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final PartnerEntity partner;
  final int postsCount;

  const _ProfileHeader({required this.partner, required this.postsCount});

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
          // Stats row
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
          // Name
          Text(
            '${partner.firstname} ${partner.lastname}'.trim(),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 14),
          // Follow button
          SizedBox(
            width: double.infinity,
            child: _FollowButton(isFollowing: partner.isFollowing),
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
            style: const TextStyle(fontSize: 12, color: Colors.black54)),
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

class _FollowButton extends StatelessWidget {
  final bool isFollowing;
  const _FollowButton({required this.isFollowing});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.read<PartnerProfileCubit>().toggleFollow(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: isFollowing ? Colors.transparent : AppColors.primary,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isFollowing ? Colors.black26 : Colors.transparent,
          ),
        ),
        child: Center(
          child: Text(
            isFollowing ? 'متابَع' : 'متابعة',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isFollowing ? Colors.black87 : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _PostGridItem extends StatelessWidget {
  final PostEntity post;
  const _PostGridItem({required this.post});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.pushNamed(
          context,
          ScreenNames.postDetailsScreen,
          arguments: post,
        );
        if (result is PostEntity && context.mounted) {
          context.read<PartnerProfileCubit>().updatePost(result);
        }
      },
      child: Stack(
        fit: StackFit.expand,
      children: [
        // Background: image or placeholder
        post.imageUrl != null && post.imageUrl!.isNotEmpty
            ? Image.network(post.imageUrl!, fit: BoxFit.cover)
            : Container(
                color: AppColors.primary.withOpacity(0.08),
                child: const Icon(Icons.image_rounded,
                    color: AppColors.primary, size: 32),
              ),
        // Bottom overlay with likes + comments
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withOpacity(0.55),
                  Colors.transparent
                ],
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.favorite_rounded,
                    color: Colors.white, size: 11),
                const SizedBox(width: 2),
                Text(
                  '${post.likesCount}',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 10),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.chat_bubble_rounded,
                    color: Colors.white, size: 11),
                const SizedBox(width: 2),
                Text(
                  '${post.commentsCount}',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ],
      ),
    );
  }
}
