import 'package:sawa_app/features/auth/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.firstname,
    required super.lastname,
    required super.phone,
    required super.city,
    required super.role,
    required super.status,
    super.avatarPath,
    super.points = 0,
    super.lifetimePoints = 0,
    super.isFollowing = false,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      email: map['email'] as String,
      firstname: map['firstname'] as String,
      lastname: map['lastname'] as String,
      phone: map['phone'] as String,
      city: map['city'] as String,
      role: map['role'] as String,
      status: map['status'] as String,
      avatarPath: map['avatar_path'] as String?,
      points: (map['points'] as int?) ?? 0,
      lifetimePoints: (map['lifetime_points'] as int?) ?? (map['points'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'firstname': firstname,
      'lastname': lastname,
      'phone': phone,
      'city': city,
      'role': role,
      'status': status,
      'avatar_path': avatarPath,
    };
  }

  @override
  UserModel copyWith({
    bool? isFollowing,
    String? id,
    String? email,
    String? firstname,
    String? lastname,
    String? phone,
    String? city,
    String? role,
    String? status,
    String? avatarPath,
    int? points,
    int? lifetimePoints,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      role: role ?? this.role,
      status: status ?? this.status,
      avatarPath: avatarPath ?? this.avatarPath,
      points: points ?? this.points,
      lifetimePoints: lifetimePoints ?? this.lifetimePoints,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }
}
