import 'package:newiteam/Data/models/course.dart';

class CourseWithFavoriteStatus {
  final Course course;
  final bool isFavorite;

  CourseWithFavoriteStatus({required this.course, required this.isFavorite});
}
