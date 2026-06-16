import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/core/common/cubit/usecase_cubit.dart';
import 'package:sawa_app/core/common/widgets/button/bloc_app_button.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/params/update_avatar_params.dart';
import 'package:sawa_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:sawa_app/features/auth/domain/usecases/update_avatar_usecase.dart';
import 'package:get_it/get_it.dart';

class ChooseAvatarScreen extends StatefulWidget {
  final UserEntity? user;
  const ChooseAvatarScreen({super.key, this.user});

  @override
  State<ChooseAvatarScreen> createState() => _ChooseAvatarScreenState();
}

class _ChooseAvatarScreenState extends State<ChooseAvatarScreen> {
  String? _selectedAvatar;
  String? _pickedImagePath;
  UserEntity? _user;
  bool _loadingUser = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.user != null) {
      _user = widget.user;
    } else {
      _fetchUser();
    }
  }

  Future<void> _fetchUser() async {
    setState(() => _loadingUser = true);
    final result = await sl<GetCurrentUserUsecase>().call();
    if (result is Success<UserEntity?> && result.data != null) {
      setState(() => _user = result.data);
    }
    setState(() => _loadingUser = false);
  }

  List<String> get _avatars => _user?.role == 'partner'
      ? AppImages.partnerAvatars
      : AppImages.userAvatars;

  bool get _isPartner => _user?.role == 'partner';

  Future<void> _pickImageFromGallery() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null) return;
    setState(() => _pickedImagePath = file.path);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UsecaseCubit(GetIt.instance<UpdateAvatarUsecase>()),
      child: BlocConsumer<UsecaseCubit, UsecaseState>(
        listener: (context, state) {
          if (state is UsecaseSuccess) {
            final destination = _user?.role == 'partner'
                ? ScreenNames.pendingApprovalScreen
                : ScreenNames.userMainScreen;
            Navigator.pushNamedAndRemoveUntil(
              context,
              destination,
              (route) => false,
            );
          } else if (state is UsecaseFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 32),
                    Image.asset(AppImages.appLogo, width: 200),
                    const SizedBox(height: 16),
                    Text(
                      'اختر صورتك',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: AppColors.primary2,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isPartner
                          ? 'اختر صورة من المعرض لحساب الشريك'
                          : 'اختر الصورة التي تمثلك',
                      style: const TextStyle(
                          color: Colors.black54, fontSize: 16),
                    ),
                    const SizedBox(height: 32),
                    Expanded(
                      child: _isPartner
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: _pickImageFromGallery,
                                  child: Container(
                                    width: 170,
                                    height: 170,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: AppColors.primary,
                                        width: 1.8,
                                      ),
                                      color: Colors.grey.shade100,
                                    ),
                                    child: _pickedImagePath == null
                                        ? const Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                  Icons.add_a_photo_rounded,
                                                  color: AppColors.primary,
                                                  size: 34),
                                              SizedBox(height: 10),
                                              Text(
                                                'اختر صورة',
                                                style: TextStyle(
                                                  color: AppColors.primary2,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          )
                                        : ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            child: Image.file(
                                              File(_pickedImagePath!),
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextButton.icon(
                                  onPressed: _pickImageFromGallery,
                                  icon: const Icon(Icons.photo_library_outlined),
                                  label: const Text('اختيار/تغيير الصورة'),
                                ),
                              ],
                            )
                          : GridView.builder(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                              ),
                              itemCount: _avatars.length,
                              itemBuilder: (context, index) {
                                final avatarPath = _avatars[index];
                                final isSelected =
                                    _selectedAvatar == avatarPath;
                                return GestureDetector(
                                  onTap: () => setState(
                                      () => _selectedAvatar = avatarPath),
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 200),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primary
                                            : Colors.grey.shade300,
                                        width: isSelected ? 3 : 1.5,
                                      ),
                                      boxShadow: isSelected
                                          ? [
                                              BoxShadow(
                                                color: AppColors.primary
                                                    .withOpacity(0.3),
                                                blurRadius: 12,
                                                spreadRadius: 2,
                                              )
                                            ]
                                          : [],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.asset(
                                        avatarPath,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 24),
                    if (_loadingUser)
                      const CircularProgressIndicator()
                    else
                      BlocAppButton(
                        text: 'التالي',
                        onPressed: () {
                          final selectedPath =
                              _isPartner ? _pickedImagePath : _selectedAvatar;
                          if (selectedPath == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(_isPartner
                                    ? 'الرجاء اختيار صورة من المعرض'
                                    : 'الرجاء اختيار صورة'),
                                backgroundColor: Colors.orange,
                              ),
                            );
                            return;
                          }
                          if (_user == null) return;
                          context.read<UsecaseCubit>().execute(
                                params: UpdateAvatarParams(
                                  userId: _user!.id,
                                  avatarPath: selectedPath,
                                ),
                              );
                        },
                      ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
