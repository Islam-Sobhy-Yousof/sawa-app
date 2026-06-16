import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';
import 'package:sawa_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:sawa_app/features/users/domain/entities/partner_entity.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';
import 'package:sawa_app/features/users/domain/usecases/create_post_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/get_active_partners_usecase.dart';

part 'add_post_state.dart';

class AddPostCubit extends Cubit<AddPostState> {
  final GetActivePartnersUsecase _getActivePartners;
  final CreatePostUsecase _createPost;
  final GetCurrentUserUsecase _getCurrentUser;
  final UserHomeRepository _repository;
  final _picker = ImagePicker();

  AddPostCubit(
    this._getActivePartners,
    this._createPost,
    this._getCurrentUser,
    this._repository,
  ) : super(AddPostInitial());

  Future<void> loadPartners() async {
    emit(AddPostPartnersLoading());
    final result = await _getActivePartners.call();
    if (result is Success<List<PartnerEntity>>) {
      emit(AddPostReady(partners: result.data));
    } else if (result is Failure<List<PartnerEntity>>) {
      emit(AddPostError(result.apiErrorModel.message));
    }
  }

  void selectPartner(PartnerEntity partner) {
    final current = state;
    if (current is AddPostReady) {
      emit(current.copyWith(selectedPartner: partner));
    }
  }

  void setRating(double rating) {
    final current = state;
    if (current is AddPostReady) {
      emit(current.copyWith(rating: rating));
    }
  }

  Future<void> pickImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file == null) return;
    final current = state;
    if (current is AddPostReady) {
      emit(current.copyWith(pickedImagePath: file.path));
    }
  }

  void removeImage() {
    final current = state;
    if (current is AddPostReady) {
      emit(current.copyWith(clearImage: true));
    }
  }

  Future<void> submit({required String content}) async {
    final current = state;
    if (current is! AddPostReady) return;
    if (current.selectedPartner == null) return;
    if (current.rating == 0) return;

    emit(AddPostSubmitting());
    final postResult = await _createPost.call(
      partnerId: current.selectedPartner!.id,
      content: content,
      rating: current.rating,
      imagePath: current.pickedImagePath,
    );

    if (postResult is Failure) {
      emit(AddPostError(
          (postResult as Failure).apiErrorModel.message));
      return;
    }

    // Award points
    final userResult = await _getCurrentUser.call();
    if (userResult is Success<UserEntity?> && userResult.data != null) {
      await _repository.addPoints(
        userId: userResult.data!.id,
        points: 50,
      );
    }

    emit(AddPostSuccess());
  }
}
