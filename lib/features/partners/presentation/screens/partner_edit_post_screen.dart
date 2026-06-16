import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/partners/presentation/cubits/partner_edit_post_cubit.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';

class PartnerEditPostScreen extends StatelessWidget {
  final PostEntity post;

  const PartnerEditPostScreen({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PartnerEditPostCubit>()..initialize(post),
      child: const _PartnerEditPostView(),
    );
  }
}

class _PartnerEditPostView extends StatefulWidget {
  const _PartnerEditPostView();

  @override
  State<_PartnerEditPostView> createState() => _PartnerEditPostViewState();
}

class _PartnerEditPostViewState extends State<_PartnerEditPostView> {
  final _contentController = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PartnerEditPostCubit, PartnerEditPostState>(
      listener: (context, state) {
        if (state is PartnerEditPostSuccess) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle_rounded,
                      color: Colors.white, size: 20),
                  SizedBox(width: 10),
                  Text(
                    'تم تعديل العرض بنجاح',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              backgroundColor: Colors.green.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.all(16),
            ),
          );
        } else if (state is PartnerEditPostDeleted) {
          Navigator.pop(context, 'deleted');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('تم حذف العرض'),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.all(16),
            ),
          );
        } else if (state is PartnerEditPostError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        // Initialize text controller when editing state is first set
        if (state is PartnerEditPostEditing && !_initialized) {
          _contentController.text = state.content;
          _initialized = true;
        }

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
              'تعديل العرض',
              style: TextStyle(
                color: AppColors.primary2,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          body: state is PartnerEditPostSubmitting
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : state is PartnerEditPostEditing
                  ? _buildForm(context, state)
                  : const SizedBox.shrink(),
        );
      },
    );
  }

  Widget _buildForm(BuildContext context, PartnerEditPostEditing state) {
    final cubit = context.read<PartnerEditPostCubit>();

    // Determine what image to show
    final hasNewImage = state.newImagePath != null;
    final hasExistingImage = state.post.imageUrl != null &&
        state.post.imageUrl!.isNotEmpty &&
        !state.removeExistingImage;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _EditImageWidget(
            existingImageUrl: hasExistingImage ? state.post.imageUrl : null,
            newImagePath: hasNewImage ? state.newImagePath : null,
            onPickImage: cubit.pickImage,
            onRemoveImage: cubit.removeImage,
          ),
          const SizedBox(height: 20),

          const _SectionLabel(label: 'وصف العرض'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _contentController,
            maxLines: 5,
            maxLength: 500,
            textDirection: TextDirection.rtl,
            decoration: _inputDecoration(
              hint: 'اكتب وصف العرض هنا...',
              prefixIcon: Icons.edit_note_rounded,
            ),
          ),
          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                final content = _contentController.text.trim();
                if (content.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('الرجاء كتابة وصف للعرض'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return;
                }
                cubit.submit(content: content);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text(
                'حفظ التعديلات',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () => _confirmDelete(context, cubit),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
              label: const Text(
                'حذف العرض',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, PartnerEditPostCubit cubit) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف العرض'),
        content: const Text('هل أنت متأكد من حذف هذا العرض؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              cubit.delete();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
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
    );
  }
}

// Subwidgets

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

class _EditImageWidget extends StatelessWidget {
  final String? existingImageUrl;
  final String? newImagePath;
  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;

  const _EditImageWidget({
    this.existingImageUrl,
    this.newImagePath,
    required this.onPickImage,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = newImagePath != null || existingImageUrl != null;

    return Stack(
      children: [
        GestureDetector(
          onTap: onPickImage,
          child: Container(
            width: double.infinity,
            height: 220,
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: hasImage ? AppColors.primary : Colors.black12,
                width: hasImage ? 1.5 : 1,
              ),
            ),
            child: hasImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: newImagePath != null
                        ? Image.file(File(newImagePath!), fit: BoxFit.cover)
                        : Image.network(existingImageUrl!, fit: BoxFit.cover),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_photo_alternate_rounded,
                          size: 48,
                          color: AppColors.primary.withOpacity(0.7)),
                      const SizedBox(height: 10),
                      const Text(
                        'أضف صورة للعرض',
                        style: TextStyle(
                          color: Colors.black45,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '(اختياري)',
                        style:
                            TextStyle(color: Colors.black26, fontSize: 12),
                      ),
                    ],
                  ),
          ),
        ),
        if (hasImage)
          Positioned(
            top: 8,
            left: 8,
            child: GestureDetector(
              onTap: onPickImage,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.edit_rounded,
                    color: Colors.white, size: 16),
              ),
            ),
          ),
        if (hasImage)
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: onRemoveImage,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close_rounded,
                    color: Colors.white, size: 16),
              ),
            ),
          ),
      ],
    );
  }
}
