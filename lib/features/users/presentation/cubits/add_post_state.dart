part of 'add_post_cubit.dart';

sealed class AddPostState {}

class AddPostInitial extends AddPostState {}

class AddPostPartnersLoading extends AddPostState {}

class AddPostReady extends AddPostState {
  final List<PartnerEntity> partners;
  final PartnerEntity? selectedPartner;
  final String? pickedImagePath;
  final double rating;

  AddPostReady({
    required this.partners,
    this.selectedPartner,
    this.pickedImagePath,
    this.rating = 0,
  });

  AddPostReady copyWith({
    List<PartnerEntity>? partners,
    PartnerEntity? selectedPartner,
    bool clearPartner = false,
    String? pickedImagePath,
    bool clearImage = false,
    double? rating,
  }) {
    return AddPostReady(
      partners: partners ?? this.partners,
      selectedPartner:
          clearPartner ? null : (selectedPartner ?? this.selectedPartner),
      pickedImagePath:
          clearImage ? null : (pickedImagePath ?? this.pickedImagePath),
      rating: rating ?? this.rating,
    );
  }
}

class AddPostSubmitting extends AddPostState {}

class AddPostSuccess extends AddPostState {}

class AddPostError extends AddPostState {
  final String message;
  AddPostError(this.message);
}
