import 'package:flutter/material.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';

// ─── Dynamic challenge data ───────────────────────────────────────────────────

class _Challenge {
  final String title;
  final int points;
  final IconData icon;
  const _Challenge(this.title, this.points, this.icon);
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  late Future<List<_Challenge>> _futureChallenges;

  @override
  void initState() {
    super.initState();
    _futureChallenges = _loadChallenges();
  }

  Future<List<_Challenge>> _loadChallenges() async {
    final result = await sl<UserHomeRepository>().getChallengesSnapshot();

    if (result is Success<Map<String, int>>) {
      final data = result.data;
      final followTarget = data['follow_target'] ?? 3;
      final followReward = data['follow_reward'] ?? 60;
      final postTarget = data['post_target'] ?? 5;
      final postReward = data['post_reward'] ?? 180;
      final commentReward = data['comment_reward'] ?? 40;

      return [
        const _Challenge('أضف تقييماً', 50, Icons.add_a_photo_rounded),
        const _Challenge('امسح الـ QR كود', 100, Icons.qr_code_scanner_rounded),
        _Challenge('تابع $followTarget شركاء', followReward,
            Icons.storefront_rounded),
        _Challenge('أضف تعليقاً على منشور', commentReward,
            Icons.chat_bubble_outline_rounded),
        _Challenge('انشر $postTarget صور', postReward,
            Icons.photo_library_rounded),
      ];
    }

    // Fallback defaults
    return const [
      _Challenge('أضف تقييماً', 50, Icons.add_a_photo_rounded),
      _Challenge('امسح الـ QR كود', 100, Icons.qr_code_scanner_rounded),
      _Challenge('تابع 3 شركاء', 60, Icons.storefront_rounded),
      _Challenge('أضف تعليقاً على منشور', 40, Icons.chat_bubble_outline_rounded),
      _Challenge('انشر 5 صور', 180, Icons.photo_library_rounded),
    ];
  }

  Future<void> _refresh() async {
    final next = _loadChallenges();
    setState(() => _futureChallenges = next);
    await next;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'التحديات',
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
      body: FutureBuilder<List<_Challenge>>(
        future: _futureChallenges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final challenges = snapshot.data ?? const <_Challenge>[];

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _Header()),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
                    child: Text(
                      'التحديات المتاحة',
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
                      (context, index) => _ChallengeCard(
                        challenge: challenges[index],
                      ),
                      childCount: challenges.length,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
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
            child: const Icon(Icons.flag_rounded, color: Colors.white, size: 36),
          ),
          const SizedBox(height: 14),
          const Text(
            'أكمل التحديات واكسب النقاط',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'كل تحدٍّ يمنحك نقاطاً تقربك من المستوى التالي',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Challenge Card ───────────────────────────────────────────────────────────

class _ChallengeCard extends StatelessWidget {
  final _Challenge challenge;

  const _ChallengeCard({required this.challenge});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.25)),
        boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                )
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            // Points badge
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color:  AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '+${challenge.points}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Icon
            Icon(
              challenge.icon,
              size: 22,
              color: AppColors.primary2.withOpacity(0.5),
            ),
            const SizedBox(width: 10),
            // Title
            Expanded(
              child: Text(
                challenge.title,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

