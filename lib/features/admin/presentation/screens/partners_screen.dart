import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/common/widgets/error/api_error_retry_view.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/admin/presentation/cubits/partners_cubit.dart';
import 'package:sawa_app/features/admin/presentation/widgets/search_field.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';

class PartnersScreen extends StatelessWidget {
  const PartnersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PartnersCubit>()..loadPartners(),
      child: const _PartnersView(),
    );
  }
}

class _PartnersView extends StatelessWidget {
  const _PartnersView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'حسابات الشركات',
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
                  context.read<PartnersCubit>().search(query),
            ),
          ),
          Expanded(
            child: BlocBuilder<PartnersCubit, PartnersState>(
              builder: (context, state) {
                if (state is PartnersLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is PartnersError) {
                  return ApiErrorRetryView(
                    message: state.message,
                    onRetry: () => context.read<PartnersCubit>().loadPartners(),
                  );
                }
                if (state is PartnersLoaded) {
                  if (state.partners.isEmpty) {
                    return const Center(
                      child: Text(
                        'لا يوجد شركاء',
                        style: TextStyle(color: Colors.black54, fontSize: 16),
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: state.partners.length,
                    separatorBuilder: (_, __) => const Divider(height: 0),
                    itemBuilder: (context, index) {
                      final partner = state.partners[index];
                      return _PartnerListItem(partner: partner);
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

class _PartnerListItem extends StatelessWidget {
  final UserEntity partner;
  const _PartnerListItem({required this.partner});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.pushNamed(
          context,
          ScreenNames.adminPartnerProfileScreen,
          arguments: partner.id,
        ),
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
                    partner.firstname,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    partner.email,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: partner.status == 'pending'
                          ? Colors.orange.shade100
                          : partner.status == 'rejected'
                          ? Colors.red.shade100
                          : Colors.green.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      partner.status == 'pending' 
                                        ? 'قيد المراجعة' 
                                        : partner.status == 'rejected' 
                                        ? 'مرفوض' 
                                        : 'نشط',
                      style: TextStyle(
                        fontSize: 11,
                        color: partner.status == 'pending'
                            ? Colors.orange.shade800
                            : partner.status == 'rejected'
                            ? Colors.red.shade800
                            : Colors.green.shade800,
                        fontWeight: FontWeight.w600,
                      ),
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