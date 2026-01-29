import 'package:flutter/material.dart';
import 'package:newiteam/Admin/AllRequestsScreen.dart';
import 'package:newiteam/Admin/AllUsersScreen.dart';
import 'package:newiteam/Data/services/auth_service.dart';
import 'package:newiteam/home/myappbar.dart';
import 'package:newiteam/home/mydrawer.dart';
import '../../helpers/colors.dart'; // Adjust the import path if needed

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  String adminName = "Admin";
  final AuthService authService = AuthService();

  @override
  void initState() {
    super.initState();
    loadAdminName();
  }

  Future<void> loadAdminName() async {
    final profile = await authService.getProfile();

    setState(() {
      adminName = profile!.fullName;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightGreen,
      appBar: MyAppBar(),
      drawer: Mydrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Welcome, $adminName 👋",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            SizedBox(height: 10),
            Text(
              "Please read the following carefully:",
              style: TextStyle(
                fontSize: 18,
                color: AppColors.darkGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 10),
            InstructionItem("1. Be cautious when changing user roles."),
            InstructionItem("2. Do not delete or modify important requests."),
            InstructionItem(
              "3. Always double-check before confirming actions.",
            ),
            SizedBox(height: 20),
            AdminCard(
              title: "IT Factory Requests",
              icon: Icons.factory,
              description:
                  "Review, accept, or reject student project requests submitted to the IT Factory.",
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => AllRequestsScreen()),
                );
              },
            ),
            SizedBox(height: 20),
            AdminCard(
              title: "Users Management",
              icon: Icons.people,
              description:
                  "Change user passwords or promote users to admin status safely.",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AllUsersScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class InstructionItem extends StatelessWidget {
  final String text;
  const InstructionItem(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.warning, color: AppColors.red, size: 20),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: AppColors.darkGreen, fontSize: 16),
          ),
        ),
      ],
    );
  }
}

class AdminCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  const AdminCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: AppColors.lightBrightGreen,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.lightBrightGreen.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkGreen.withOpacity(0.3),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 30, color: AppColors.darkGreen),
                SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Text(
              description,
              style: TextStyle(
                fontSize: 16,
                color: AppColors.darkGreen.withOpacity(0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
