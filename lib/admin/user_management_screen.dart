import 'package:flutter/material.dart';

import '../models/user_role_model.dart';
import 'role_permissions.dart';

class UserManagementScreen extends StatefulWidget {
  final UserRole currentRole;

  const UserManagementScreen({
    super.key,
    required this.currentRole,
  });

  @override
  State<UserManagementScreen> createState() =>
      _UserManagementScreenState();
}

class _UserManagementScreenState
    extends State<UserManagementScreen> {
  final List<UserRoleModel> users = [
    UserRoleModel(
      id: '1',
      fullName: 'SmartBank Super Admin',
      email: 'superadmin@smartbank.com',
      role: UserRole.superAdmin,
    ),
    UserRoleModel(
      id: '2',
      fullName: 'Ahmed Admin',
      email: 'admin@smartbank.com',
      role: UserRole.admin,
    ),
    UserRoleModel(
      id: '3',
      fullName: 'Mohamed Staff',
      email: 'staff@smartbank.com',
      role: UserRole.staff,
    ),
    UserRoleModel(
      id: '4',
      fullName: 'Fatima Customer',
      email: 'fatima@gmail.com',
      role: UserRole.customer,
    ),
  ];

  final TextEditingController searchController =
      TextEditingController();

  String searchText = '';

  bool get canAddUsers =>
      widget.currentRole == UserRole.superAdmin;

  List<UserRoleModel> get filteredUsers {
    return users.where((user) {
      return user.fullName.toLowerCase().contains(
            searchText.toLowerCase(),
          ) ||
          user.email.toLowerCase().contains(
            searchText.toLowerCase(),
          );
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void showAddUserDialog() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();

    UserRole selectedRole = UserRole.staff;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add New User'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                      ),
                    ),
                    TextField(
                      controller: emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email Address',
                      ),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<UserRole>(
                      value: selectedRole,
                      decoration: const InputDecoration(
                        labelText: 'Select Role',
                      ),
                      items: UserRole.values.map((role) {
                        return DropdownMenuItem(
                          value: role,
                          child: Text(
                            UserRoleModel(
                              id: '',
                              fullName: '',
                              email: '',
                              role: role,
                            ).roleName,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedRole = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final email = emailController.text.trim();

                    if (name.isEmpty ||
                        email.isEmpty ||
                        !email.contains('@')) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Enter valid user details'),
                        ),
                      );
                      return;
                    }

                    if (users.any(
                      (user) =>
                          user.email.toLowerCase() ==
                          email.toLowerCase(),
                    )) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Email already exists'),
                        ),
                      );
                      return;
                    }

                    if (selectedRole == UserRole.superAdmin &&
                        !RolePermissions.canManageAdmins(
                          widget.currentRole,
                        )) {
                      return;
                    }

                    setState(() {
                      users.add(
                        UserRoleModel(
                          id: DateTime.now()
                              .microsecondsSinceEpoch
                              .toString(),
                          fullName: name,
                          email: email,
                          role: selectedRole,
                        ),
                      );
                    });

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('User added successfully'),
                      ),
                    );
                  },
                  child: const Text('Add User'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      nameController.dispose();
      emailController.dispose();
    });
  }

  void deleteUser(UserRoleModel user) {
    if (user.id == '1') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Main Super Admin cannot be deleted'),
        ),
      );
      return;
    }

    if (user.role == UserRole.superAdmin ||
        user.role == UserRole.admin ||
        user.role == UserRole.staff) {
      if (!canAddUsers) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Only Super Admin can delete staff'),
          ),
        );
        return;
      }
    }

    setState(() {
      users.remove(user);
    });
  }

  @override
  Widget build(BuildContext context) {
    final visibleUsers = filteredUsers;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      appBar: AppBar(
        title: const Text('User Management'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search users...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Users: ${users.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (canAddUsers)
                  ElevatedButton.icon(
                    onPressed: showAddUserDialog,
                    icon: const Icon(Icons.person_add),
                    label: const Text('Add User'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: visibleUsers.isEmpty
                  ? const Center(child: Text('No users found'))
                  : ListView.builder(
                      itemCount: visibleUsers.length,
                      itemBuilder: (context, index) {
                        final user = visibleUsers[index];

                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Icon(
                                user.role == UserRole.superAdmin
                                    ? Icons.shield
                                    : user.role == UserRole.admin
                                        ? Icons.admin_panel_settings
                                        : user.role == UserRole.staff
                                            ? Icons.badge
                                            : Icons.person,
                              ),
                            ),
                            title: Text(user.fullName),
                            subtitle: Text(
                              '${user.email}\n${user.roleName}',
                            ),
                            isThreeLine: true,
                            trailing: canAddUsers
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => deleteUser(user),
                                  )
                                : null,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}