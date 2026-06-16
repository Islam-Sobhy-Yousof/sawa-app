import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/domain/usecases/delete_post_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/update_post_usecase.dart';

part 'partner_edit_post_state.dart';

class PartnerEditPostCubit extends Cubit<PartnerEditPostState> {
  final UpdatePostUsecase _updatePost;
  final DeletePostUsecase _deletePost;
  final _picker = ImagePicker();

  PartnerEditPostCubit(this._updatePost, this._deletePost)
      : super(PartnerEditPostInitial());

  void initialize(PostEntity post) {
    emit(PartnerEditPostEditing(
      post: post,
      content: post.content ?? '',
    ));
  }

  Future<void> pickImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file == null) return;
    final current = state;
    if (current is PartnerEditPostEditing) {
      emit(current.copyWith(newImagePath: file.path, removeExistingImage: false));
    }
  }

  void removeImage() {
    final current = state;
    if (current is PartnerEditPostEditing) {
      emit(current.copyWith(clearNewImage: true, removeExistingImage: true));
    }
  }

  Future<void> submit({required String content}) async {
    final current = state;
    if (current is! PartnerEditPostEditing) return;

    emit(PartnerEditPostSubmitting());
    final result = await _updatePost.call(
      postId: current.post.id,
      content: content,
      imagePath: current.newImagePath,
      removeImage: current.removeExistingImage,
    );

    if (result is Failure) {
      emit(PartnerEditPostError(
          message: (result as Failure<PostEntity>).apiErrorModel.message));
    } else {
      emit(PartnerEditPostSuccess());
    }
  }

  Future<void> delete() async {
    final current = state;
    if (current is! PartnerEditPostEditing) return;

    emit(PartnerEditPostSubmitting());
    final result = await _deletePost.call(current.post.id);

    if (result is Failure) {
      emit(PartnerEditPostError(
          message: (result as Failure<void>).apiErrorModel.message));
    } else {
      emit(PartnerEditPostDeleted());
    }
  }
}
