import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/admin/domain/params/get_partners_params.dart';
import 'package:sawa_app/features/admin/domain/usecases/get_partners_usecase.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';

part 'partners_state.dart';

class PartnersCubit extends Cubit<PartnersState> {
  final GetPartnersUsecase _getPartnersUsecase;
  Timer? _debounce;

  PartnersCubit(this._getPartnersUsecase) : super(PartnersInitial());

  Future<void> loadPartners({String? query}) async {
    emit(PartnersLoading());
    final result = await _getPartnersUsecase.call(
      params: GetPartnersParams(query: query),
    );
    if (result is Success<List<UserEntity>>) {
      emit(PartnersLoaded(partners: result.data));
    } else if (result is Failure<List<UserEntity>>) {
      emit(PartnersError(message: result.apiErrorModel.message));
    }
  }

  void search(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      loadPartners(query: query.isEmpty ? null : query);
    });
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
