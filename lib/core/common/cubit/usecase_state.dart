part of 'usecase_cubit.dart';

@immutable
sealed class UsecaseState {}

final class UsecaseInitial extends UsecaseState {}

final class UsecaseLoading extends UsecaseState {}

final class UsecaseSuccess<T> extends UsecaseState {
  final T? data;
  UsecaseSuccess({this.data});
}

final class UsecaseFailure extends UsecaseState {
  final String errorMessage;
  UsecaseFailure({required this.errorMessage});
}