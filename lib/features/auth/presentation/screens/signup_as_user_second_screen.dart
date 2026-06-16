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
import 'package:sawa_app/features/auth/domain/params/signup_user_params.dart';
import 'package:sawa_app/features/auth/domain/usecases/signup_user_usecase.dart';
import 'package:sawa_app/features/auth/presentation/screens/choose_avatar_screen.dart';
import 'package:sawa_app/features/auth/presentation/screens/signup_as_user_first_screen.dart';

class SignupAsUserSecondScreen extends StatelessWidget {
  const SignupAsUserSecondScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UsecaseCubit(GetIt.instance<SignupUserUsecase>()),
      child: const _SignupAsUserSecondView(),
    );
  }
}

class _SignupAsUserSecondView extends StatefulWidget {
  const _SignupAsUserSecondView();

  @override
  State<_SignupAsUserSecondView> createState() =>
      _SignupAsUserSecondViewState();
}

class _SignupAsUserSecondViewState extends State<_SignupAsUserSecondView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _emailValidation = EmailValidation();
  final _passwordValidation = PasswordValidation();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firstStepData =
        ModalRoute.of(context)!.settings.arguments as UserSignupFirstStepData;

    return BlocConsumer<UsecaseCubit, UsecaseState>(
      listener: (context, state) {
        if (state is UsecaseSuccess) {
          final user = state.data as UserEntity;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => ChooseAvatarScreen(user: user),
            ),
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
                      'إنشاء حساب جديد',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: AppColors.primary2,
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
                        validator: _passwordValidation.validate,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        suffixIcon: Icon(Icons.lock),
                      ),
                    ),
                    const SizedBox(height: 24),
                    BlocAppButton(
                      text: 'إنشاء حساب',
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          context.read<UsecaseCubit>().execute(
                                params: SignupUserParams(
                                  firstname: firstStepData.firstname,
                                  lastname: firstStepData.lastname,
                                  phone: firstStepData.phone,
                                  city: firstStepData.city,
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
                          onPressed: () => Navigator.pushReplacementNamed(
                              context, ScreenNames.loginScreen),
                          child: const Text(
                            'تسجيل دخول',
                            style: TextStyle(
                              color: AppColors.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primary,
                            ),
                          ),
                        ),
                        const Text(
                          'لديك حساب؟',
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