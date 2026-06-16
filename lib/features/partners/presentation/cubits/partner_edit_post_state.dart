part of 'partner_edit_post_cubit.dart';

abstract class PartnerEditPostState {
  const PartnerEditPostState();
}

class PartnerEditPostInitial extends PartnerEditPostState {}

class PartnerEditPostEditing extends PartnerEditPostState {
  final PostEntity post;
  final String content;
  final String? newImagePath;
  final bool removeExistingImage;

  const PartnerEditPostEditing({
    required this.post,
    required this.content,
    this.newImagePath,
    this.removeExistingImage = false,
  });

  PartnerEditPostEditing copyWith({
    String? content,
    String? newImagePath,
    bool clearNewImage = false,
    bool? removeExistingImage,
  }) {
    return PartnerEditPostEditing(
      post: post,
      content: content ?? this.content,
      newImagePath: clearNewImage ? null : (newImagePath ?? this.newImagePath),
      removeExistingImage: removeExistingImage ?? this.removeExistingImage,
    );
  }
}

class PartnerEditPostSubmitting extends PartnerEditPostState {}

class PartnerEditPostSuccess extends PartnerEditPostState {}

class PartnerEditPostDeleted extends PartnerEditPostState {}

class PartnerEditPostError extends PartnerEditPostState {
  final String message;
  const PartnerEditPostError({required this.message});
}
