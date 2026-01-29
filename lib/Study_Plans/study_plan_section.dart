import 'package:flutter/material.dart';
import 'package:newiteam/Study_Plans/course_department.dart';

import 'package:newiteam/Study_Plans/study_plan_tab.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:newiteam/home/logo.dart';
import 'package:newiteam/home/mydrawer.dart';

class StudyPlanSection extends StatelessWidget {
  const StudyPlanSection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: CourseDepartment.values.length,
      child: Scaffold(
        drawer: Mydrawer(),
        appBar: AppBar(
          backgroundColor: AppColors.lightGreen,
          actions: [Logo(width: 70)],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: "CS"),
              Tab(text: "CIS"),
              Tab(text: "CYS"),
              Tab(text: "AI"),
              Tab(text: "BIT"),
              Tab(text: "DS"),
            ],
          ),
        ),
        body: TabBarView(
          children:
              CourseDepartment.values.map((dept) {
                return StudyPlanTab(department: dept);
              }).toList(),
        ),
      ),
    );
  }
}
