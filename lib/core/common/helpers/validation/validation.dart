import 'package:flutter/material.dart';

abstract class Validation {
  String? validate(String? value);
}

class _RegExpHolder {
  _RegExpHolder._();
  static final RegExp emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  // static final RegExp passwordRegex = RegExp(r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[@$!%*#?&])[A-Za-z\d@$!%*#?&]{8,}$');
  static final RegExp phoneRegExp = RegExp(r'^01[0125][0-9]{8}$');
  static final RegExp charRegExp = RegExp(r'[A-Za-z]');
  static final RegExp specialCharRegExp = RegExp(r'[@$!%*#?&]');
}

class ValidationConstants {
  static const String emailRegex = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';

  static const String passwordRegex =
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[@$!%*#?&])[A-Za-z\\d@$!%*#?&]{8,}$';

  static const String emailEmpty = 'البريد الإلكتروني مطلوب';
  static const String emailInvalid = 'يرجى إدخال بريد إلكتروني صحيح';
  static const String passwordEmpty = 'كلمة المرور مطلوبة';
  static const String passwordTooShort = 'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل';
  static const String passwordWeak = 'يجب أن تحتوي كلمة المرور على أحرف، أرقام، ورموز خاصة';
}

class EmailValidation extends Validation {
  @override
  String? validate(String? value) {
    final trimmedValue = value?.trim();

    if (trimmedValue == null || trimmedValue.isEmpty) {
      return ValidationConstants.emailEmpty;
    }

    if (!_RegExpHolder.emailRegex.hasMatch(trimmedValue)) {
      return ValidationConstants.emailInvalid;
    }

    return null;
  }
}

class PasswordValidation extends Validation {
  @override
  String? validate(String? value) {
    final trimmedValue = value?.trim();

    if (trimmedValue == null || trimmedValue.isEmpty) {
      return ValidationConstants.passwordEmpty;
    }

    final strength = _getPasswordStrength(trimmedValue);
    if (strength != PasswordStrength.strong) {
      return strength.message;
    }

    return null;
  }

  PasswordStrength _getPasswordStrength(String value) {
    if (value.length < 8) return PasswordStrength.tooShort;
    if (!_RegExpHolder.charRegExp.hasMatch(value)) return PasswordStrength.noLetters;
    if (!RegExp(r'\d').hasMatch(value)) return PasswordStrength.noNumbers;
    if (!_RegExpHolder.specialCharRegExp.hasMatch(value)) return PasswordStrength.noSpecial;
    return PasswordStrength.strong;
  }
}

class ConfirmPasswordValidation extends Validation {
  ConfirmPasswordValidation({this.newPasswordController});

  final TextEditingController? newPasswordController;

  @override
  String? validate(String? value) {
    final trimmedValue = value?.trim();
    final newPassword = newPasswordController?.text.trim();

    if (trimmedValue == null || trimmedValue.isEmpty) {
      return 'يرجى تأكيد كلمة المرور';
    }

    if (trimmedValue != newPassword) {
      return 'كلمتا المرور غير متطابقتين';
    }

    return null;
  }
}

class PhoneValidation extends Validation {
  // Egyptian phone regex

  @override
  String? validate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'رقم الجوال مطلوب';
    }

    if (!_RegExpHolder.phoneRegExp.hasMatch(value.trim())) {
      return 'رقم جوال غير صحيح';
    }

    return null; // valid
  }
}

enum PasswordStrength {
  tooShort('قصير جداً'),
  noLetters('أضف أحرفاً'),
  noNumbers('أضف أرقاماً'),
  noSpecial('أضف رموزاً خاصة'),
  strong('قوية');

  final String message;
  const PasswordStrength(this.message);
}

class FullNameValidation extends Validation {
  @override
  String? validate(String? value) {
    final trimmedValue = value?.trim();
    if (trimmedValue == null || trimmedValue.isEmpty) {
      return 'أدخل اسمك';
    } else if (trimmedValue.length < 2 || trimmedValue.length > 20) {
      return 'يجب أن يتكون من 2 إلى 20 حرفاً';
    }
    return null;
  }
}