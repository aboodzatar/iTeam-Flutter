import 'package:flutter/material.dart';
import 'package:newiteam/Data/models/PromoteUserModel.dart';
import 'package:newiteam/Data/models/admin_change_password_model.dart';
import 'package:newiteam/Data/models/user_with_role.dart';
import 'package:newiteam/Data/services/auth_service.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:newiteam/home/myappbar.dart';
import 'package:newiteam/home/mydrawer.dart';

class AllUsersScreen extends StatefulWidget {
  const AllUsersScreen({Key? key}) : super(key: key);

  @override
  State<AllUsersScreen> createState() => _AllUsersScreenState();
}

class _AllUsersScreenState extends State<AllUsersScreen> {
  late Future<List<UserWithRole>> futureUsers;
  final authService = AuthService();

  List<UserWithRole> allUsers = [];
  List<UserWithRole> filteredUsers = [];

  String currentFilter = "ALL";
  String currentSearchQuery = "";

  @override
  void initState() {
    super.initState();
    futureUsers = authService.getAllUsers();

    _fetchUsers();
  }

  void _fetchUsers() async {
    try {
      final data = await authService.getAllUsers();
      setState(() {
        allUsers = data;
        filteredUsers = data;
      });
    } catch (e) {
      print("Error fetching users: $e");
    }
  }

  void _filterUsers(String query, String roleFilter) {
    setState(() {
      currentSearchQuery = query;

      // Apply filtering
      filteredUsers =
          allUsers.where((user) {
            bool matchesRole =
                roleFilter == "ALL" ||
                (roleFilter == "Admin" && user.roles.contains("Admin")) ||
                (roleFilter == "User" && user.roles.contains("User"));

            bool matchesSearch =
                query.isEmpty ||
                user.fullName.toLowerCase().contains(query.toLowerCase()) ||
                user.userName.toLowerCase().contains(query.toLowerCase());

            return matchesRole && matchesSearch;
          }).toList();
    });
  }

  void _showChangePasswordDialog(BuildContext context, String username) {
    final newPassController1 = TextEditingController();
    final newPassController2 = TextEditingController();

    final _formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Change Password for $username",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: newPassController1,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: "New Password",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    validator: (value) {
                      if (value != newPassController1.text) {
                        return "Passwords do not match";
                      }
                      return null;
                    },
                    controller: newPassController2,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: "Confirm New Password",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () async {
                      // ✅ Trigger validation
                      if (!_formKey.currentState!.validate()) {
                        return; // If validation fails, stop here
                      }

                      final model = AdminChangePasswordModel(
                        username: username,
                        newPassword: newPassController1.text,
                      );

                      final result = await authService.adminChangeUserPassword(
                        model,
                      );
                      Navigator.pop(context); // Close dialog

                      if (result == "Password changed successfully") {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("✅ Password changed successfully"),
                            backgroundColor: AppColors.primaryGreen,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("❌ $result"),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.lock_reset, color: Colors.black),
                    label: const Text("Change Password"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.lightBrightGreen,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 20,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<UserWithRole> _applyCurrentFilterAndSearch(List<UserWithRole> users) {
    return users.where((user) {
      bool matchesRole =
          currentFilter == "ALL" ||
          (currentFilter == "Admin" && user.roles.contains("Admin")) ||
          (currentFilter == "User" && user.roles.contains("User"));

      bool matchesSearch =
          currentSearchQuery.isEmpty ||
          user.fullName.toLowerCase().contains(
            currentSearchQuery.toLowerCase(),
          ) ||
          user.userName.toLowerCase().contains(
            currentSearchQuery.toLowerCase(),
          );

      return matchesRole && matchesSearch;
    }).toList();
  }

  void _showPromoteDemoteDialog(
    BuildContext context,
    String username,
    bool isAdmin,
  ) {
    final title = isAdmin ? "Demote to User" : "Promote to Admin";
    final subtitle =
        isAdmin
            ? "Are you sure you want to demote $username?"
            : "Are you sure you want to promote $username?";

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(title),
            content: Text(subtitle),
            actions: [
              TextButton(
                onPressed: Navigator.of(context).pop,
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () async {
                  final success = await authService.promoteUserToAdmin(
                    PromoteUserModel(username: username),
                  );
                  Navigator.of(context).pop();

                  if (success) {
                    final updatedUsers = await authService.getAllUsers();
                    setState(() {
                      allUsers = updatedUsers;
                      filteredUsers = _applyCurrentFilterAndSearch(
                        updatedUsers,
                      );
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("$username updated successfully"),
                        backgroundColor: AppColors.primaryGreen,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Failed to update role"),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                  }
                },
                child: Text(title),
              ),
            ],
          ),
    );
  }

  void _refreshUsers(BuildContext context) {
    setState(() {
      futureUsers = authService.getAllUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(),
      drawer: Mydrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<List<UserWithRole>>(
          future: futureUsers,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("No users found."));
            } else {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          onChanged: (query) {
                            _filterUsers(query, currentFilter);
                          },
                          decoration: const InputDecoration(
                            labelText: "Search by name or username",
                            prefixIcon: Icon(Icons.search),
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: DropdownButtonFormField<String>(
                          value: currentFilter,
                          items: const [
                            DropdownMenuItem(value: "ALL", child: Text("All")),
                            DropdownMenuItem(
                              value: "Admin",
                              child: Text("Admin"),
                            ),
                            DropdownMenuItem(
                              value: "User",
                              child: Text("User"),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                currentFilter = value;
                              });
                              _filterUsers(currentSearchQuery, value);
                            }
                          },
                          decoration: const InputDecoration(
                            labelText: "Role Filter",
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = filteredUsers[index];
                        bool isAdmin = user.roles.contains("Admin");

                        return Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: AppColors.primaryGreen.withOpacity(0.3),
                            ),
                          ),
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Full Name
                                Row(
                                  children: [
                                    const Text(
                                      "Full Name: ",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(user.fullName ?? 'Unknown'),
                                  ],
                                ),
                                const SizedBox(height: 8),

                                // Username
                                Row(
                                  children: [
                                    const Text(
                                      "Username: ",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(user.userName ?? 'Unknown'),
                                  ],
                                ),
                                const SizedBox(height: 8),

                                // Roles
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Roles: ",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      children:
                                          user.roles.map((role) {
                                            Color chipColor =
                                                role == "Admin"
                                                    ? Colors.red.shade100
                                                    : Colors.green.shade100;

                                            return Chip(
                                              backgroundColor: chipColor,
                                              label: Text(role),
                                            );
                                          }).toList(),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // Buttons
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    if (user.userName != 'abood')
                                      ElevatedButton(
                                        onPressed:
                                            () => _showChangePasswordDialog(
                                              context,
                                              user.userName,
                                            ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.primaryGreen,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                        child: const Text(
                                          "Change PW",
                                          style: TextStyle(
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ),
                                    const SizedBox(width: 8),
                                    if (user.userName != 'abood')
                                      ElevatedButton(
                                        onPressed:
                                            () => _showPromoteDemoteDialog(
                                              context,
                                              user.userName,
                                              isAdmin,
                                            ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              isAdmin
                                                  ? AppColors.red
                                                  : AppColors.primaryGreen,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          isAdmin ? "Demote" : "Promote",
                                          style: const TextStyle(
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            }
          },
        ),
      ),
    );
  }
}
