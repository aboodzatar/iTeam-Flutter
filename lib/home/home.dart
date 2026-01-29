import 'package:flutter/material.dart';
import 'package:newiteam/Courses/courses_tab.dart';
import 'package:newiteam/Data/services/auth_service.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:newiteam/home/itServices.dart';
import 'package:newiteam/home/logo.dart';
import 'package:newiteam/home/myappbar.dart';
import 'package:newiteam/home/mydrawer.dart';
import 'package:newiteam/home/contact_us_section.dart';
import 'dart:ui';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final AuthService authService = AuthService();
  int doctorCount = 0;
  int courseCount = 0;
  int userCount = 0;
  int itRequestsCount = 0;
  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  void _loadCounts() async {
    final d = await authService.getDoctorCount();
    final c = await authService.getCourseCount();
    final u = await authService.getUsersCount();
    final i = await authService.getITRequestsCount();
    setState(() {
      doctorCount = d;
      courseCount = c;
      userCount = u;
      itRequestsCount = i;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(),
      drawer: Mydrawer(),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              // ========== Hero Section ==========
              Stack(
                children: [
                  Image.asset(
                    'assets/5807675127662493824.jpg',
                    fit: BoxFit.cover,
                  ),
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                    child: Container(color: Colors.black.withOpacity(0.2)),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 30),
                        const Text(
                          "All-in-One Study Hub for IT Students",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Welcome to your go-to spot for everything IT. Whether you need course reviews, quick PDF notes, or video guides, we’ve got it all!",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color.fromARGB(185, 255, 255, 255),
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) => CourseListScreen(),
                              ),
                              (route) => route.isFirst,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.lightBrightGreen,
                            padding: const EdgeInsets.symmetric(horizontal: 30),
                          ),
                          child: const Text(
                            "Browse Courses",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ========== IT Services Section ==========
              const ItServicesSection(),

              const SizedBox(height: 20),

              // ========== Stats Title ==========
              const Text(
                "Quick Glance at Our IT Ecosystem",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
              const SizedBox(height: 16),

              // ========== Stats Rows ==========
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _buildStatRow(
                      icon: Icons.person,
                      text: "+ $doctorCount Doctors Emails!",
                      color: Colors.teal[100],
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      icon: Icons.menu_book_rounded,
                      text: "+ $courseCount Courses Available for Exploration",
                      color: Colors.blue[100],
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      icon: Icons.people_outline,
                      text: "+ $userCount Students Joined Our Platform",
                      color: Colors.purple[100],
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      icon: Icons.factory,
                      text: "+ $itRequestsCount IT Factory Requests!",
                      color: Colors.indigo[100],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // ========== About Us Section ==========
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Left Column: Text + Button
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: const Text(
                              "About iTeam",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkGreen,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "iTeam is your all-in-one academic companion crafted for IT students. "
                            "We bring together course materials, doctor contacts, student support tools, "
                            "and helpful services to make your university life more productive, connected, "
                            "and efficient. Whether you're exploring new subjects or looking to contribute, "
                            "we welcome every learner with open arms.",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              // TODO: Navigate to join/registration page
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.lightBrightGreen,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 30,
                              ),
                            ),
                            child: const Text(
                              "Join Us",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Right Image (half offscreen)
                    Expanded(
                      flex: 1,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: ClipOval(child: Logo(width: 400)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              ContactUsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow({
    required IconData icon,
    required String text,
    Color? color,
  }) {
    final iconWidget = Icon(icon, size: 32, color: AppColors.primaryGreen);
    final textWidget = Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Text(
          text,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color ?? AppColors.lightGreen,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(blurRadius: 5, color: Colors.black12)],
      ),
      child: Row(children: [iconWidget, textWidget]),
    );
  }
}
