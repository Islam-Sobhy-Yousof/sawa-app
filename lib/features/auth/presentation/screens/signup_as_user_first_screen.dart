import 'package:flutter/material.dart';
import 'package:sawa_app/core/common/helpers/validation/validation.dart';
import 'package:sawa_app/core/common/widgets/city_selector/city_selector_field.dart';
import 'package:sawa_app/core/common/widgets/labeled_field/labeled_field.dart';
import 'package:sawa_app/core/common/widgets/textfield/basic_app_textfield.dart';
import 'package:sawa_app/core/common/widgets/button/basic_app_button.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';

/// Stores first-screen data to pass to the second screen
class UserSignupFirstStepData {
  final String firstname;
  final String lastname;
  final String phone;
  final String city;

  const UserSignupFirstStepData({
    required this.firstname,
    required this.lastname,
    required this.phone,
    required this.city,
  });
}

class SignupAsUserFirstScreen extends StatefulWidget {
  const SignupAsUserFirstScreen({super.key});

  @override
  State<SignupAsUserFirstScreen> createState() =>
      _SignupAsUserFirstScreenState();
}

class _SignupAsUserFirstScreenState extends State<SignupAsUserFirstScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstnameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();

  final _nameValidation = FullNameValidation();
  final _phoneValidation = PhoneValidation();

  @override
  void dispose() {
    _firstnameController.dispose();
    _lastnameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.primary2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 40),
                LabeledField(
                  label: 'الأسم الأول',
                  field: BasicAppTextfield(
                    hintText: 'Firstname',
                    suffixIcon: const Icon(Icons.person_outline),
                    controller: _firstnameController,
                    validator: _nameValidation.validate,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                  ),
                ),
                const SizedBox(height: 20),
                LabeledField(
                  label: 'الأسم الأخير',
                  field: BasicAppTextfield(
                    hintText: 'Lastname',
                    suffixIcon: const Icon(Icons.person_outline),
                    controller: _lastnameController,
                    validator: _nameValidation.validate,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                  ),
                ),
                const SizedBox(height: 20),
                LabeledField(
                  label: 'رقم الجوال',
                  field: BasicAppTextfield(
                    hintText: 'phone',
                    keyboardType: TextInputType.phone,
                    suffixIcon: const Icon(Icons.phone_outlined),
                    controller: _phoneController,
                    validator: _phoneValidation.validate,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                  ),
                ),
                const SizedBox(height: 20),
                LabeledField(
                  label: 'المدينة',
                  field: CitySelectorField(
                    controller: _cityController,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'الرجاء اختيار المدينة';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 24),
                BasicAppButton(
                  text: 'التالي',
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      Navigator.pushNamed(
                        context,
                        ScreenNames.signupAsUserSecondScreen,
                        arguments: UserSignupFirstStepData(
                          firstname: _firstnameController.text.trim(),
                          lastname: _lastnameController.text.trim(),
                          phone: _phoneController.text.trim(),
                          city: _cityController.text.trim(),
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: 8.0),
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
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
