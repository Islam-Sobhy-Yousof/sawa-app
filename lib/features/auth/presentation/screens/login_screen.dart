import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:sawa_app/core/common/cubit/usecase_cubit.dart';
import 'package:sawa_app/core/common/helpers/validation/validation.dart';
import 'package:sawa_app/core/common/widgets/button/bloc_app_button.dart';
import 'package:sawa_app/core/common/widgets/labeled_field/labeled_field.dart';
import 'package:sawa_app/core/common/widgets/textfield/basic_app_textfield.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/params/login_params.dart';
import 'package:sawa_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:sawa_app/features/auth/presentation/screens/choose_avatar_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UsecaseCubit(GetIt.instance<LoginUsecase>()),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailValidation = EmailValidation();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLoginSuccess(BuildContext context, UserEntity user) {
    if (user.role == 'admin') {
      Navigator.pushNamedAndRemoveUntil(
        context,
        ScreenNames.adminMainScreen,
        (route) => false,
      );
    } else if (user.role == 'partner' && user.status == 'pending') {
      Navigator.pushNamedAndRemoveUntil(
        context,
        ScreenNames.pendingApprovalScreen,
        (route) => false,
      );
    } else if (user.role == 'partner' && user.status == 'active') {
      Navigator.pushNamedAndRemoveUntil(
        context,
        ScreenNames.partnerMainScreen,
        (_) => false,
      );
    } else if (user.role == 'partner' && user.status == 'rejected') {
      Navigator.pushNamedAndRemoveUntil(
        context,
        ScreenNames.rejectedScreen,
        (route) => false,
      );
    } else if (user.avatarPath == null || user.avatarPath!.isEmpty) {
      // User exists but has no avatar yet
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ChooseAvatarScreen(user: user)),
      );
    } else {
      Navigator.pushNamedAndRemoveUntil(
        context,
        ScreenNames.userMainScreen,
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UsecaseCubit, UsecaseState>(
      listener: (context, state) {
        if (state is UsecaseSuccess) {
          _onLoginSuccess(context, state.data as UserEntity);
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 32.0),
                    Image.asset(AppImages.appLogo, width: 250),
                    const SizedBox(height: 12),
                    Text(
                      'تسجيل الدخول',
                      style: Theme.of(
                        context,
                      ).textTheme.headlineMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 40),
                    LabeledField(
                      label: 'الإيميل',
                      field: BasicAppTextfield(
                        hintText: 'user-email',
                        keyboardType: TextInputType.emailAddress,
                        suffixIcon: const Icon(Icons.email_outlined),
                        controller: _emailController,
                        validator: _emailValidation.validate,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                      ),
                    ),
                    const SizedBox(height: 20),
                    LabeledField(
                      label: 'كلمة المرور',
                      field: BasicAppTextfield(
                        hintText: 'password',
                        fieldType: TextFieldType.passwordField,
                        controller: _passwordController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'الرجاء ادخال كلمة المرور';
                          }
                          return null;
                        },
                        suffixIcon: Icon(Icons.lock),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed:
                              () => Navigator.pushNamed(
                                context,
                                ScreenNames.resetPasswordScreen,
                              ),
                          child: const Text(
                            'هل نسيت كلمة المرور؟',
                            style: TextStyle(
                              color: AppColors.primary2,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primary2,
                            ),
                          ),
                        ),
                      ],
                    ),
                    BlocAppButton(
                      text: 'تسجيل الدخول',
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          context.read<UsecaseCubit>().execute(
                            params: LoginParams(
                              email: _emailController.text.trim(),
                              password: _passwordController.text,
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed:
                              () => Navigator.pushReplacementNamed(
                                context,
                                ScreenNames.signupAsWhoScreen,
                              ),
                          child: const Text(
                            'إنشاء حساب',
                            style: TextStyle(
                              color: AppColors.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primary,
                            ),
                          ),
                        ),
                        const Text(
                          'ليس لديك حساب؟',
                          style: TextStyle(color: Colors.black),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
