import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/users/domain/entities/partner_entity.dart';
import 'package:sawa_app/features/users/presentation/cubits/add_post_cubit.dart';

class AddPostScreen extends StatelessWidget {
  const AddPostScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AddPostCubit>()..loadPartners(),
      child: const _AddPostView(),
    );
  }
}

class _AddPostView extends StatefulWidget {
  const _AddPostView();

  @override
  State<_AddPostView> createState() => _AddPostViewState();
}

class _AddPostViewState extends State<_AddPostView> {
  final _contentController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddPostCubit, AddPostState>(
      listener: (context, state) {
        if (state is AddPostSuccess) {
          final messenger = ScaffoldMessenger.of(context);
          Navigator.pop(context, true);
          messenger.showSnackBar(_buildSuccessSnackBar());
        } else if (state is AddPostError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
          // Reload ready state after error
          context.read<AddPostCubit>().loadPartners();
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: AppColors.primary2, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'إضافة منشور',
              style: TextStyle(
                color: AppColors.primary2,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          body: switch (state) {
            AddPostPartnersLoading() => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            AddPostError() => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message,
                        style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: context.read<AddPostCubit>().loadPartners,
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
            AddPostReady() => _AddPostForm(
                state: state,
                contentController: _contentController,
                formKey: _formKey,
              ),
            AddPostSubmitting() => const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppColors.primary),
                    SizedBox(height: 16),
                    Text('جاري نشر المنشور...',
                        style: TextStyle(color: AppColors.primary2)),
                  ],
                ),
              ),
            _ => const SizedBox.shrink(),
          },
        );
      },
    );
  }

  SnackBar _buildSuccessSnackBar() {
    return SnackBar(
      content: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              color: Colors.white, size: 20),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'تم اضافة المنشور بنجاح    +50 نقطه',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '+50',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: Colors.green.shade600,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    );
  }
}

class _AddPostForm extends StatelessWidget {
  final AddPostReady state;
  final TextEditingController contentController;
  final GlobalKey<FormState> formKey;

  const _AddPostForm({
    required this.state,
    required this.contentController,
    required this.formKey,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Image Picker
            _ImagePickerWidget(imagePath: state.pickedImagePath),
            const SizedBox(height: 20),

            // Content field
            _SectionLabel(label: 'التعليق'),
            const SizedBox(height: 8),
            TextFormField(
              controller: contentController,
              maxLines: 4,
              maxLength: 300,
              textDirection: TextDirection.rtl,
              decoration: _inputDecoration(
                hint: 'اكتب تعليقك هنا...',
                prefixIcon: Icons.edit_note_rounded,
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'الرجاء كتابة تعليق' : null,
            ),
            const SizedBox(height: 20),

            // Partner selector
            _SectionLabel(label: 'اختر شريكاً'),
            const SizedBox(height: 8),
            _PartnerSelector(
              partners: state.partners,
              selected: state.selectedPartner,
            ),
            const SizedBox(height: 20),

            // Star rating
            _SectionLabel(label: 'تقييم الشريك'),
            const SizedBox(height: 8),
            _StarRatingWidget(currentRating: state.rating),
            if (state.rating == 0)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'الرجاء اختيار تقييم',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            const SizedBox(height: 32),

            // Submit button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => _submit(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'نشر المنشور',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    final cubit = context.read<AddPostCubit>();
    final currentState = cubit.state;
    if (currentState is! AddPostReady) return;

    bool valid = formKey.currentState?.validate() ?? false;

    if (currentState.selectedPartner == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء اختيار شريك'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      valid = false;
    }

    if (currentState.rating == 0) {
      valid = false;
    }

    if (!valid) return;

    cubit.submit(content: contentController.text.trim());
  }

  InputDecoration _inputDecoration(
      {required String hint, required IconData prefixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintTextDirection: TextDirection.rtl,
      hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
      prefixIcon: Icon(prefixIcon, color: AppColors.primary, size: 20),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black12),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }
}

// ─── Sub-widgets ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.primary2,
      ),
    );
  }
}

