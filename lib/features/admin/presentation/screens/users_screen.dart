import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/common/widgets/error/api_error_retry_view.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/admin/presentation/cubits/users_cubit.dart';
import 'package:sawa_app/features/admin/presentation/widgets/search_field.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<UsersCubit>()..loadUsers(),
      child: const _UsersView(),
    );
  }
}

class _UsersView extends StatelessWidget {
  const _UsersView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'حسابات المستخدمين',
          style: TextStyle(color: AppColors.primary2),
        ),
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Image.asset(AppImages.appLogo),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
            child: SearchField(
              onChanged: (query) =>
                  context.read<UsersCubit>().search(query),
            ),
          ),
          Expanded(
            child: BlocBuilder<UsersCubit, UsersState>(
              builder: (context, state) {
                if (state is UsersLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is UsersError) {
                  return ApiErrorRetryView(
                    message: state.message,
                    onRetry: () => context.read<UsersCubit>().loadUsers(),
                  );
                }
                if (state is UsersLoaded) {
                  if (state.users.isEmpty) {
                    return const Center(
                      child: Text(
                        'لا يوجد مستخدمون',
                        style: TextStyle(color: Colors.black54, fontSize: 16),
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: state.users.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 0),
                    itemBuilder: (context, index) {
                      final user = state.users[index];
                      return _UserListItem(user: user);
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _UserListItem extends StatelessWidget {
  final UserEntity user;
  const _UserListItem({required this.user});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        ScreenNames.otherUserProfileScreen,
        arguments: user.id,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundImage: user.avatarPath != null && user.avatarPath!.isNotEmpty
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
                  const SizedBox(height: 2),
                  Text(
                    user.email,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
