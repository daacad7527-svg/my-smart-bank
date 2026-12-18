enum UserRole {
  superAdmin,
  admin,
  staff,
  customer,
}

class UserRoleModel {
  final String id;
  final String fullName;
  final String email;
  final UserRole role;
  final bool isActive;

  UserRoleModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.isActive = true,
  });

  String get roleName {
    switch (role) {
      case UserRole.superAdmin:
        return 'Super Admin';
      case UserRole.admin:
        return 'Admin';
      case UserRole.staff:
        return 'Staff';
      case UserRole.customer:
        return 'Customer';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'role': role.name,
      'isActive': isActive,
    };
  }

  factory UserRoleModel.fromMap(Map<String, dynamic> map) {
    final roleValue = map['role'];

    final role = UserRole.values.firstWhere(
      (item) => item.name == roleValue,
      orElse: () => UserRole.customer,
    );

    return UserRoleModel(
      id: map['id'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      role: role,
      isActive: map['isActive'] ?? true,
    );
  }
}