class _ImagePickerWidget extends StatelessWidget {
  final String? imagePath;
  const _ImagePickerWidget({this.imagePath});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AddPostCubit>();
    return GestureDetector(
      onTap: cubit.pickImage,
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: imagePath != null ? AppColors.primary : Colors.black12,
            width: imagePath != null ? 1.5 : 1,
            style: BorderStyle.solid,
          ),
        ),
        child: imagePath != null
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Image.file(File(imagePath!), fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: cubit.removeImage,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.close_rounded,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_rounded,
                      size: 48, color: AppColors.primary.withOpacity(0.7)),
                  const SizedBox(height: 10),
                  const Text(
                    'أضف صورة للمنشور',
                    style: TextStyle(
                      color: Colors.black45,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '(اختياري)',
                    style: TextStyle(color: Colors.black26, fontSize: 12),
                  ),
                ],
              ),
      ),
    );
  }
}

class _PartnerSelector extends StatelessWidget {
  final List<PartnerEntity> partners;
  final PartnerEntity? selected;

  const _PartnerSelector({required this.partners, this.selected});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showPartnerSheet(context),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected != null ? AppColors.primary : Colors.black12,
            width: selected != null ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.business_rounded,
              color: selected != null ? AppColors.primary : Colors.black38,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                selected != null
                    ? '${selected!.firstname} ${selected!.lastname}'
                    : 'اختر شريكاً للمنشور...',
                style: TextStyle(
                  fontSize: 14,
                  color:
                      selected != null ? Colors.black87 : Colors.black38,
                  fontWeight: selected != null
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: selected != null ? AppColors.primary : Colors.black26,
            ),
          ],
        ),
      ),
    );
  }

  void _showPartnerSheet(BuildContext context) {
    final cubit = context.read<AddPostCubit>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _PartnerPickerSheet(
        partners: partners,
        selected: selected,
        onSelect: (p) {
          cubit.selectPartner(p);
          Navigator.pop(context);
        },
      ),
    );
  }
}

class _PartnerPickerSheet extends StatefulWidget {
  final List<PartnerEntity> partners;
  final PartnerEntity? selected;
  final ValueChanged<PartnerEntity> onSelect;

  const _PartnerPickerSheet({
    required this.partners,
    required this.selected,
    required this.onSelect,
  });

  @override
  State<_PartnerPickerSheet> createState() => _PartnerPickerSheetState();
}

class _PartnerPickerSheetState extends State<_PartnerPickerSheet> {
  String _search = '';

  List<PartnerEntity> get _filtered => _search.isEmpty
      ? widget.partners
      : widget.partners
          .where((p) =>
              '${p.firstname} ${p.lastname}'
                  .toLowerCase()
                  .contains(_search.toLowerCase()))
          .toList();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            children: [
              // Handle
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'اختر شريكاً',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary2,
                ),
              ),
              const SizedBox(height: 14),
              // Search
              TextField(
                onChanged: (v) => setState(() => _search = v),
                textDirection: TextDirection.rtl,
                decoration: InputDecoration(
                  hintText: 'ابحث عن شريك...',
                  hintTextDirection: TextDirection.rtl,
                  prefixIcon:
                      const Icon(Icons.search_rounded, color: Colors.black38),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: _filtered.isEmpty
                    ? const Center(
                        child: Text('لا توجد نتائج',
                            style: TextStyle(color: Colors.black45)))
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: _filtered.length,
                        itemBuilder: (_, i) {
                          final p = _filtered[i];
                          final isSelected = widget.selected?.id == p.id;
                          return ListTile(
                            onTap: () => widget.onSelect(p),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            tileColor: isSelected
                                ? AppColors.primary.withOpacity(0.08)
                                : null,
                            leading: CircleAvatar(
                              backgroundImage: AssetImage(p.avatarPath ?? ''),
                            ),
                            title: Text(
                              '${p.firstname} ${p.lastname}',
                              style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.normal,
                                color: AppColors.primary2,
                              ),
                            ),
                            trailing: isSelected
                                ? const Icon(Icons.check_circle_rounded,
                                    color: AppColors.primary)
                                : null,
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StarRatingWidget extends StatelessWidget {
  final double currentRating;
  const _StarRatingWidget({required this.currentRating});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AddPostCubit>();
    return Row(
      children: List.generate(5, (index) {
        final starValue = (index + 1).toDouble();
        final filled = currentRating >= starValue;
        final half = !filled && currentRating >= starValue - 0.5;
        return GestureDetector(
          onTap: () => cubit.setRating(starValue),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Icon(
              half
                  ? Icons.star_half_rounded
                  : filled
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
              color: (filled || half) ? Colors.amber : Colors.black26,
              size: 38,
            ),
          ),
        );
      }),
    );
  }
}
