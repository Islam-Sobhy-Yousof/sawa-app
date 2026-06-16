import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/common/helpers/validation/validation.dart';
import 'package:sawa_app/core/common/widgets/button/basic_app_button.dart';
import 'package:sawa_app/core/common/widgets/textfield/basic_app_textfield.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/auth/presentation/cubits/reset_password_cubit.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ResetPasswordCubit>(),
      child: const _ResetPasswordView(),
    );
  }
}

class _ResetPasswordView extends StatefulWidget {
  const _ResetPasswordView();

  @override
  State<_ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<_ResetPasswordView> {
  final _emailFormKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  late final TextEditingController _emailCtrl;
  late final TextEditingController _otpCtrl;
  late final TextEditingController _passwordCtrl;
  late final TextEditingController _confirmPasswordCtrl;

  final Validation _emailValidation = EmailValidation();

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController();
    _otpCtrl = TextEditingController();
    _passwordCtrl = TextEditingController();
    _confirmPasswordCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _otpCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
      listener: (context, state) {
        if (state is ResetPasswordError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        } else if (state is ResetPasswordSuccess) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => AlertDialog(
              title: const Text('تم تغيير كلمة المرور',
                  textDirection: TextDirection.rtl),
              content: const Text('تم تغيير كلمة المرور بنجاح. يمكنك تسجيل الدخول الآن.',
                  textDirection: TextDirection.rtl),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // close dialog
                    Navigator.pop(context); // back to login
                  },
                  child: const Text('حسناً'),
                ),
              ],
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is ResetPasswordLoading;

        // Determine which step to show
        final Widget body;
        if (state is ResetPasswordOtpVerified ||
            (state is ResetPasswordError &&
                state.step == ResetPasswordStep.newPassword)) {
          body = _NewPasswordStep(
            formKey: _passwordFormKey,
            passwordCtrl: _passwordCtrl,
            confirmCtrl: _confirmPasswordCtrl,
            isLoading: isLoading,
          );
        } else if (state is ResetPasswordOtpSent ||
            (state is ResetPasswordError &&
                state.step == ResetPasswordStep.otp)) {
          body = _OtpStep(
            formKey: _otpFormKey,
            otpCtrl: _otpCtrl,
            isLoading: isLoading,
          );
        } else {
          body = _EmailStep(
            formKey: _emailFormKey,
            emailCtrl: _emailCtrl,
            emailValidation: _emailValidation,
            isLoading: isLoading,
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('اعادة تعيين كلمة المرور'),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: body,
            ),
          ),
        );
      },
    );
  }
}

// ─── Step 1: Email ────────────────────────────────────────────────────────

class _EmailStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl;
  final Validation emailValidation;
  final bool isLoading;

  const _EmailStep({
    required this.formKey,
    required this.emailCtrl,
    required this.emailValidation,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const SizedBox(height: 32),
          const Text(
            'أدخل بريدك الإلكتروني وسنرسل لك رمز التحقق',
            textDirection: TextDirection.rtl,
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 24),
          RichText(
            text: const TextSpan(children: [
              TextSpan(
                  text: '* ',
                  style: TextStyle(color: Colors.red, fontSize: 16)),
              TextSpan(
                  text: 'البريد الإلكتروني',
                  style: TextStyle(color: Colors.black, fontSize: 16)),
            ]),
          ),
          const SizedBox(height: 8),
          BasicAppTextfield(
            hintText: 'user@email.com',
            keyboardType: TextInputType.emailAddress,
            suffixIcon: const Icon(Icons.email_outlined),
            controller: emailCtrl,
            validator: emailValidation.validate,
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
          const SizedBox(height: 24),
          isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary))
              : BasicAppButton(
                  text: 'إرسال رمز التحقق',
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      context
                          .read<ResetPasswordCubit>()
                          .sendOtp(emailCtrl.text.trim());
                    }
                  },
                ),
        ],
      ),
    );
  }
}

