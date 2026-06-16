import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/common/widgets/error/api_error_retry_view.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/admin/presentation/cubits/partners_management_cubit.dart';
import 'package:sawa_app/features/admin/presentation/widgets/search_field.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';

class PartnersManagementScreen extends StatelessWidget {
  const PartnersManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PartnersManagementCubit>()..loadPendingPartners(),
      child: const _PartnersManagementView(),
    );
  }
}

class _PartnersManagementView extends StatelessWidget {
  const _PartnersManagementView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'إدارة طلبات الشركات',
          style: TextStyle(color: AppColors.primary2),
        ),
        // leading: Padding(
        //   padding: const EdgeInsets.only(left: 16.0),
        //   child: Image.asset(AppImages.appLogo),
        // ),
      ),
      body: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
            child: SearchField(
              onChanged: (query) =>
                  context.read<PartnersManagementCubit>().search(query),
            ),
          ),
          Expanded(
            child: BlocConsumer<PartnersManagementCubit,
                PartnersManagementState>(
              listener: (context, state) {
                if (state is PartnersManagementActionError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is PartnersManagementLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is PartnersManagementError) {
                  return ApiErrorRetryView(
                    message: state.message,
                    onRetry: () =>
                        context.read<PartnersManagementCubit>().loadPendingPartners(),
                  );
                }

                final partners = state is PartnersManagementLoaded
                    ? state.partners
                    : state is PartnersManagementActionError
                        ? state.partners
                        : <UserEntity>[];

                final processingIds = state is PartnersManagementLoaded
                    ? state.processingIds
                    : state is PartnersManagementActionError
                        ? state.processingIds
                        : <String>{};

                if (partners.isEmpty) {
                  return const Center(
                    child: Text(
                      'لا توجد طلبات معلقة',
                      style:
                          TextStyle(color: Colors.black54, fontSize: 16),
                    ),
                  );
                }

                return ListView.separated(
                  itemCount: partners.length,
                  separatorBuilder: (_, __) => const Divider(height: 0),
                  itemBuilder: (context, index) {
                    final partner = partners[index];
                    final isProcessing =
                        processingIds.contains(partner.id);
                    return _PendingPartnerItem(
                      partner: partner,
                      isProcessing: isProcessing,
                      onApprove: () => context
                          .read<PartnersManagementCubit>()
                          .approvePartner(partner.id),
                      onReject: () => context
                          .read<PartnersManagementCubit>()
                          .rejectPartner(partner.id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingPartnerItem extends StatelessWidget {
  final UserEntity partner;
  final bool isProcessing;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _PendingPartnerItem({
    required this.partner,
    required this.isProcessing,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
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
                  partner.firstname,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  partner.email,
                  style:
                      const TextStyle(color: Colors.black54, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  partner.city,
                  style:
                      const TextStyle(color: Colors.black45, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isProcessing)
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Column(
              children: [
                _ActionButton(
                  label: 'قبول',
                  color: Colors.green,
                  onTap: onApprove,
                ),
                const SizedBox(height: 8),
                _ActionButton(
                  label: 'رفض',
                  color: Colors.red,
                  onTap: onReject,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: Text(label, style: const TextStyle(fontSize: 13)),
    );
  }
}