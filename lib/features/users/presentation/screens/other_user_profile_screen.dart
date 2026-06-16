import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/common/widgets/error/api_error_retry_view.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/presentation/cubits/other_user_profile_cubit.dart';

class OtherUserProfileScreen extends StatelessWidget {
  final String userId;
  const OtherUserProfileScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<OtherUserProfileCubit>()..load(userId),
      child: _OtherUserProfileView(userId: userId),
    );
  }
}

class _OtherUserProfileView extends StatelessWidget {
  final String userId;
  const _OtherUserProfileView({required this.userId});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final s = context.read<OtherUserProfileCubit>().state;
        if (s is OtherUserProfileLoaded) {
          Navigator.of(context).pop({
            'userId': s.user.id,
            'isFollowing': s.user.isFollowing,
          });
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        body: BlocBuilder<OtherUserProfileCubit, OtherUserProfileState>(
          builder: (context, state) {
            if (state is OtherUserProfileLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is OtherUserProfileError) {
              return ApiErrorRetryView(
                message: state.message,
                onRetry: () =>
                    context.read<OtherUserProfileCubit>().load(userId),
              );
            }
            if (state is OtherUserProfileLoaded) {
              return _ProfileContent(
                user: state.user,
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
  final UserEntity user;
  final List<PostEntity> posts;

  const _ProfileContent({required this.user, required this.posts});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context.read<OtherUserProfileCubit>().reload(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          title: Text(
            '${user.firstname} ${user.lastname}'.trim(),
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
              final state = context.read<OtherUserProfileCubit>().state;
              if (state is OtherUserProfileLoaded) {
                Navigator.pop(context, {
                  'userId': state.user.id,
                  'isFollowing': state.user.isFollowing,
                });
              } else {
                Navigator.pop(context);
              }
            },
          ),
        ),
        SliverToBoxAdapter(
          child: _ProfileHeader(user: user, postsCount: posts.length),
        ),
        const SliverToBoxAdapter(
          child: Divider(height: 1, thickness: 0.5),
        ),
        posts.isEmpty
            ? const SliverFillRemaining(
                child: Center(
                  child: Text(
                    'لا توجد منشورات بعد',
                    style: TextStyle(color: Colors.black45, fontSize: 15),
                  ),
                ),
              )
            : SliverPadding(
                padding: const EdgeInsets.all(2),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _PostGridItem(post: posts[index]),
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
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final UserEntity user;
  final int postsCount;

  const _ProfileHeader({required this.user, required this.postsCount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            backgroundImage: user.avatarPath != null &&
                    user.avatarPath!.isNotEmpty
                ? (user.avatarPath!.startsWith('http')
                        ? NetworkImage(user.avatarPath!)
                        : AssetImage(user.avatarPath!))
                    as ImageProvider
                : const AssetImage(AppImages.userAvatar1),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatItem(value: postsCount.toString(), label: 'منشور'),
              _StatDivider(),
              _StatItem(value: user.points.toString(), label: 'نقطة'),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '${user.firstname} ${user.lastname}'.trim(),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            user.city,
            style: const TextStyle(fontSize: 13, color: Colors.black45),
          ),
          const SizedBox(height: 10),
          _LevelPointsRow(user: user),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: _FollowButton(isFollowing: user.isFollowing),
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

class _LevelPointsRow extends StatelessWidget {
  final UserEntity user;

  const _LevelPointsRow({required this.user});

  static const List<String> _levelTitles = [
    'مستكشف مبتدئ',
    'صائد لقطات',
    'رحال الأماكن',
    'مكتشف النكهات',
    'خبير التجارب',
    'صائد اللحظات',
    'مستكشف محترف',
    'أسطورة التجارب',
    'ملهم الذواقه',
    'أسطورة الاستكشاف',
  ];

  int _levelIndexFromLifetimePoints(int lifetimePoints) {
    if (lifetimePoints >= 6500) return 9;
    if (lifetimePoints >= 4500) return 8;
    if (lifetimePoints >= 3000) return 7;
    if (lifetimePoints >= 2000) return 6;
    if (lifetimePoints >= 1300) return 5;
    if (lifetimePoints >= 800) return 4;
    if (lifetimePoints >= 500) return 3;
    if (lifetimePoints >= 250) return 2;
    if (lifetimePoints >= 100) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final levelIndex = _levelIndexFromLifetimePoints(user.lifetimePoints);
    final levelTitle = _levelTitles[levelIndex];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.black12),
              ),
              child: Text(
                'النقاط: ${user.points}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary2,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Text(
                levelTitle,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 32, color: Colors.black12);
  }
}

class _FollowButton extends StatelessWidget {
  final bool isFollowing;
  const _FollowButton({required this.isFollowing});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.read<OtherUserProfileCubit>().toggleFollow(),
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
          context.read<OtherUserProfileCubit>().updatePost(result);
        }
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          post.imageUrl != null && post.imageUrl!.isNotEmpty
              ? Image.network(post.imageUrl!, fit: BoxFit.cover)
              : Container(
                  color: AppColors.primary.withOpacity(0.08),
                  child: const Icon(Icons.image_rounded,
                      color: AppColors.primary, size: 32),
                ),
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
                  const Icon(Icons.comment_rounded,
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
