class UserEntity {
  final String id;
  final String email;
  final String firstname;
  final String lastname;
  final String phone;
  final String city;
  final String role; // 'user' | 'partner' | 'admin'
  final String status; // 'active' | 'pending'
  final String? avatarPath;
  final int points;
  final int lifetimePoints;
  final bool isFollowing;

  const UserEntity({
    required this.id,
    required this.email,
    required this.firstname,
    required this.lastname,
    required this.phone,
    required this.city,
    required this.role,
    required this.status,
    this.avatarPath,
    this.points = 0,
    this.lifetimePoints = 0,
    this.isFollowing = false,
  });

  UserEntity copyWith({bool? isFollowing}) {
    return UserEntity(
      id: id,
      email: email,
      firstname: firstname,
      lastname: lastname,
      phone: phone,
      city: city,
      role: role,
      status: status,
      avatarPath: avatarPath,
      points: points,
      lifetimePoints: lifetimePoints,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }
}
