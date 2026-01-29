import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:newiteam/Data/models/request_model.dart';
import 'package:newiteam/Data/services/auth_service.dart';
import 'package:newiteam/IT_FactoryFiles/search.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:url_launcher/url_launcher.dart';

class ProjectGroupsTab extends StatefulWidget {
  const ProjectGroupsTab({Key? key}) : super(key: key);

  @override
  State<ProjectGroupsTab> createState() => _ProjectGroupsTabState();
}

class _ProjectGroupsTabState extends State<ProjectGroupsTab> {
  List<ITFactoryRequestDto> projects = [];
  List<ITFactoryRequestDto> filteredProjects = [];
  String searchQuery = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  void _loadProjects() async {
    final authService = AuthService();
    final fetched = await authService.fetchLostFoundItems("ProjectTeam");

    setState(() {
      projects = fetched;
      filteredProjects = fetched;
      isLoading = false;
    });
  }

  void _filterList(String query) {
    setState(() {
      searchQuery = query;
      if (query.isEmpty) {
        filteredProjects = projects;
      } else {
        filteredProjects =
            projects.where((project) {
              return project.title!.toLowerCase().contains(
                    query.toLowerCase(),
                  ) ||
                  project.details!.toLowerCase().contains(query.toLowerCase());
            }).toList();
      }
    });
  }

  void _deleteItem(BuildContext context, int index) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Deleted Project Group #${index + 1}")),
    );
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
                hintText: "Search project groups...",
                onTextChanged: _filterList,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: filteredProjects.length,
                  itemBuilder: (context, index) {
                    final project = filteredProjects[index];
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
                              project.title!,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: AppColors.darkGreen,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text("Description: ${project.details}"),
                            const SizedBox(height: 4),
                            GestureDetector(
                              onTap: () async {
                                final url = Uri.parse(project.whatsAppLink!);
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
