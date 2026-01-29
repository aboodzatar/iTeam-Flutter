import 'package:flutter/material.dart';
import 'package:newiteam/Admin/AdminPanelScreen.dart';
import 'package:newiteam/Courses/courses_tab.dart';
import 'package:newiteam/Courses/my_courses_screen.dart';
import 'package:newiteam/Data/models/user_model.dart';
import 'package:newiteam/Data/services/auth_service.dart';
import 'package:newiteam/Data/token_util.dart';
import 'package:newiteam/Study_Plans/study_plan_section.dart';
import 'package:newiteam/doctors.dart';
import 'package:newiteam/gpa/GpaCalculatorPage.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:newiteam/IT_FactoryFiles/itfactory.dart';
import 'package:newiteam/home/home.dart';
import 'package:newiteam/profilepage.dart';
import 'package:newiteam/start/login.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class Mydrawer extends StatefulWidget {
  const Mydrawer({super.key});

  @override
  State<Mydrawer> createState() => _MydrawerState();
}

class _MydrawerState extends State<Mydrawer> {
  bool isAdmin = false;
  final AuthService authService = AuthService();
  File? _profileImage;
  late Future<UserProfile> futureProfile;
  String? _fullName;
  String? _username;
  String? _major;
  String? _skills;
  @override
  void initState() {
    super.initState();
    checkUserRole();
    loadProfileImage();
    futureProfile = _fetchProfile();
  }

  Future<UserProfile> _fetchProfile() async {
    final profile = await authService.getProfile();
    if (profile != null) {
      setState(() {
        _fullName = profile.fullName;
        _username = profile.username;
        _major = profile.major;
        _skills = profile.skills;
      });
      return profile;
    }

    final token = await authService.getToken();
    if (token != null) {
      return UserProfile(
        fullName: TokenUtil.getClaim(token, 'FullName') ?? "Unknown",
        username: TokenUtil.getClaim(token, 'Username') ?? "Unknown",
        major: TokenUtil.getClaim(token, 'Major') ?? "Not Set",
        skills: TokenUtil.getClaim(token, 'Skills') ?? "",
      );
    }

    return UserProfile(
      fullName: "Guest",
      username: "guest_user",
      major: "None",
      skills: "",
    );
  }

