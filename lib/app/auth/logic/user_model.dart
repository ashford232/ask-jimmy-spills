import 'dart:convert';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String avatar;

  final String bio;
  final Gender? gender;
  final AccountStatus status;
  final VerificationStatus verificationStatus;

  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.avatar,
    required this.bio,
    required this.gender,
    required this.status,
    required this.verificationStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    String? avatar,
    String? bio,
    Gender? gender,
    AccountStatus? status,
    VerificationStatus? verificationStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      bio: bio ?? this.bio,
      gender: gender ?? this.gender,
      status: status ?? this.status,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'bio': bio,
      'gender': gender?.name,
      'status': status.name,
      'verificationStatus': verificationStatus.name,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      avatar: map['avatar'] as String,
      bio: map['bio'] as String? ?? '',
      gender: map['gender'] == null
          ? null
          : Gender.values.byName(map['gender']),
      status: AccountStatus.values.byName(map['status'] ?? 'active'),
      verificationStatus: VerificationStatus.values.byName(
        map['verificationStatus'] ?? 'unverified',
      ),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserModel &&
        other.uid == uid &&
        other.name == name &&
        other.email == email &&
        other.phone == phone &&
        other.avatar == avatar &&
        other.bio == bio &&
        other.gender == gender &&
        other.status == status &&
        other.verificationStatus == verificationStatus &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
    uid,
    name,
    email,
    phone,
    avatar,
    bio,
    gender,
    status,
    verificationStatus,
    createdAt,
    updatedAt,
  );
}

enum Gender { male, female }

enum AccountStatus { active, suspended, deactivated }

enum VerificationStatus { unverified, pending, verified, rejected }
