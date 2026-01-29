import 'package:dio/dio.dart';
import 'package:newiteam/Data/models/course.dart';
import 'package:newiteam/Data/models/course_with_favorite.dart';
import '../models/doctor.dart';

class ApiService {
  final Dio dio;

  ApiService(this.dio);

  Future<List<Doctor>> fetchDoctors() async {
    try {
      final response = await dio.get("/Doctors");
      print('Response status: ${response.statusCode}');
      print('Raw API Response: ${response.data}');

      if (response.statusCode == 200) {
        // Check if response contains '$values' key
        final dynamic rawData = response.data;

        if (rawData is Map<String, dynamic> &&
            rawData.containsKey('\$values')) {
          final List<dynamic> data = rawData['\$values'];
          return data.map((json) => Doctor.fromJson(json)).toList();
        } else if (rawData is List) {
          // If it's already a list (fallback)
          return rawData.map((json) => Doctor.fromJson(json)).toList();
        } else {
          throw Exception("Unexpected data format");
        }
      } else {
        throw Exception("Failed to load doctors: ${response.statusMessage}");
      }
    } catch (e) {
      print("Error fetching doctors: $e");
      rethrow;
    }
  }

  Future<List<CourseWithFavoriteStatus>> getCoursesWithFavoriteStatus() async {
    try {
      // Step 1: Get all courses
      final response = await dio.get('/Courses');
      print('Response status: ${response.statusCode}');
      print('Raw API Response: ${response.data}');

      List<Course> allCourses = [];

      if (response.statusCode == 200) {
        final dynamic rawData = response.data;

        if (rawData is Map<String, dynamic> &&
            rawData.containsKey('\$values')) {
          final List<dynamic> data = rawData['\$values'];
          allCourses = data.map((json) => Course.fromJson(json)).toList();
        } else if (rawData is List) {
          allCourses = rawData.map((json) => Course.fromJson(json)).toList();
        } else {
          throw Exception("Unexpected data format");
        }
      } else {
        throw Exception("Failed to load courses: ${response.statusMessage}");
      }

      // Step 2: For each course, check if it's a favorite
      final List<CourseWithFavoriteStatus> coursesWithFavorite = [];

      for (var course in allCourses) {
        final int courseId = course.id ?? -1;

        if (courseId == -1) continue;

        final isFavoriteResponse = await dio.get(
          "/MyCourses/isfavorite/$courseId",
        );

        if (isFavoriteResponse.statusCode == 200) {
          final bool isFavorite = isFavoriteResponse.data as bool;
          coursesWithFavorite.add(
            CourseWithFavoriteStatus(course: course, isFavorite: isFavorite),
          );
        } else {
          // Default to false if failed
          coursesWithFavorite.add(
            CourseWithFavoriteStatus(course: course, isFavorite: false),
          );
        }
      }

      return coursesWithFavorite;
    } catch (e) {
      print("Error fetching courses with favorite status: $e");
      rethrow;
    }
  }
}
