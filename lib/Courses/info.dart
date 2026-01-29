import 'package:flutter/material.dart';
import 'package:newiteam/Data/models/courseResources.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:newiteam/home/myappbar.dart';
import 'package:newiteam/home/mydrawer.dart';
import 'package:newiteam/Data/models/course.dart';

class CourseDetailPage extends StatefulWidget {
  final Course course;

  const CourseDetailPage({Key? key, required this.course}) : super(key: key);

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  void _launchUrl(String? url) async {
    if (url == null || url.isEmpty) return;

    final uri = Uri.parse(url.trim());
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      debugPrint('Could not launch $url');
    }
  }

  List<Widget> _buildResourceList(List<CourseResource> items, String type) {
    final filtered =
        items
            .where(
              (res) => res.resourceType?.toLowerCase() == type.toLowerCase(),
            )
            .toList();

    if (filtered.isEmpty) {
      return [const ListTile(title: Text("No resources found"))];
    }

    return filtered.map((res) {
      return ListTile(
        leading: Icon(Icons.attach_file, color: _getColorForResourceType(type)),
        title: Text(res.name ?? 'Unnamed Resource'),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
        onTap: () => _launchUrl(res.url),
      );
    }).toList();
  }

  Color _getColorForResourceType(String type) {
    switch (type.toLowerCase()) {
      case 'testbank':
        return Colors.red;
      case 'video':
        return Colors.blue;
      default:
        return AppColors.primaryGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;

    return Scaffold(
      appBar: MyAppBar(),
      drawer: Mydrawer(),
      body: Container(
        padding: const EdgeInsets.all(16),
        color: AppColors.white,
        child: ListView(
          children: [
            // Course Info Card
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              color: AppColors.lightGreen,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Text(
                      "Description: ${course.description}",
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Text(
                      "Department: ${course.department}",
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => _launchUrl(course.whatsAppGroupLink),
                      icon: const Icon(
                        Icons.group,
                        color: AppColors.primaryGreen,
                      ),
                      label: const Text(
                        "Join WhatsApp Group",
                        style: TextStyle(color: AppColors.primaryGreen),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.lightBrightGreen,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Tabs for Resources
            DefaultTabController(
              length: 3,
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          spreadRadius: 1,
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: Container(
                      color: AppColors.lightGreen,
                      child: const TabBar(
                        labelColor: AppColors.primaryGreen,
                        indicatorColor: AppColors.primaryGreen,
                        tabs: [
                          Tab(text: "Test Bank"),
                          Tab(text: "Study Resources"),
                          Tab(text: "Videos"),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 500,
                    child: TabBarView(
                      children: [
                        // Test Bank
                        ListView(
                          children: _buildResourceList(
                            course.resources,
                            "TestBank",
                          ),
                        ),

                        // Study Resources (PDFs)
                        ListView(
                          children: _buildResourceList(
                            course.resources,
                            "StudyResource",
                          ),
                        ),

                        // Videos
                        ListView(
                          children: _buildResourceList(
                            course.resources,
                            "Video",
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
