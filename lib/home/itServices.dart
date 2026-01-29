import 'package:flutter/material.dart';
import 'package:newiteam/Courses/courses_tab.dart';
import 'package:newiteam/IT_FactoryFiles/itfactory.dart';
import 'package:newiteam/doctors.dart';
import 'package:newiteam/gpa/GpaCalculatorPage.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:newiteam/home/service_card.dart';

class ItServicesSection extends StatelessWidget {
  const ItServicesSection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Center(
            child: Text(
              "IT Services",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Icons Row
          Column(
            children: [
              ServiceCard(
                icon: Icons.book,
                title: "iStudy",
                description: "Access study materials and resources.",
                onTap: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => CourseListScreen()),
                    (Route<dynamic> route) => route.isFirst,
                  );
                },
              ),
              ServiceCard(
                icon: Icons.calculate,
                title: "Calculate GPA",
                description: "Calculate your semester and cumulative GPA.",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GpaCalculatorScreen(),
                    ),
                  );
                },
              ),
              ServiceCard(
                icon: Icons.build_circle_outlined,
                title: "IT Factory",
                description:
                    "Explore IT projects teams, Lost & Found items and Exchange Courses",
                onTap: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => ItFactory()),
                    (Route<dynamic> route) => route.isFirst,
                  );
                },
              ),
              ServiceCard(
                icon: Icons.person,
                title: "Doctors",
                description: "Find all doctors emails for IT faculty",
                onTap: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => DoctorsEmailTab()),
                    (Route<dynamic> route) => route.isFirst,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
