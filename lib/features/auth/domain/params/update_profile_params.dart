class UpdateProfileParams {
  final String userId;
  final String firstname;
  final String lastname;
  final String phone;
  final String city;
  final String? avatarPath;

  const UpdateProfileParams({
    required this.userId,
    required this.firstname,
    required this.lastname,
    required this.phone,
    required this.city,
    this.avatarPath,
  });
}
