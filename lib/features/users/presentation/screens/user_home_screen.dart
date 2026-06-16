import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/common/widgets/error/api_error_retry_view.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/admin/presentation/widgets/search_field.dart';
import 'package:sawa_app/features/users/domain/entities/partner_entity.dart';
import 'package:sawa_app/features/users/presentation/cubits/user_home_cubit.dart';

class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<UserHomeCubit>()..load(),
      child: const _UserHomeView(),
    );
  }
}

class _UserHomeView extends StatelessWidget {
  const _UserHomeView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserHomeCubit, UserHomeState>(
      builder: (context, state) {
        final currentUser = state is UserHomeLoaded ? state.currentUser : null;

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
                      context.read<UserHomeCubit>().search(query),
                ),
              ),
              Expanded(child: _buildBody(context, state)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, UserHomeState state) {
    if (state is UserHomeLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is UserHomeError) {
      return ApiErrorRetryView(
        message: state.message,
        onRetry: () => context.read<UserHomeCubit>().load(),
      );
    }
    if (state is UserHomeLoaded) {
      if (state.partners.isEmpty) {
        return const Center(
          child: Text(
            'لا يوجد شركاء متاحون',
            style: TextStyle(color: Colors.black54, fontSize: 16),
          ),
        );
      }
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => context.read<UserHomeCubit>().load(),
        child: ListView.separated(
          itemCount: state.partners.length,
          separatorBuilder: (_, __) => const Divider(height: 0),
          itemBuilder: (context, index) {
          final partner = state.partners[index];
          return _PartnerListItem(
            partner: partner,
            onToggleFollow: () =>
                context.read<UserHomeCubit>().toggleFollow(partner.id),
            onTap: () async {
              final result = await Navigator.pushNamed(
                context,
                ScreenNames.partnerProfileScreen,
                arguments: partner.id,
              );
              if (result is Map && context.mounted) {
                context.read<UserHomeCubit>().syncFollow(
                      partnerId: result['partnerId'] as String,
                      isFollowing: result['isFollowing'] as bool,
                      followersCount: result['followersCount'] as int,
                    );
              }
            },
          );
        },        ),      );
    }
    return const SizedBox.shrink();
  }
}

class _PartnerListItem extends StatelessWidget {
  final PartnerEntity partner;
  final VoidCallback onToggleFollow;
  final VoidCallback onTap;

  const _PartnerListItem({
    required this.partner,
    required this.onToggleFollow,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundImage: partner.avatarPath != null &&
                    partner.avatarPath!.isNotEmpty
                ? (partner.avatarPath!.startsWith('http')
                        ? NetworkImage(partner.avatarPath!)
                        : AssetImage(partner.avatarPath!))
                    as ImageProvider
                : const AssetImage(AppImages.partnerAvatar1),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${partner.firstname} ${partner.lastname}'.trim(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                _StarRating(rating: partner.rating),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _FollowButton(
            isFollowing: partner.isFollowing,
            onTap: onToggleFollow,
          ),
        ],
      ),
      ),
    );
  }
}

class _StarRating extends StatelessWidget {
  final double rating;
  const _StarRating({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ...List.generate(5, (i) {
          final filled = i < rating.floor();
          final half = !filled && i < rating;
          return Icon(
            half ? Icons.star_half_rounded : Icons.star_rounded,
            size: 16,
            color: filled || half ? Colors.amber : Colors.grey.shade300,
          );
        }),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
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