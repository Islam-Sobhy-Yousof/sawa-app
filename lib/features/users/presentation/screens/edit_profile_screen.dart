import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/common/widgets/error/api_error_retry_view.dart';
import 'package:sawa_app/core/common/widgets/city_selector/city_selector_field.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/users/presentation/cubits/edit_profile_cubit.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<EditProfileCubit>()..load(),
      child: const _EditProfileView(),
    );
  }
}

class _EditProfileView extends StatelessWidget {
  const _EditProfileView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EditProfileCubit, EditProfileState>(
      builder: (context, state) {
        if (state is EditProfileLoading) {
          return const Scaffold(
            body: Center(
                child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }
        if (state is EditProfileError) {
          return Scaffold(
            body: ApiErrorRetryView(
              message: state.message,
              onRetry: () => context.read<EditProfileCubit>().load(),
            ),
          );
        }
        if (state is EditProfileLoaded ||
            state is EditProfileSaving ||
            state is EditProfileSaved) {
          final user = switch (state) {
            EditProfileLoaded(user: final u) => u,
            EditProfileSaved(user: final u) => u,
            _ => null,
          };
          if (user == null) return const SizedBox.shrink();
          return _EditForm(user: user, isSaving: state is EditProfileSaving);
        }
        return const Scaffold(body: SizedBox.shrink());
      },
    );
  }
}

class _EditForm extends StatefulWidget {
  final UserEntity user;
  final bool isSaving;

  const _EditForm({required this.user, required this.isSaving});

  @override
  State<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends State<_EditForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstnameCtrl;
  late final TextEditingController _lastnameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _cityCtrl;
  String? _selectedAvatar;

  @override
  void initState() {
    super.initState();
    _firstnameCtrl = TextEditingController(text: widget.user.firstname);
    _lastnameCtrl = TextEditingController(text: widget.user.lastname);
    _phoneCtrl = TextEditingController(text: widget.user.phone);
    _cityCtrl = TextEditingController(text: widget.user.city);
    _selectedAvatar = widget.user.avatarPath;
  }

  @override
  void dispose() {
    _firstnameCtrl.dispose();
    _lastnameCtrl.dispose();
    _phoneCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<EditProfileCubit, EditProfileState>(
      listener: (context, state) {
        if (state is EditProfileSaved) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('تم تحديث الحساب بنجاح'),
              backgroundColor: Colors.green.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.all(16),
            ),
          );
        } else if (state is EditProfileError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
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
            'تحرير الحساب',
            style: TextStyle(
              color: AppColors.primary2,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _AvatarPicker(
                    selected: _selectedAvatar,
                    avatars: AppImages.userAvatars,
                    onSelect: (path) => setState(() => _selectedAvatar = path),
                  ),
                  const SizedBox(height: 28),
              
                  // email is read only
                  _SectionLabel(label: 'البريد الإلكتروني'),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.email_outlined,
                            color: Colors.black38, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          widget.user.email,
                          style: const TextStyle(
                              color: Colors.black45, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
              
                  // First name
                  _SectionLabel(label: 'الاسم الأول'),
                  const SizedBox(height: 8),
                  _InputField(
                    controller: _firstnameCtrl,
                    icon: Icons.person_outline_rounded,
                    hint: 'الاسم الأول',
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'الرجاء إدخال الاسم الأول'
                        : null,
                  ),
                  const SizedBox(height: 20),
              
                  // Last name
                  _SectionLabel(label: 'الاسم الأخير'),
                  const SizedBox(height: 8),
                  _InputField(
                    controller: _lastnameCtrl,
                    icon: Icons.person_outline_rounded,
                    hint: 'الاسم الأخير',
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'الرجاء إدخال الاسم الأخير'
                        : null,
                  ),
                  const SizedBox(height: 20),
              
                  // Phone
                  _SectionLabel(label: 'رقم الجوال'),
                  const SizedBox(height: 8),
                  _InputField(
                    controller: _phoneCtrl,
                    icon: Icons.phone_outlined,
                    hint: 'رقم الجوال',
                    keyboardType: TextInputType.phone,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'الرجاء إدخال رقم الجوال'
                        : null,
                  ),
                  const SizedBox(height: 20),
              
                  // City
                  _SectionLabel(label: 'المدينة'),
                  const SizedBox(height: 8),
                  CitySelectorField(
                    controller: _cityCtrl,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'الرجاء اختيار المدينة'
                        : null,
                  ),
                  const SizedBox(height: 32),
              
                  // Save button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: widget.isSaving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            AppColors.primary.withOpacity(0.5),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: widget.isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2.5),
                            )
                          : const Text(
                              'حفظ التغييرات',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<EditProfileCubit>().save(
          firstname: _firstnameCtrl.text.trim(),
          lastname: _lastnameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          city: _cityCtrl.text.trim(),
          avatarPath: _selectedAvatar,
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

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final IconData icon;
  final String hint;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const _InputField({
    required this.controller,
    required this.icon,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textDirection: TextDirection.rtl,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        hintText: hint,
        hintTextDirection: TextDirection.rtl,
        hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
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
          borderSide:
              const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
    );
  }
}

class _AvatarPicker extends StatelessWidget {
  final String? selected;
  final List<String> avatars;
  final ValueChanged<String> onSelect;

  const _AvatarPicker({
    required this.selected,
    required this.avatars,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Current big avatar
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            CircleAvatar(
              radius: 52,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              backgroundImage: selected != null && selected!.isNotEmpty
                  ? AssetImage(selected!)
                  : const AssetImage(AppImages.userAvatar1),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child:
                  const Icon(Icons.edit_rounded, color: Colors.white, size: 14),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'اختر صورة الملف الشخصي',
          style: TextStyle(
              fontSize: 13,
              color: Colors.black45,
              fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 12),
        // Avatar grid row
        SizedBox(
          height: 60,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: avatars.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final isSelected = selected == avatars[i];
              return GestureDetector(
                onTap: () => onSelect(avatars[i]),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? AppColors.primary : Colors.black12,
                      width: isSelected ? 3 : 1.5,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 28,
                    backgroundImage: AssetImage(avatars[i]),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
