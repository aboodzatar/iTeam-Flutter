import 'package:flutter/material.dart';
import 'package:newiteam/Data/services/auth_service.dart';
import 'package:newiteam/Data/models/request_model.dart'; // Your DTO
import 'package:newiteam/IT_FactoryFiles/search.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class ExchangeCoursesTab extends StatefulWidget {
  const ExchangeCoursesTab({Key? key}) : super(key: key);

  @override
  State<ExchangeCoursesTab> createState() => _ExchangeCoursesTabState();
}

class _ExchangeCoursesTabState extends State<ExchangeCoursesTab> {
  List<ITFactoryRequestDto> courses = [];
  List<ITFactoryRequestDto> filteredCourses = [];
  String searchQuery = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final authService = AuthService();
    final fetched = await authService.fetchLostFoundItems("ExchangeCourses");

    setState(() {
      courses = fetched;
      filteredCourses = fetched;
      isLoading = false;
    });
  }

  void _filterList(String query) {
    setState(() {
      searchQuery = query;
      if (query.isEmpty) {
        filteredCourses = courses;
      } else {
        filteredCourses =
            courses.where((course) {
              return course.title!.toLowerCase().contains(
                    query.toLowerCase(),
                  ) ||
                  course.details!.toLowerCase().contains(query.toLowerCase());
            }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              MySearchBar(
                hintText: "Search courses...",
                onTextChanged: _filterList,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: filteredCourses.length,
                  itemBuilder: (context, index) {
                    final course = filteredCourses[index];
                    return Card(
                      color: AppColors.lightGreen,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              course.title!,
                              style: const TextStyle(
                                color: AppColors.darkGreen,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text("Description: ${course.details}"),
                            const SizedBox(height: 4),
                            GestureDetector(
                              onTap: () async {
                                final url = Uri.parse(course.whatsAppLink!);
                                if (await canLaunchUrl(url)) {
                                  await launchUrl(
                                    url,
                                    mode: LaunchMode.externalApplication,
                                  );
                                } else {
                                  // Optionally show error
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: AppColors.red,
                                      content: Text(
                                        'Could not launch WhatsApp',
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: Row(
                                children: [
                                  const Icon(
                                    FontAwesomeIcons.whatsapp,
                                    size: 16,
                                    color: AppColors.primaryGreen,
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'Contact Me',
                                    style: TextStyle(
                                      decoration:
                                          TextDecoration.underline, // Optional
                                      color: AppColors.primaryGreen,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
  }
}
