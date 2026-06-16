import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/common/widgets/error/api_error_retry_view.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/presentation/cubits/user_profile_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> _onEditProfile(BuildContext context) async {
  final cubit = context.read<UserProfileCubit>();
  final result =
      await Navigator.pushNamed(context, ScreenNames.editProfileScreen);
  if (result == true && context.mounted) {
    cubit.load();
  }
}

Future<void> _onAddPost(BuildContext context) async {
  final cubit = context.read<UserProfileCubit>();
  final result =
      await Navigator.pushNamed(context, ScreenNames.addPostScreen);
  if (result == true && context.mounted) {
    cubit.load();
  }
}

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<UserProfileCubit>()..load(),
      child: const _UserProfileView(),
    );
  }
}

class _UserProfileView extends StatelessWidget {
  const _UserProfileView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserProfileCubit, UserProfileState>(
      builder: (context, state) {
        if (state is UserProfileLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (state is UserProfileError) {
          return Scaffold(
            body: ApiErrorRetryView(
              message: state.message,
              onRetry: () => context.read<UserProfileCubit>().load(),
            ),
          );
        }
        if (state is UserProfileLoaded) {
          return _ProfileContent(
            user: state.user,
            posts: state.posts,
            followingCount: state.followingCount,
          );
        }
        return const Scaffold(body: SizedBox.shrink());
      },
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final UserEntity user;
  final List<PostEntity> posts;
  final int followingCount;

  const _ProfileContent({
    required this.user,
    required this.posts,
    required this.followingCount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => context.read<UserProfileCubit>().load(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
          SliverAppBar(
            pinned: true,
            automaticallyImplyLeading: false,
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
            actions: [
              IconButton(
                icon: const Icon(Icons.menu_rounded,
                    color: AppColors.primary2),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    builder: (_) => const _SettingsSheet(),
                  );
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: _ProfileHeader(
              user: user,
              postsCount: posts.length,
              followingCount: followingCount,
            ),
          ),
          const SliverToBoxAdapter(
            child: Divider(height: 1, thickness: 0.5),
          ),
          posts.isEmpty
              ? const SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.grid_on_rounded,
                            size: 48, color: Colors.black26),
                        SizedBox(height: 10),
                        Text(
                          'لا توجد منشورات بعد',
                          style: TextStyle(
                              color: Colors.black45, fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.all(2),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          _PostGridItem(post: posts[index]),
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
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final UserEntity user;
  final int postsCount;
  final int followingCount;

  const _ProfileHeader({
    required this.user,
    required this.postsCount,
    required this.followingCount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Column(
        children: [
          // Avatar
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
          // Stats row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatItem(
                  value: postsCount.toString(), label: 'منشور'),
              _StatDivider(),
              _StatItem(
                  value: followingCount.toString(), label: 'متابَع'),
            ],
          ),
          const SizedBox(height: 16),
          // Name and city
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
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.qr_code_rounded,
                  label: 'الباركود الشخصي',
                  onTap: () {
                    Navigator.pushNamed(context, ScreenNames.qrCodeScreen);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionButton(
                  icon: Icons.edit_rounded,
                  label: 'تحرير الحساب',
                  onTap: () => _onEditProfile(context),
                ),
              ),
              const SizedBox(width: 8),
              _AddPostButton(onTap: () => _onAddPost(context)),
            ],
          ),
        ],
      ),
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

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.black12),
        ),
        child: Text(
          label,
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primary2),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _AddPostButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddPostButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Ink(
        width: 48,
        height: 50,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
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
          context.read<UserProfileCubit>().updatePost(result);
        }
      },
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
                  Colors.black.withOpacity(0.6),
                  Colors.transparent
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
                const SizedBox(width: 5),
                const Icon(Icons.chat_bubble_rounded,
                    color: Colors.white, size: 11),
                const SizedBox(width: 2),
                Text('${post.commentsCount}',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 10)),
                if (post.ratingGiven != null) ...[
                  const SizedBox(width: 5),
                  const Icon(Icons.star_rounded,
                      color: Colors.amber, size: 11),
                  const SizedBox(width: 2),
                  Text(
                    post.ratingGiven!.toStringAsFixed(1),
                    style: const TextStyle(
                        color: Colors.white, fontSize: 10),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
      ),
    );
  }
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.black12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Colors.red),
            title: const Text('تسجيل الخروج',
                style: TextStyle(color: Colors.red)),
            onTap: () async {
              final navigator = Navigator.of(context);
              navigator.pop();
              await Supabase.instance.client.auth.signOut();
              navigator.pushNamedAndRemoveUntil(
                ScreenNames.loginScreen,
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
