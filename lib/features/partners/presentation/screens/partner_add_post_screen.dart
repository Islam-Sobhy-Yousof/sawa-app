import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/partners/presentation/cubits/partner_add_post_cubit.dart';

class PartnerAddPostScreen extends StatelessWidget {
  const PartnerAddPostScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PartnerAddPostCubit>(),
      child: const _PartnerAddPostView(),
    );
  }
}

class _PartnerAddPostView extends StatefulWidget {
  const _PartnerAddPostView();

  @override
  State<_PartnerAddPostView> createState() => _PartnerAddPostViewState();
}

class _PartnerAddPostViewState extends State<_PartnerAddPostView> {
  final _contentController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PartnerAddPostCubit, PartnerAddPostState>(
      listener: (context, state) {
        if (state is PartnerAddPostSuccess) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle_rounded,
                      color: Colors.white, size: 20),
                  SizedBox(width: 10),
                  Text(
                    'تم نشر العرض بنجاح',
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
        } else if (state is PartnerAddPostError) {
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
              'اضافة عرض',
              style: TextStyle(
                color: AppColors.primary2,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          body: state is PartnerAddPostSubmitting
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: AppColors.primary),
                      SizedBox(height: 16),
                      Text('جاري نشر العرض...',
                          style: TextStyle(color: AppColors.primary2)),
                    ],
                  ),
                )
              : _buildForm(context, state),
        );
      },
    );
  }

  Widget _buildForm(BuildContext context, PartnerAddPostState state) {
    final imagePath =
        state is PartnerAddPostReady ? state.pickedImagePath : null;
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _ImagePickerWidget(imagePath: imagePath),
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
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'الرجاء كتابة وصف للعرض' : null,
            ),
            const SizedBox(height: 32),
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
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text(
                  'نشر العرض',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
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
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context
        .read<PartnerAddPostCubit>()
        .submit(content: _contentController.text.trim());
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
    final cubit = context.read<PartnerAddPostCubit>();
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
                    style: TextStyle(color: Colors.black26, fontSize: 12),
                  ),
                ],
              ),
      ),
    );
  }
}
