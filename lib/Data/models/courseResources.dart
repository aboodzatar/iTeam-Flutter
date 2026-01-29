class CourseResource {
  final int? id;
  final String? name;
  final String? url;
  final String? resourceType;
  final int? courseId;

  CourseResource({
    this.id,
    this.name,
    this.url,
    this.resourceType,
    this.courseId,
  });

  factory CourseResource.fromJson(Map<String, dynamic> json) {
    return CourseResource(
      id: json['Id'] ?? json['id'],
      name: json['Name'] ?? json['name'],
      url: json['Url'] ?? json['url'],
      resourceType: json['ResourceType'] ?? json['resourceType'],
      courseId: json['CourseId'] ?? json['courseId'],
    );
  }
}
