import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/admin/domain/params/update_partner_status_params.dart';
import 'package:sawa_app/features/admin/domain/usecases/get_pending_partners_usecase.dart';
import 'package:sawa_app/features/admin/domain/usecases/update_partner_status_usecase.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';

part 'partners_management_state.dart';

class PartnersManagementCubit extends Cubit<PartnersManagementState> {
  final GetPendingPartnersUsecase _getPendingPartnersUsecase;
  final UpdatePartnerStatusUsecase _updatePartnerStatusUsecase;

  List<UserEntity> _allPartners = [];
  Timer? _debounce;

  PartnersManagementCubit(
    this._getPendingPartnersUsecase,
    this._updatePartnerStatusUsecase,
  ) : super(PartnersManagementInitial());

  Future<void> loadPendingPartners() async {
    emit(PartnersManagementLoading());
    final result = await _getPendingPartnersUsecase.call();
    if (result is Success<List<UserEntity>>) {
      _allPartners = result.data;
      emit(PartnersManagementLoaded(partners: _allPartners, processingIds: {}));
    } else if (result is Failure<List<UserEntity>>) {
      emit(PartnersManagementError(message: result.apiErrorModel.message));
    }
  }

  void search(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final lower = query.trim().toLowerCase();
      if (lower.isEmpty) {
        emit(PartnersManagementLoaded(
            partners: _allPartners, processingIds: {}));
        return;
      }
      final filtered = _allPartners
          .where((p) =>
              p.firstname.toLowerCase().contains(lower) ||
              p.email.toLowerCase().contains(lower) ||
              p.city.toLowerCase().contains(lower))
          .toList();
      emit(
          PartnersManagementLoaded(partners: filtered, processingIds: {}));
    });
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }

  Future<void> approvePartner(String partnerId) async {
    _setProcessing(partnerId, true);
    final result = await _updatePartnerStatusUsecase.call(
      params: UpdatePartnerStatusParams(partnerId: partnerId, status: 'active'),
    );
    if (result is Failure) {
      _setProcessing(partnerId, false);
      emit(
        PartnersManagementActionError(
          message: result.apiErrorModel.message,
          partners: _currentPartners,
          processingIds: _currentProcessingIds..remove(partnerId),
        ),
      );
    } else {
      _removePartner(partnerId);
    }
  }

  Future<void> rejectPartner(String partnerId) async {
    _setProcessing(partnerId, true);
    final result = await _updatePartnerStatusUsecase.call(
      params: UpdatePartnerStatusParams(
        partnerId: partnerId,
        status: 'rejected',
      ),
    );
    if (result is Failure) {
      _setProcessing(partnerId, false);
      emit(
        PartnersManagementActionError(
          message: result.apiErrorModel.message,
          partners: _currentPartners,
          processingIds: _currentProcessingIds..remove(partnerId),
        ),
      );
    } else {
      _removePartner(partnerId);
    }
  }

  List<UserEntity> get _currentPartners =>
      state is PartnersManagementLoaded
          ? (state as PartnersManagementLoaded).partners
          : state is PartnersManagementActionError
          ? (state as PartnersManagementActionError).partners
          : [];

  Set<String> get _currentProcessingIds =>
      state is PartnersManagementLoaded
          ? Set.from((state as PartnersManagementLoaded).processingIds)
          : state is PartnersManagementActionError
          ? Set.from((state as PartnersManagementActionError).processingIds)
          : {};

  void _setProcessing(String id, bool processing) {
    final ids = _currentProcessingIds;
    processing ? ids.add(id) : ids.remove(id);

    emit(
      PartnersManagementLoaded(partners: _currentPartners, processingIds: ids),
    );
  }

  void _removePartner(String id) {
    _allPartners = _allPartners.where((p) => p.id != id).toList();
    final updated = _currentPartners.where((p) => p.id != id).toList();
    final ids = _currentProcessingIds..remove(id);
    emit(PartnersManagementLoaded(partners: updated, processingIds: ids));
  }
}
