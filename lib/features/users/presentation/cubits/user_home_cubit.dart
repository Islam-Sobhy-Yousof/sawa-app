import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:sawa_app/features/users/domain/entities/partner_entity.dart';
import 'package:sawa_app/features/users/domain/params/toggle_follow_params.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';
import 'package:sawa_app/features/users/domain/usecases/get_active_partners_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/toggle_follow_usecase.dart';

part 'user_home_state.dart';

class UserHomeCubit extends Cubit<UserHomeState> {
  final GetActivePartnersUsecase _getActivePartners;
  final ToggleFollowUsecase _toggleFollow;
  final GetCurrentUserUsecase _getCurrentUser;
  final UserHomeRepository _repo;

  List<PartnerEntity> _allPartners = [];
  UserEntity? _currentUser;
  Timer? _debounce;

  UserHomeCubit(
    this._getActivePartners,
    this._toggleFollow,
    this._getCurrentUser,
    this._repo,
  ) : super(UserHomeInitial());

  Future<void> load() async {
    emit(UserHomeLoading());

    final userResult = await _getCurrentUser.call();
    if (userResult is! Success<UserEntity?> || userResult.data == null) {
      emit(const UserHomeError(message: 'تعذر تحميل بيانات المستخدم'));
      return;
    }
    _currentUser = userResult.data!;

    final partnersResult = await _getActivePartners.call();
    if (partnersResult is Failure<List<PartnerEntity>>) {
      emit(UserHomeError(message: partnersResult.apiErrorModel.message));
      return;
    }

    final followedResult = await _repo.getFollowedPartnerIds();
    final followedIds = followedResult is Success<Set<String>>
        ? followedResult.data
        : <String>{};

    final partners = (partnersResult as Success<List<PartnerEntity>>).data;
    _allPartners = partners
        .map((p) => p.copyWith(isFollowing: followedIds.contains(p.id)))
        .toList();

    emit(UserHomeLoaded(currentUser: _currentUser!, partners: _allPartners));
  }

  void search(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (_currentUser == null) return;
      final lower = query.trim().toLowerCase();
      if (lower.isEmpty) {
        emit(UserHomeLoaded(currentUser: _currentUser!, partners: _allPartners));
        return;
      }
      final filtered = _allPartners
          .where((p) =>
              p.firstname.toLowerCase().contains(lower) ||
              p.lastname.toLowerCase().contains(lower))
          .toList();
      emit(UserHomeLoaded(currentUser: _currentUser!, partners: filtered));
    });
  }

  void syncFollow({
    required String partnerId,
    required bool isFollowing,
    required int followersCount,
  }) {
    _allPartners = _allPartners.map((p) {
      if (p.id != partnerId) return p;
      return p.copyWith(
          isFollowing: isFollowing, followersCount: followersCount);
    }).toList();

    if (state is UserHomeLoaded) {
      final current = state as UserHomeLoaded;
      final updated = current.partners.map((p) {
        if (p.id != partnerId) return p;
        return p.copyWith(
            isFollowing: isFollowing, followersCount: followersCount);
      }).toList();
      emit(UserHomeLoaded(currentUser: current.currentUser, partners: updated));
    }
  }

  Future<void> toggleFollow(String partnerId) async {
    if (state is! UserHomeLoaded) return;
    final loaded = state as UserHomeLoaded;

    final partner = loaded.partners.firstWhere((p) => p.id == partnerId);
    final nowFollowing = !partner.isFollowing;

    // Optimistic update
    _applyFollowChange(partnerId, nowFollowing);

    final result = await _toggleFollow.call(
      params: ToggleFollowParams(
        partnerId: partnerId,
        currentlyFollowing: partner.isFollowing,
      ),
    );

    if (result is Failure) {
      // Revert on error
      _applyFollowChange(partnerId, partner.isFollowing);
    }
  }

  void _applyFollowChange(String partnerId, bool isFollowing) {
    _allPartners = _allPartners.map((p) {
      if (p.id != partnerId) return p;
      final delta = isFollowing ? 1 : -1;
      return p.copyWith(
        isFollowing: isFollowing,
        followersCount: (p.followersCount + delta).clamp(0, double.maxFinite.toInt()),
      );
    }).toList();

    if (state is UserHomeLoaded) {
      final currentList = (state as UserHomeLoaded).partners;
      final updatedList = currentList.map((p) {
        if (p.id != partnerId) return p;
        final delta = isFollowing ? 1 : -1;
        return p.copyWith(
          isFollowing: isFollowing,
          followersCount: (p.followersCount + delta).clamp(0, double.maxFinite.toInt()),
        );
      }).toList();
      emit(UserHomeLoaded(currentUser: _currentUser!, partners: updatedList));
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
