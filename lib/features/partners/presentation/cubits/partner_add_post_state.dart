part of 'partner_add_post_cubit.dart';

abstract class PartnerAddPostState {
  const PartnerAddPostState();
}

class PartnerAddPostReady extends PartnerAddPostState {
  final String? pickedImagePath;

  const PartnerAddPostReady({this.pickedImagePath});

  PartnerAddPostReady copyWith({
    String? pickedImagePath,
    bool clearImage = false,
  }) {
    return PartnerAddPostReady(
      pickedImagePath:
          clearImage ? null : (pickedImagePath ?? this.pickedImagePath),
    );
  }
}

class PartnerAddPostSubmitting extends PartnerAddPostState {}

class PartnerAddPostSuccess extends PartnerAddPostState {}

class PartnerAddPostError extends PartnerAddPostState {
  final String message;
  const PartnerAddPostError({required this.message});
}
