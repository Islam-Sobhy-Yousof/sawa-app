import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sawa_app/core/common/widgets/error/api_error_retry_view.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/users/presentation/cubits/awards_cubit.dart';

class AwardsScreen extends StatelessWidget {
  const AwardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AwardsCubit>(),
      child: const _AwardsView(),
    );
  }
}

class _AwardsView extends StatelessWidget {
  const _AwardsView();

  void initialize(BuildContext context) async {
    await context.read<AwardsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    initialize(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          'الجوائز',
          style: TextStyle(
            color: AppColors.primary2,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: BlocBuilder<AwardsCubit, AwardsState>(
        builder: (context, state) {
          if (state is AwardsLoading || state is AwardsInitial) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (state is AwardsError) {
            return ApiErrorRetryView(
              message: state.message,
              onRetry: () => context.read<AwardsCubit>().load(),
            );
          }
          if (state is AwardsLoaded) {
            return _LoadedContent(state: state);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _LoadedContent extends StatelessWidget {
  final AwardsLoaded state;
  const _LoadedContent({required this.state});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context.read<AwardsCubit>().load(),
      child: CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // ── Points & Level Header ─────────────────────────────────────
        SliverToBoxAdapter(child: _PointsHeader(state: state)),

        // ── Action Buttons ───────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              children: [
                _ActionButton(
                  icon: Icons.leaderboard_rounded,
                  label: 'عرض لوحة المتصدرين',
                  onTap: () => Navigator.pushNamed(
                      context, ScreenNames.leaderboardScreen),
                ),
                const SizedBox(height: 10),
                _ActionButton(
                  icon: Icons.flag_rounded,
                  label: 'عرض التحديات',
                  onTap: () => Navigator.pushNamed(
                      context, ScreenNames.challengesScreen),
                ),
                const SizedBox(height: 10),
                _ActionButton(
                  icon: Icons.card_giftcard_rounded,
                  label: 'استرداد المكافآت',
                  onTap: () => Navigator.pushNamed(
                      context, ScreenNames.rewardsScreen),
                ),
              ],
            ),
          ),
        ),

        // ── Tiers Section Title ──────────────────────────────────────
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Text(
              'المستويات',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.primary2,
              ),
            ),
          ),
        ),

        // ── Tiers List ───────────────────────────────────────────────
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _TierItem(
              tier: kAwardTiers[index],
              tierIndex: index,
              currentIndex: state.tierIndex,
              userPoints: state.lifetimePoints,
            ),
            childCount: kAwardTiers.length,
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
      ),
    );
  }
}

// ─── Points Header ────────────────────────────────────────────────────────────

class _PointsHeader extends StatelessWidget {
  final AwardsLoaded state;
  const _PointsHeader({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary2, Color(0xFF2A3199)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary2.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // SVG Icon + Title
            SvgPicture.asset(
              state.currentTier.svgPath,
              width: 80,
              height: 80,
            ),
            const SizedBox(height: 8),
            Text(
              state.currentTier.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'المستوى ${state.tierIndex + 1} من ${kAwardTiers.length}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 20),
            // Points value
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '${state.points}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'نقطة',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'عدد النقاط الحالية',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 20),
            // Progress bar
            if (state.nextTier != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    state.currentTier.title,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.7), fontSize: 11),
                  ),
                  Text(
                    state.nextTier!.title,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.7), fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: state.progressToNext,
                  minHeight: 8,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primary),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'تحتاج ${state.pointsToNext} نقطة للمستوى التالي',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ] else
              Text(
                '🎉 لقد وصلت إلى أعلى مستوى!',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Action Button ────────────────────────────────────────────────────────────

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
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded,
                  size: 15, color: Colors.black26),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Tier Item ────────────────────────────────────────────────────────────────

class _TierItem extends StatelessWidget {
  final AwardTier tier;
  final int tierIndex;
  final int currentIndex;
  final int userPoints;

  const _TierItem({
    required this.tier,
    required this.tierIndex,
    required this.currentIndex,
    required this.userPoints,
  });

  @override
  Widget build(BuildContext context) {
    final isEarned = tierIndex < currentIndex;
    final isCurrent = tierIndex == currentIndex;
    final isLocked = tierIndex > currentIndex;

    Color bgColor;
    Color borderColor;
    Widget trailingWidget;

    if (isCurrent) {
      bgColor = AppColors.primary.withOpacity(0.06);
      borderColor = AppColors.primary;
      trailingWidget = Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          'مستواك الحالي',
          style: TextStyle(
              color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
        ),
      );
    } else if (isEarned) {
      bgColor = Colors.green.withOpacity(0.05);
      borderColor = Colors.green.withOpacity(0.3);
      trailingWidget = const Icon(Icons.check_circle_rounded,
          color: Colors.green, size: 24);
    } else {
      bgColor = Colors.white;
      borderColor = Colors.black.withOpacity(0.06);
      trailingWidget =
          const Icon(Icons.lock_outline_rounded, color: Colors.black26, size: 22);
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // Tier number
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isCurrent
                    ? AppColors.primary
                    : isEarned
                        ? Colors.green
                        : Colors.black12,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${tierIndex + 1}',
                  style: TextStyle(
                    color: isLocked ? Colors.black45 : Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Emoji + title + points range
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Opacity(
                        opacity: isLocked ? 0.3 : 1.0,
                        child: SvgPicture.asset(
                          tier.svgPath,
                          width: 28,
                          height: 28,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tier.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isLocked ? Colors.black38 : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    tier.rangeLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: isLocked ? Colors.black26 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            trailingWidget,
          ],
        ),
      ),
    );
  }
}
