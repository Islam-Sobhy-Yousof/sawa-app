import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/usecases/create_partner_post_usecase.dart';

part 'partner_add_post_state.dart';

class PartnerAddPostCubit extends Cubit<PartnerAddPostState> {
  final CreatePartnerPostUsecase _createPartnerPost;
  final _picker = ImagePicker();

  PartnerAddPostCubit(this._createPartnerPost) : super(PartnerAddPostReady());

  Future<void> pickImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file == null) return;
    final current = state;
    if (current is PartnerAddPostReady) {
      emit(current.copyWith(pickedImagePath: file.path));
    }
  }

  void removeImage() {
    final current = state;
    if (current is PartnerAddPostReady) {
      emit(current.copyWith(clearImage: true));
    }
  }

  Future<void> submit({required String content}) async {
    final current = state;
    if (current is! PartnerAddPostReady) return;

    emit(PartnerAddPostSubmitting());
    final result = await _createPartnerPost.call(
      content: content,
      imagePath: current.pickedImagePath,
    );

    if (result is Failure) {
      emit(PartnerAddPostError(
          message: (result as Failure).apiErrorModel.message));
    } else {
      emit(PartnerAddPostSuccess());
    }
  }
}
