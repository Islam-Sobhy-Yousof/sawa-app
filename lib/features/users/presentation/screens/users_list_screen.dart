import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/common/widgets/error/api_error_retry_view.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/admin/presentation/widgets/search_field.dart';
import 'package:sawa_app/features/users/presentation/cubits/users_list_cubit.dart';

class UsersListScreen extends StatelessWidget {
  const UsersListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<UsersListCubit>()..load(),
      child: const _UsersListView(),
    );
  }
}

class _UsersListView extends StatelessWidget {
  const _UsersListView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UsersListCubit, UsersListState>(
      builder: (context, state) {
        final currentUser = state is UsersListLoaded ? state.currentUser : null;

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            leading: Padding(
              padding: const EdgeInsets.only(left: 12.0),
              child: Image.asset(AppImages.appLogo),
            ),
            title: currentUser == null
                ? const SizedBox.shrink()
                : Row(
                    children: [
                      CircleAvatar(
                        radius: 17,
                        backgroundImage: currentUser.avatarPath != null &&
                                currentUser.avatarPath!.isNotEmpty
                            ? (currentUser.avatarPath!.startsWith('http')
                                    ? NetworkImage(currentUser.avatarPath!)
                                    : AssetImage(currentUser.avatarPath!))
                                as ImageProvider
                            : const AssetImage(AppImages.userAvatar1),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'أهلاً، ${currentUser.firstname}',
                        style: const TextStyle(
                          color: AppColors.primary2,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8.0, vertical: 8.0),
                child: SearchField(
                  onChanged: (query) =>
                      context.read<UsersListCubit>().search(query),
                ),
              ),
              Expanded(child: _buildBody(context, state)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, UsersListState state) {
    if (state is UsersListLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is UsersListError) {
      return ApiErrorRetryView(
        message: state.message,
        onRetry: () => context.read<UsersListCubit>().load(),
      );
    }
    if (state is UsersListLoaded) {
      if (state.users.isEmpty) {
        return const Center(
          child: Text(
            'لا يوجد مستخدمون متاحون',
            style: TextStyle(color: Colors.black54, fontSize: 16),
          ),
        );
      }
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => context.read<UsersListCubit>().load(),
        child: ListView.separated(
          itemCount: state.users.length,
          separatorBuilder: (_, __) => const Divider(height: 0),
          itemBuilder: (context, index) {
          final user = state.users[index];
          return _UserListItem(
            user: user,
            onToggleFollow: () =>
                context.read<UsersListCubit>().toggleFollow(user.id),
            onTap: () async {
              final result = await Navigator.pushNamed(
                context,
                ScreenNames.otherUserProfileScreen,
                arguments: user.id,
              );
              if (result is Map && context.mounted) {
                context.read<UsersListCubit>().syncFollow(
                      userId: result['userId'] as String,
                      isFollowing: result['isFollowing'] as bool,
                    );
              }
            },
          );
        },        ),      );
    }
    return const SizedBox.shrink();
  }
}

class _UserListItem extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onToggleFollow;
  final VoidCallback onTap;

  const _UserListItem({
    required this.user,
    required this.onToggleFollow,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundImage: user.avatarPath != null &&
                      user.avatarPath!.isNotEmpty
                  ? (user.avatarPath!.startsWith('http')
                          ? NetworkImage(user.avatarPath!)
                          : AssetImage(user.avatarPath!))
                      as ImageProvider
                  : const AssetImage(AppImages.userAvatar1),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${user.firstname} ${user.lastname}'.trim(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 15, color: Colors.amber),
                      const SizedBox(width: 3),
                      Text(
                        '${user.points} نقطة',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _FollowButton(
              isFollowing: user.isFollowing,
              onTap: onToggleFollow,
            ),
          ],
        ),
      ),
    );
  }
}

class _FollowButton extends StatelessWidget {
  final bool isFollowing;
  final VoidCallback onTap;

  const _FollowButton({required this.isFollowing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: isFollowing ? Colors.transparent : AppColors.primary,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isFollowing ? AppColors.primary : Colors.transparent,
          ),
        ),
        child: Text(
          isFollowing ? 'متابَع' : 'متابعة',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isFollowing ? AppColors.primary : Colors.white,
          ),
        ),
      ),
    );
  }
}
