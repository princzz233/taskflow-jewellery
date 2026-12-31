import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
class User with _$User {
  const factory User({
    required String id,
    required String name,
    required String email,
    required String phone,
    required UserRole role,
    required String avatarUrl,
    required DateTime createdAt,
    required bool isActive,
    String? department,
    String? position,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

enum UserRole {
  @JsonValue('manager')
  manager,
  @JsonValue('staff')
  staff,
  @JsonValue('admin')
  admin,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.manager:
        return 'Manager';
      case UserRole.staff:
        return 'Staff';
      case UserRole.admin:
        return 'Admin';
    }
  }

  Color get color {
    switch (this) {
      case UserRole.manager:
        return const Color(0xFF1E3A8A);
      case UserRole.staff:
        return const Color(0xFF059669);
      case UserRole.admin:
        return const Color(0xFFDC2626);
    }
  }
}