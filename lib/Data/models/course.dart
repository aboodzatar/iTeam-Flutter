import 'package:newiteam/Data/models/courseResources.dart';

class Course {
  final int? id;
  final String name;
  final String department;
  final String description;
  final String? whatsAppGroupLink;
  final String? advSection;
  final DateTime? reminderDate;
  final List<CourseResource> resources;

  Course({
    this.id,
    required this.name,
    required this.department,
    required this.description,
    this.whatsAppGroupLink,
    this.advSection,
    this.reminderDate,
    this.resources = const [],
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    final List<CourseResource> resourceList = [];

    final resourcesJson = json['resources'];
    if (resourcesJson != null && resourcesJson is Map<String, dynamic>) {
      final List<dynamic>? values = resourcesJson['\$values'] as List<dynamic>?;

      if (values != null) {
        for (var item in values) {
          if (item is Map<String, dynamic>) {
            resourceList.add(CourseResource.fromJson(item));
          }
        }
      }
    }

    return Course(
      id: json['courseId'],
      name: json['name'] ?? 'No Name',
      department: json['department'] ?? 'Unknown Department',
      description: json['description'] ?? '',
      whatsAppGroupLink: json['whatsAppGroupLink'],
      advSection: json['advSection'],
      reminderDate:
          json['reminderDate'] != null
              ? DateTime.tryParse(json['reminderDate'])
              : null,
      resources: resourceList,
    );
  }
}
