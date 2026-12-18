import '../models/user_role_model.dart';

class RolePermissions {
  static bool canManageAdmins(UserRole role) {
    return role == UserRole.superAdmin;
  }

  static bool canManageStaff(UserRole role) {
    return role == UserRole.superAdmin;
  }

  static bool canManageCustomers(UserRole role) {
    return role == UserRole.superAdmin ||
        role == UserRole.admin;
  }

  static bool canRegisterCustomers(UserRole role) {
    return role == UserRole.superAdmin ||
        role == UserRole.admin ||
        role == UserRole.staff;
  }

  static bool canViewCustomers(UserRole role) {
    return role == UserRole.superAdmin ||
        role == UserRole.admin ||
        role == UserRole.staff;
  }

  static bool canManageAccounts(UserRole role) {
    return role == UserRole.superAdmin ||
        role == UserRole.admin;
  }

  static bool canViewTransactions(UserRole role) {
    return role == UserRole.superAdmin ||
        role == UserRole.admin;
  }

  static bool canManageTransactions(UserRole role) {
    return role == UserRole.superAdmin;
  }

  static bool canViewReports(UserRole role) {
    return role == UserRole.superAdmin ||
        role == UserRole.admin;
  }

  static bool canManageSettings(UserRole role) {
    return role == UserRole.superAdmin;
  }

  static bool canAccessAdminDashboard(UserRole role) {
    return role == UserRole.superAdmin ||
        role == UserRole.admin ||
        role == UserRole.staff;
  }
}