// ─── Step 2: OTP ─────────────────────────────────────────────────────────

class _OtpStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController otpCtrl;
  final bool isLoading;

  const _OtpStep({
    required this.formKey,
    required this.otpCtrl,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const SizedBox(height: 32),
          const Text(
            'أدخل رمز التحقق المكون من 6 أرقام الذي أرسلناه إلى بريدك الإلكتروني',
            textDirection: TextDirection.rtl,
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 24),
          RichText(
            text: const TextSpan(children: [
              TextSpan(
                  text: '* ',
                  style: TextStyle(color: Colors.red, fontSize: 16)),
              TextSpan(
                  text: 'رمز التحقق',
                  style: TextStyle(color: Colors.black, fontSize: 16)),
            ]),
          ),
          const SizedBox(height: 8),
          BasicAppTextfield(
            hintText: '123456',
            keyboardType: TextInputType.number,
            suffixIcon: const Icon(Icons.lock_outline),
            controller: otpCtrl,
            validator: (value) {
              if (value == null || value.trim().length != 8) {
                return 'الرجاء إدخال رمز مكون من 6 أرقام';
              }
              return null;
            },
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
          const SizedBox(height: 24),
          isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary))
              : BasicAppButton(
                  text: 'تحقق من الرمز',
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      context
                          .read<ResetPasswordCubit>()
                          .verifyOtp(otpCtrl.text.trim());
                    }
                  },
                ),
        ],
      ),
    );
  }
}

// ─── Step 3: New password ─────────────────────────────────────────────────

class _NewPasswordStep extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController passwordCtrl;
  final TextEditingController confirmCtrl;
  final bool isLoading;

  const _NewPasswordStep({
    required this.formKey,
    required this.passwordCtrl,
    required this.confirmCtrl,
    required this.isLoading,
  });

  @override
  State<_NewPasswordStep> createState() => _NewPasswordStepState();
}

class _NewPasswordStepState extends State<_NewPasswordStep> {
  final _passwordValidation = PasswordValidation();

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const SizedBox(height: 32),
          const Text(
            'أدخل كلمة المرور الجديدة',
            textDirection: TextDirection.rtl,
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 24),
          RichText(
            text: const TextSpan(children: [
              TextSpan(
                  text: '* ',
                  style: TextStyle(color: Colors.red, fontSize: 16)),
              TextSpan(
                  text: 'كلمة المرور الجديدة',
                  style: TextStyle(color: Colors.black, fontSize: 16)),
            ]),
          ),
          const SizedBox(height: 8),
          BasicAppTextfield(
            hintText: 'Password',
            keyboardType: TextInputType.visiblePassword,
            suffixIcon: const Icon(Icons.lock_outline),
            controller: widget.passwordCtrl,
            validator: _passwordValidation.validate,
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
          const SizedBox(height: 16),
          RichText(
            text: const TextSpan(children: [
              TextSpan(
                  text: '* ',
                  style: TextStyle(color: Colors.red, fontSize: 16)),
              TextSpan(
                  text: 'تأكيد كلمة المرور',
                  style: TextStyle(color: Colors.black, fontSize: 16)),
            ]),
          ),
          const SizedBox(height: 8),
          BasicAppTextfield(
            hintText: 'Confirm password',
            keyboardType: TextInputType.visiblePassword,
            suffixIcon: const Icon(Icons.lock_outline),
            controller: widget.confirmCtrl,
            validator: (value) {
              if (value != widget.passwordCtrl.text) {
                return 'كلمة المرور غير متطابقة';
              }
              return null;
            },
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
          const SizedBox(height: 24),
          widget.isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary))
              : BasicAppButton(
                  text: 'تغيير كلمة المرور',
                  onPressed: () {
                    if (widget.formKey.currentState!.validate()) {
                      context
                          .read<ResetPasswordCubit>()
                          .updatePassword(widget.passwordCtrl.text);
                    }
                  },
                ),
        ],
      ),
    );
  }
}
