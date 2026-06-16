import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/common/widgets/error/api_error_retry_view.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/users/presentation/cubits/rewards_cubit.dart';

import 'package:sawa_app/core/configs/constants/screen_names.dart';

// ─── Static reward data ───────────────────────────────────────────────────────

class _Reward {
  final String title;
  final String description;
  final int cost;
  final IconData icon;
  const _Reward(this.title, this.description, this.cost, this.icon);
}

const _kRewards = [
  _Reward('ترقية حجم مشروبك', 'احصل على حجم أكبر من مشروبك المفضل', 400,
      Icons.local_drink_rounded),
  _Reward('مشروبك علينا', 'مشروب مجاني من الشريك المختار', 900,
      Icons.coffee_rounded),
  _Reward('خصم 15% على فاتورتك', 'خصم على طلبك القادم لدى أي شريك', 1600,
      Icons.discount_rounded),
  _Reward('قسيمة شراء 30%', 'وفّر أكثر مع قسيمة خصم 30%', 2000,
      Icons.confirmation_num_rounded),
  _Reward('مشروب لك ولصديقك', 'مشروبان مجانيان تشاركهما مع أحد أصدقائك', 4000,
      Icons.group_rounded),
  _Reward('خصم 50% على فاتورتك', 'نصف الفاتورة علينا في زيارتك القادمة', 5000,
      Icons.star_rounded),
];

// ─── Screen ───────────────────────────────────────────────────────────────────

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RewardsCubit>()..load(),
      child: const _RewardsView(),
    );
  }
}

class _RewardsView extends StatelessWidget {
  const _RewardsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'استرداد المكافآت',
          style: TextStyle(
            color: AppColors.primary2,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.primary2),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocConsumer<RewardsCubit, RewardsState>(
        listener: (context, state) {
          if (state is RewardsRedeemSuccess) {
            _showSuccessDialog(context, state.rewardTitle, state.newPoints);
          } else if (state is RewardsRedeemFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red.shade700,
                behavior: SnackBarBehavior.floating,
              ),
            );
            // Restore loaded state so UI unlocks
            context.read<RewardsCubit>().restoreLoaded(state.points);
          }
        },
        builder: (context, state) {
          if (state is RewardsLoading || state is RewardsInitial) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (state is RewardsError) {
            return ApiErrorRetryView(
              message: state.message,
              onRetry: () => context.read<RewardsCubit>().load(),
            );
          }

          final int points;
          final bool isRedeeming;
          if (state is RewardsLoaded) {
            points = state.points;
            isRedeeming = false;
          } else if (state is RewardsRedeeming) {
            points = state.points;
            isRedeeming = true;
          } else if (state is RewardsRedeemSuccess) {
            points = state.newPoints;
            isRedeeming = false;
          } else if (state is RewardsRedeemFailure) {
            points = state.points;
            isRedeeming = false;
          } else {
            return const SizedBox.shrink();
          }

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _Header(points: points)),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: Text(
                    'العروض المتاحة',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary2,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final reward = _kRewards[index];
                      final canAfford = points >= reward.cost;
                      return _RewardCard(
                        reward: reward,
                        canAfford: canAfford,
                        isRedeeming: isRedeeming,
                        onRedeem: () => _confirmRedeem(
                            context, reward, points),
                      );
                    },
                    childCount: _kRewards.length,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmRedeem(
      BuildContext context, _Reward reward, int currentPoints) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'تأكيد الاسترداد',
          textAlign: TextAlign.right,
          style: TextStyle(
              color: AppColors.primary2, fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'هل تريد استرداد "${reward.title}"؟',
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.toll_rounded,
                    size: 16, color: AppColors.primary),
                const SizedBox(width: 4),
                Text(
                  'سيتم خصم ${reward.cost} نقطة',
                  style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'رصيدك بعد الاسترداد: ${currentPoints - reward.cost} نقطة',
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء',
                style: TextStyle(color: Colors.black54)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(
                context,
                ScreenNames.qrCodeScreen,
                arguments: {'rewardTitle': reward.title, 'cost': reward.cost},
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('استرداد'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(
      BuildContext context, String rewardTitle, int newPoints) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded,
                  color: Colors.green, size: 40),
            ),
            const SizedBox(height: 16),
            const Text(
              'تم الاسترداد بنجاح!',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary2),
            ),
            const SizedBox(height: 8),
            Text(
              'استمتع بـ "$rewardTitle"',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.toll_rounded,
                      size: 16, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    'رصيدك الحالي: $newPoints نقطة',
                    style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size(120, 44),
            ),
            child: const Text('رائع!'),
          ),
        ],
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final int points;
  const _Header({required this.points});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary2, Color(0xFF2A3199)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                )
              ],
            ),
            child: const Icon(Icons.card_giftcard_rounded,
                color: Colors.white, size: 36),
          ),
          const SizedBox(height: 14),
          const Text(
            'استرداد المكافآت',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: Colors.white.withOpacity(0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.toll_rounded,
                    color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'رصيدك: ',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14),
                ),
                Text(
                  '$points نقطة',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Reward Card ──────────────────────────────────────────────────────────────

class _RewardCard extends StatelessWidget {
  final _Reward reward;
  final bool canAfford;
  final bool isRedeeming;
  final VoidCallback onRedeem;

  const _RewardCard({
    required this.reward,
    required this.canAfford,
    required this.isRedeeming,
    required this.onRedeem,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: canAfford ? 1.0 : 0.55,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: canAfford
                ? AppColors.primary.withOpacity(0.3)
                : Colors.black.withOpacity(0.07),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Row(
            children: [
              // Redeem button
              SizedBox(
                height: 42,
                child: ElevatedButton(
                  onPressed: (canAfford && !isRedeeming) ? onRedeem : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.black12,
                    disabledForegroundColor: Colors.black38,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  child: isRedeeming && canAfford
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('استرداد',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 12),
              // Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: canAfford
                      ? AppColors.primary.withOpacity(0.08)
                      : Colors.black.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(reward.icon,
                    size: 22,
                    color: canAfford ? AppColors.primary : Colors.black26),
              ),
              const SizedBox(width: 12),
              // Title + cost
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      reward.title,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color:
                            canAfford ? AppColors.primary2 : Colors.black38,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      reward.description,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.black54.withOpacity(canAfford ? 1 : 0.5),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(Icons.toll_rounded,
                            size: 13,
                            color: canAfford
                                ? AppColors.primary
                                : Colors.black26),
                        const SizedBox(width: 3),
                        Text(
                          '${reward.cost} نقطة',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: canAfford
                                ? AppColors.primary
                                : Colors.black26,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

