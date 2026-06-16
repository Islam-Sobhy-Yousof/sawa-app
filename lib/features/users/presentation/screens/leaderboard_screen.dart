import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sawa_app/core/common/widgets/error/api_error_retry_view.dart';
import 'package:sawa_app/core/configs/assets/app_vectors.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/users/presentation/cubits/leaderboard_cubit.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LeaderboardCubit>()..load(),
      child: const _LeaderboardView(),
    );
  }
}

class _LeaderboardView extends StatelessWidget {
  const _LeaderboardView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'لوحة المتصدرين',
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
      body: BlocBuilder<LeaderboardCubit, LeaderboardState>(
        builder: (context, state) {
          if (state is LeaderboardLoading || state is LeaderboardInitial) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (state is LeaderboardError) {
            return ApiErrorRetryView(
              message: state.message,
              onRetry: () => context.read<LeaderboardCubit>().load(),
            );
          }
          if (state is LeaderboardLoaded) {
            return _LoadedContent(users: state.topUsers);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

// ─── Loaded Content ───────────────────────────────────────────────────────────

class _LoadedContent extends StatelessWidget {
  final List<UserEntity> users;
  const _LoadedContent({required this.users});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _HeaderCard(users: users),
          const SizedBox(height: 32),
          if (users.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Text(
                'لا يوجد بيانات بعد',
                style: TextStyle(color: Colors.black45, fontSize: 15),
              ),
            )
          else
            _PodiumRow(users: users),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

// ─── Header Card ─────────────────────────────────────────────────────────────

class _HeaderCard extends StatelessWidget {
  final List<UserEntity> users;
  const _HeaderCard({required this.users});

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
          SvgPicture.asset(AppVectors.trophy, width: 80,),
          const SizedBox(height: 10),
          const Text(
            'المتصدرون',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'أفضل ${users.length} مستخدمين من حيث النقاط',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Podium Row ───────────────────────────────────────────────────────────────

class _PodiumRow extends StatelessWidget {
  final List<UserEntity> users;
  const _PodiumRow({required this.users});

  @override
  Widget build(BuildContext context) {
    // Order: 2nd (left), 1st (center), 3rd (right)
    final first = users[0];
    final second = users.length > 1 ? users[1] : null;
    final third = users.length > 2 ? users[2] : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (second != null)
            Expanded(child: _PodiumItem(user: second, rank: 2))
          else
            const Expanded(child: SizedBox()),
          const SizedBox(width: 10),
          Expanded(child: _PodiumItem(user: first, rank: 1)),
          const SizedBox(width: 10),
          if (third != null)
            Expanded(child: _PodiumItem(user: third, rank: 3))
          else
            const Expanded(child: SizedBox()),
        ],
      ),
    );
  }
}

// ─── Podium Item ──────────────────────────────────────────────────────────────

class _PodiumItem extends StatelessWidget {
  final UserEntity user;
  final int rank;

  const _PodiumItem({required this.user, required this.rank});

  Color get _medalColor {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700);
      case 2:
        return const Color(0xFFB0BEC5);
      default:
        return const Color(0xFFCD7F32);
    }
  }

  Color get _podiumColor {
    switch (rank) {
      case 1:
        return const Color(0xFFFFF3CD);
      case 2:
        return const Color(0xFFECEFF1);
      default:
        return const Color(0xFFF3E5D0);
    }
  }

  double get _blockHeight {
    switch (rank) {
      case 1:
        return 110;
      case 2:
        return 78;
      default:
        return 56;
    }
  }

  double get _avatarRadius => rank == 1 ? 38 : 30;

  @override
  Widget build(BuildContext context) {
    final initials =
        '${user.firstname.isNotEmpty ? user.firstname[0] : ''}${user.lastname.isNotEmpty ? user.lastname[0] : ''}'
            .toUpperCase();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Medal badge
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: _medalColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: _medalColor.withOpacity(0.5),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              '$rank',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 13,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Avatar with colored ring
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: _medalColor, width: rank == 1 ? 3 : 2),
          ),
          child: CircleAvatar(
            radius: _avatarRadius,
            backgroundColor: AppColors.primary2.withOpacity(0.08),
            backgroundImage:
              user.avatarPath != null && user.avatarPath!.isNotEmpty
                ? (user.avatarPath!.startsWith('http')
                    ? NetworkImage(user.avatarPath!)
                    : AssetImage(user.avatarPath!))
                  as ImageProvider
                : null,
            child: user.avatarPath == null
                ? Text(
                    initials,
                    style: TextStyle(
                      color: AppColors.primary2,
                      fontSize: _avatarRadius * 0.55,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 8),
        // Name
        Text(
          '${user.firstname} ${user.lastname}',
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: rank == 1 ? 14 : 12,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        // Points chip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: _medalColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _medalColor.withOpacity(0.5)),
          ),
          child: Text(
            '${user.points} نقطة',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: rank == 1
                  ? const Color(0xFF9A7000)
                  : rank == 2
                      ? const Color(0xFF607D8B)
                      : const Color(0xFF8D5524),
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Podium block
        Container(
          height: _blockHeight,
          decoration: BoxDecoration(
            color: _podiumColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
            border: Border.all(color: _medalColor.withOpacity(0.4)),
          ),
          child: Center(
            child: Text(
              '#$rank',
              style: TextStyle(
                fontSize: rank == 1 ? 28 : 22,
                fontWeight: FontWeight.w900,
                color: _medalColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

