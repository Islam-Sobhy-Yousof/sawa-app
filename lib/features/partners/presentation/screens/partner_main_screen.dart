import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sawa_app/core/common/widgets/error/api_error_retry_view.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/users/domain/entities/partner_entity.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/partners/presentation/cubits/partner_home_cubit.dart';

class PartnerMainScreen extends StatelessWidget {
  const PartnerMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PartnerHomeCubit>()..load(),
      child: const _PartnerMainView(),
    );
  }
}

class _PartnerMainView extends StatelessWidget {
  const _PartnerMainView();

  void _showSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: Colors.red),
                title: const Text('تسجيل الخروج',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                onTap: () async {
                  Navigator.pop(context);
                  await Supabase.instance.client.auth.signOut();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      ScreenNames.loginScreen,
                      (route) => false,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PartnerHomeCubit, PartnerHomeState>(
      builder: (context, state) {
        if (state is PartnerHomeLoading || state is PartnerHomeInitial) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              actions: [
                IconButton(
                  icon: const Icon(Icons.settings_outlined,
                      color: AppColors.primary2),
                  onPressed: () => _showSettings(context),
                ),
              ],
            ),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        if (state is PartnerHomeError) {
          return Scaffold(
            body: ApiErrorRetryView(
              message: state.message,
              onRetry: () => context.read<PartnerHomeCubit>().load(),
            ),
          );
        }
        if (state is PartnerHomeLoaded) {
          return Scaffold(
            body: _ProfileContent(
              partner: state.partner,
              posts: state.posts,
              onSettings: () => _showSettings(context),
            ),
            floatingActionButton: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Scanner FAB
                FloatingActionButton(
                  heroTag: 'scanner_fab',
                  onPressed: () => Navigator.pushNamed(
                      context, ScreenNames.scannerScreen),
                  backgroundColor: AppColors.primary2,
                  child: const Icon(Icons.qr_code_scanner_rounded,
                      color: Colors.white),
                ),
                const SizedBox(height: 12),
                // Add post FAB
                FloatingActionButton.extended(
                  heroTag: 'add_post_fab',
                  onPressed: () async {
                    await Navigator.pushNamed(
                        context, ScreenNames.partnerAddPostScreen);
                    if (context.mounted) {
                      context.read<PartnerHomeCubit>().load();
                    }
                  },
                  backgroundColor: AppColors.primary,
                  icon: const Icon(Icons.add_rounded, color: Colors.white),
                  label: const Text(
                    'اضافة عرض',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final PartnerEntity partner;
  final List<PostEntity> posts;
  final VoidCallback onSettings;

  const _ProfileContent({
    required this.partner,
    required this.posts,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    final publishedPosts = posts.where((p) => p.userId == partner.id).toList();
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
            automaticallyImplyLeading: false,
            title: Text(
              '${partner.firstname} ${partner.lastname}'.trim(),
              style: const TextStyle(
                color: AppColors.primary2,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined,
                    color: AppColors.primary2),
                onPressed: onSettings,
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: _ProfileHeader(
                partner: partner, postsCount: publishedPosts.length),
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
            _PartnerPostsTab(
              posts: publishedPosts,
              partnerId: partner.id,
            ),
            _PartnerReviewsTab(
              reviews: reviews,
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

class _PartnerPostsTab extends StatelessWidget {
  final List<PostEntity> posts;
  final String partnerId;

  const _PartnerPostsTab({required this.posts, required this.partnerId});

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => context.read<PartnerHomeCubit>().load(),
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
      onRefresh: () => context.read<PartnerHomeCubit>().load(),
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(2),
        itemCount: posts.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 2,
          crossAxisSpacing: 2,
        ),
        itemBuilder: (context, index) => _PartnerPostGridItem(
          post: posts[index],
          partnerId: partnerId,
        ),
      ),
    );
  }
}

class _PartnerReviewsTab extends StatelessWidget {
  final List<PostEntity> reviews;

  const _PartnerReviewsTab({required this.reviews});

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => context.read<PartnerHomeCubit>().load(),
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
      onRefresh: () => context.read<PartnerHomeCubit>().load(),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: reviews.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final post = reviews[index];
          return ListTile(
            onTap: () async {
              await Navigator.pushNamed(
                context,
                ScreenNames.postDetailsScreen,
                arguments: post,
              );
              if (context.mounted) {
                context.read<PartnerHomeCubit>().load();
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatItem(value: postsCount.toString(), label: 'منشور'),
              _StatDivider(),
              _StatItem(
                  value: partner.followersCount.toString(), label: 'متابع'),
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
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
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

class _PartnerPostGridItem extends StatelessWidget {
  final PostEntity post;
  final String partnerId;
  const _PartnerPostGridItem({required this.post, required this.partnerId});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        ScreenNames.postDetailsScreen,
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
              padding:
                  const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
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
          // Edit icon badge — only for posts the partner owns
          if (post.userId == partnerId)
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: () async {
                final result = await Navigator.pushNamed(
                  context,
                  ScreenNames.partnerEditPostScreen,
                  arguments: post,
                );
                if (result != null && context.mounted) {
                  context.read<PartnerHomeCubit>().load();
                }
              },
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.edit_rounded,
                    color: AppColors.primary2, size: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}