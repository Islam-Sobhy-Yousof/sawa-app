import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/core/usecase/usecase.dart';

part 'usecase_state.dart';

class UsecaseCubit extends Cubit<UsecaseState> {
  final UseCase useCase;
  UsecaseCubit(this.useCase) : super(UsecaseInitial());

  void execute({dynamic params}) async {
    emit(UsecaseLoading());
    try {
      final ApiResult result = await useCase.call(params: params);
      if (result is Success) {
        emit(UsecaseSuccess(data: result.data));
      } else if (result is Failure) {
        emit(UsecaseFailure(errorMessage: result.apiErrorModel.message));
      } else {
        emit(UsecaseFailure(errorMessage: 'حدث خطأ غير متوقع. حاول مرة أخرى'));
      }
    } catch (e) {
      emit(UsecaseFailure(errorMessage: 'حدث خطأ غير متوقع. حاول مرة أخرى'));
    }
  }
}