  Future<void> loadProfileImage() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/profile_image');
    if (await file.exists()) {
      setState(() {
        _profileImage = file;
      });
    }
  }

  void checkUserRole() async {
    final token = await authService.getToken();

    if (token != null) {
      final roles = TokenUtil.getRoles(token);
      if (roles.contains("Admin")) {
        setState(() {
          isAdmin = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 300,
      backgroundColor: AppColors.lightGreen,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 5, vertical: 30),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset('assets/iTeam.png'),
              SizedBox(height: 30),
              InkWell(
                onTap: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => ProfilePage()),
                    (Route<dynamic> route) => route.isFirst,
                  );
                },
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.darkGreen,
                      ),
                      child:
                          _profileImage != null
                              ? ClipOval(
                                child: Image.file(
                                  _profileImage!,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                ),
                              )
                              : Icon(
                                Icons.person,
                                color: AppColors.lightBrightGreen,
                                size: 40,
                              ),
                    ),
                    SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _fullName ?? "NO NAME",
                          style: TextStyle(
                            fontSize: 25,
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _username ?? "NO USER",
                          style: TextStyle(
                            color: Color.fromARGB(151, 24, 51, 25),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Divider(thickness: 1, color: AppColors.darkGreen),
              SizedBox(height: 10),
              Center(
                child: Text(
                  "Servisces",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Card(
                elevation: 5,
                child: ListTile(
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => Home()),
                      (Route<dynamic> route) => route.isFirst,
                    );
                  },
                  leading: Icon(Icons.book),
                  iconColor: AppColors.darkGreen,
                  textColor: AppColors.darkGreen,
                  title: Text("Home"),
                  splashColor: AppColors.lightBrightGreen,
                ),
              ),
              Card(
                elevation: 5,
                child: ListTile(
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => CourseListScreen(),
                      ),
                      (Route<dynamic> route) => route.isFirst,
                    );
                  },
                  leading: Icon(Icons.book),
                  iconColor: AppColors.darkGreen,
                  textColor: AppColors.darkGreen,
                  title: Text("Courses"),
                  splashColor: AppColors.lightBrightGreen,
                ),
              ),
              Card(
                elevation: 5,
                child: ListTile(
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => MyCoursesScreen(),
                      ),
                      (Route<dynamic> route) => route.isFirst,
                    );
                  },
                  leading: Icon(Icons.favorite),
                  iconColor: AppColors.darkGreen,
                  textColor: AppColors.darkGreen,
                  title: Text("My Courses"),
                  splashColor: AppColors.lightBrightGreen,
                ),
              ),
              Card(
                elevation: 5,
                child: ListTile(
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => DoctorsEmailTab(),
                      ),
                      (Route<dynamic> route) => route.isFirst,
                    );
                  },
                  leading: Icon(Icons.email),
                  iconColor: AppColors.darkGreen,
                  textColor: AppColors.darkGreen,
                  title: Text("Doctors Emails"),
                  splashColor: AppColors.lightBrightGreen,
                ),
              ),
              Card(
                elevation: 5,
                child: ListTile(
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => GpaCalculatorScreen(),
                      ),
                      (Route<dynamic> route) => route.isFirst,
                    );
                  },
                  leading: Icon(Icons.calculate),
                  iconColor: AppColors.darkGreen,
                  textColor: AppColors.darkGreen,
                  title: Text("GPA Calculator"),
                  splashColor: AppColors.lightBrightGreen,
                ),
              ),
              Card(
                elevation: 5,
                child: ListTile(
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => StudyPlanSection(),
                      ),
                      (Route<dynamic> route) => route.isFirst,
                    );
                  },
                  leading: Icon(Icons.arrow_upward),
                  iconColor: AppColors.darkGreen,
                  textColor: AppColors.darkGreen,
                  title: Text("Study Plans"),
                  splashColor: AppColors.lightBrightGreen,
                ),
              ),
              Card(
                elevation: 5,
                child: ListTile(
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => ItFactory()),
                      (Route<dynamic> route) => route.isFirst,
                    );
                  },
                  leading: Icon(Icons.factory),
                  iconColor: AppColors.darkGreen,
                  textColor: AppColors.darkGreen,
                  title: Text("IT Factory"),
                  splashColor: AppColors.lightBrightGreen,
                ),
              ),
              SizedBox(height: 10),
              Divider(thickness: 1, color: AppColors.darkGreen),
              SizedBox(height: 10),
              Center(
                child: Text(
                  "Settings",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Card(
                elevation: 5,
                child: ListTile(
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => ProfilePage()),
                      (Route<dynamic> route) => route.isFirst,
                    );
                  },
                  leading: Icon(Icons.person),
                  iconColor: AppColors.darkGreen,
                  textColor: AppColors.darkGreen,
                  title: Text("Profile"),
                  splashColor: AppColors.lightBrightGreen,
                ),
              ),

              // Show Admin Panel only if user has "Admin" role
              if (isAdmin)
                Card(
                  elevation: 5,
                  child: ListTile(
                    onTap: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => AdminPanelScreen(),
                        ),
                        (Route<dynamic> route) => route.isFirst,
                      );
                    },
                    leading: Icon(Icons.admin_panel_settings),
                    iconColor: AppColors.darkGreen,
                    textColor: AppColors.darkGreen,
                    title: Text("Admin Panel"),
                    splashColor: AppColors.lightBrightGreen,
                  ),
                ),

              Card(
                elevation: 5,
                child: ListTile(
                  onTap: () async {
                    final authService = AuthService();
                    await authService.logout();

                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => Login()),
                      (Route<dynamic> route) => false,
                    );
                  },
                  leading: Icon(Icons.logout, color: AppColors.red),
                  iconColor: AppColors.darkGreen,
                  textColor: AppColors.darkGreen,
                  title: Text("Logout", style: TextStyle(color: AppColors.red)),
                  splashColor: AppColors.lightBrightGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
