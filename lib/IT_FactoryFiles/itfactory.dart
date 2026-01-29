import 'package:flutter/material.dart';
import 'package:newiteam/IT_FactoryFiles/exchangecourses.dart';
import 'package:newiteam/IT_FactoryFiles/form.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:newiteam/home/logo.dart';
import 'package:newiteam/IT_FactoryFiles/lostfound.dart';
import 'package:newiteam/home/mydrawer.dart';
import 'package:newiteam/IT_FactoryFiles/projectgroubs.dart';

class ItFactory extends StatelessWidget {
  const ItFactory({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.lightGreen,
          actions: [Logo(width: 70)],
          bottom: const TabBar(
            tabs: [
              Text(
                "Exchange Courses",
                maxLines: 2,
                overflow: TextOverflow.visible,
                textAlign: TextAlign.center,
              ),
              Tab(text: "Lost & Found"),
              Text(
                "Project Groups",
                maxLines: 2,
                overflow: TextOverflow.visible,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        drawer: Mydrawer(),
        body: TabBarView(
          children: [ExchangeCoursesTab(), LostFoundTab(), ProjectGroupsTab()],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => DynamicFormScreen()),
            );
          },
          tooltip: 'Add New IT Factory',
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
