import 'package:flutter/material.dart';
import 'package:newiteam/Study_Plans/course_department.dart';
import 'package:newiteam/helpers/colors.dart';

class StudyPlanTab extends StatelessWidget {
  final CourseDepartment department;

  const StudyPlanTab({Key? key, required this.department}) : super(key: key);

  void _downloadImage(BuildContext context) {
    final link = department.downloadLink;
    CourseDepartment.openUrl(link); // This now works!
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Display image from assets
          Wrap(
            alignment: WrapAlignment.center, // Center the image horizontally
            runAlignment:
                WrapAlignment.center, // Optional: center vertically in parent
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                color: AppColors.lightBrightGreen,
                child: Image.asset(
                  "assets/study_plans/${department.assetPath}",
                  fit: BoxFit.contain,
                  width:
                      MediaQuery.of(context).size.width *
                      0.8, // Set your own size or let image define it
                  height: 400,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Download Button
          ElevatedButton.icon(
            onPressed: () => _downloadImage(context),
            icon: const Icon(Icons.download),
            label: Text("Download ${department.name} Plan"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade300,
              foregroundColor: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
