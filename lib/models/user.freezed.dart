// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

@immutable
abstract class _$User implements User {
  const _$User();

  @override
  String get id;
  @override
  String get name;
  @override
  String get email;
  @override
  String get phone;
  @override
  UserRole get role;
  @override
  String get avatarUrl;
  @override
  DateTime get createdAt;
  @override
  bool get isActive;
  @override
  String? get department;
  @override
  String? get position;
}

class _User extends _$User {
  _User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.avatarUrl,
    required this.createdAt,
    required this.isActive,
    this.department,
    this.position,
  });

  @override
  final String id;
  @override
  final String name;
  @override
  final String email;
  @override
  final String phone;
  @override
  final UserRole role;
  @override
  final String avatarUrl;
  @override
  final DateTime createdAt;
  @override
  final bool isActive;
  @override
  final String? department;
  @override
  final String? position;

  @override
  _$UserCopyWith<User> get copyWith => _$UserCopyWith<User>(this);

  @override
  Map<String, dynamic> toJson() => _$UserToJson(this);

  @override
  String toString() => 'User(id: $id, name: $name, email: $email, phone: $phone, role: $role, avatarUrl: $avatarUrl, createdAt: $createdAt, isActive: $isActive, department: $department, position: $position)';

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is _User &&
            other.id == id &&
            other.name == name &&
            other.email == email &&
            other.phone == phone &&
            other.role == role &&
            other.avatarUrl == avatarUrl &&
            other.createdAt == createdAt &&
            other.isActive == isActive &&
            other.department == department &&
            other.position == position);
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    email,
    phone,
    role,
    avatarUrl,
    createdAt,
    isActive,
    department,
    position,
  );
}

class _$UserCopyWith<$Res> implements $UserCopyWith<$Res> {
  _$UserCopyWith(this._value);

  final _User _value;

  @override
  $Res call({
    String? id,
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    String? avatarUrl,
    DateTime? createdAt,
    bool? isActive,
    String? department,
    String? position,
  }) {
    return _$User(
      id: id ?? _value.id,
      name: name ?? _value.name,
      email: email ?? _value.email,
      phone: phone ?? _value.phone,
      role: role ?? _value.role,
      avatarUrl: avatarUrl ?? _value.avatarUrl,
      createdAt: createdAt ?? _value.createdAt,
      isActive: isActive ?? _value.isActive,
      department: department ?? _value.department,
      position: position ?? _value.position,
    ) as $Res;
  }
}

Map<String, dynamic> _$UserToJson(_User instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'email': instance.email,
  'phone': instance.phone,
  'role': instance.role.value,
  'avatarUrl': instance.avatarUrl,
  'createdAt': instance.createdAt.toIso8601String(),
  'isActive': instance.isActive,
  'department': instance.department,
  'position': instance.position,
};

User _$UserFromJson(Map<String, dynamic> json) {
  return _User(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    phone: json['phone'] as String,
    role: UserRole.fromJson(json['role']),
    avatarUrl: json['avatarUrl'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    isActive: json['isActive'] as bool,
    department: json['department'] as String?,
    position: json['position'] as String?,
  );
}

// UserRole

class _$UserRole {
  const _$UserRole();

  static const UserRole manager = UserRole._('manager');
  static const UserRole staff = UserRole._('staff');
  static const UserRole admin = UserRole._('admin');

  static const List<UserRole> values = <UserRole>[manager, staff, admin];

  static UserRole fromJson(String value) {
    switch (value) {
      case 'manager':
        return manager;
      case 'staff':
        return staff;
      case 'admin':
        return admin;
      default:
        throw ArgumentError.value(value, 'value', 'Invalid UserRole value');
    }
  }
}

extension $UserRoleExtension on UserRole {
  String get value {
    switch (this) {
      case UserRole.manager:
        return 'manager';
      case UserRole.staff:
        return 'staff';
      case UserRole.admin:
        return 'admin';
    }
  }
}