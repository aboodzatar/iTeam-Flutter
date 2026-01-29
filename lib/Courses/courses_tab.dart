import 'package:flutter/material.dart';
import 'package:newiteam/Courses/courses_card.dart';
import 'package:newiteam/Courses/upload_form.dart';
import 'package:newiteam/Data/models/course.dart';
import 'package:newiteam/Data/models/course_with_favorite.dart';
import 'package:newiteam/Data/services/api_service.dart';
import 'package:newiteam/Data/services/auth_service.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:newiteam/home/myappbar.dart';
import 'package:newiteam/home/mydrawer.dart';

// Enum for departments
enum CourseDepartment { all, cs, cis, ai, ds, bit, cys }

class CourseListScreen extends StatefulWidget {
  CourseListScreen({Key? key}) : super(key: key);

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  List<CourseWithFavoriteStatus> allCourses = [];
  // Filtered list shown on screen
  List<CourseWithFavoriteStatus> filteredCourses = [];
  @override
  void initState() {
    super.initState();
    fetchCourses();
  }

  Future<void> fetchCourses() async {
    try {
      final authService = AuthService();
      final courses =
          await ApiService(
            authService.dioWithAuth,
          ).getCoursesWithFavoriteStatus();
      setState(() {
        allCourses = courses;
        filteredCourses = courses;
      });
    } catch (e) {
      print("Error fetching courses: $e");
    }
  }

  // Input values
  String searchQuery = '';
  CourseDepartment selectedDept = CourseDepartment.all;
  void _filterCourses(String query, CourseDepartment dept) {
    setState(() {
      searchQuery = query;
      selectedDept = dept;

      filteredCourses =
          allCourses.where((course) {
            final matchesSearch =
                course.course.name.toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
                course.course.description.toLowerCase().contains(
                  query.toLowerCase(),
                );

            final matchesDept =
                selectedDept == CourseDepartment.all ||
                course.course.department == dept.name.toUpperCase();

            return matchesSearch && matchesDept;
          }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.lightBrightGreen,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => UploadFormPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
      appBar: MyAppBar(),
      drawer: Mydrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Courses',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ===== Search Field =====
                Expanded(
                  flex: 2,
                  child: TextField(
                    onChanged: (value) => _filterCourses(value, selectedDept),
                    decoration: const InputDecoration(
                      labelText: "Search Courses",
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),

                // ===== Department Dropdown =====
                Expanded(
                  flex: 1,
                  child: DropdownButtonFormField<CourseDepartment>(
                    value: selectedDept,
                    items:
                        CourseDepartment.values.map((dept) {
                          return DropdownMenuItem<CourseDepartment>(
                            value: dept,
                            child: Text(dept.name.toUpperCase()),
                          );
                        }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        _filterCourses(searchQuery, value);
                      }
                    },
                    decoration: const InputDecoration(
                      labelText: "Department",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ===== Course Cards =====
            Expanded(
              child: ListView.builder(
                itemCount: filteredCourses.length,
                itemBuilder: (context, index) {
                  final course = filteredCourses[index];
                  return CourseCard(
                    course: course.course,
                    isFavorite: course.isFavorite,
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
