import 'package:supabase_flutter/supabase_flutter.dart';

sealed class ApiResult<T> {
  const ApiResult();
  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;
}

class Success<T> extends ApiResult<T> {
  final T data;
  const Success(this.data);
}

class Failure<T> extends ApiResult<T> {
  final ApiErrorModel apiErrorModel;
  const Failure(this.apiErrorModel);
}

class ApiErrorModel {
  final String message;
  final int? statusCode;
  final String? details;

  ApiErrorModel({
    required this.message,
    this.statusCode,
    this.details,
  });

  factory ApiErrorModel.fromSupabaseException(dynamic exception) {
    if (exception is AuthException) {
      return ApiErrorModel(
        message: _sanitizeMessage(exception.message),
        statusCode: int.tryParse(exception.statusCode ?? ''),
        details: 'Supabase Auth Error',
      );
    } else if (exception is PostgrestException) {
      return ApiErrorModel(
        message: _sanitizeMessage(exception.message),
        statusCode: int.tryParse(exception.code ?? ''),
        details: exception.details.toString(),
      );
    } else {
      return ApiErrorModel(
        message: 'حدث خطأ غير متوقع',
        details: exception.toString(),
      );
    }
  }

  static String _sanitizeMessage(String rawMessage) {
    final msg = rawMessage.trim();
    final lower = msg.toLowerCase();

    if (msg.isEmpty) {
      return 'حدث خطأ غير متوقع. حاول مرة أخرى.';
    }
    if (lower.contains('invalid login credentials')) {
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
    }
    if (lower.contains('email not confirmed')) {
      return 'يرجى تأكيد البريد الإلكتروني أولاً';
    }
    if (lower.contains('network') ||
        lower.contains('socket') ||
        lower.contains('timeout') ||
        lower.contains('connection')) {
      return 'تعذر الاتصال بالإنترنت. تحقق من الشبكة وحاول مرة أخرى';
    }
    if (lower.contains('jwt') || lower.contains('token')) {
      return 'انتهت صلاحية الجلسة. يرجى تسجيل الدخول مرة أخرى';
    }
    if (lower.contains('permission') || lower.contains('not allowed')) {
      return 'ليس لديك صلاحية لتنفيذ هذا الإجراء';
    }
    if (lower.contains('duplicate') || lower.contains('already exists')) {
      return 'البيانات موجودة مسبقاً';
    }

    // Avoid exposing raw backend or SQL-style diagnostics to end users.
    if (lower.startsWith('postgrest') ||
        lower.contains('sql') ||
        lower.contains('stack') ||
        lower.contains('trace') ||
        lower.contains('exception')) {
      return 'حدث خطأ في الخادم. حاول مرة أخرى لاحقاً';
    }

    return msg;
  }
}