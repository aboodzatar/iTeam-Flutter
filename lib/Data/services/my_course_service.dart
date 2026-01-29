import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:newiteam/Data/models/course.dart';
import 'auth_interceptor.dart';

class MyCourseService {
  final Dio dioWithAuth = Dio(
    BaseOptions(
      baseUrl: "https://itnation-api-836130517543.us-central1.run.app/api",
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  )..interceptors.add(AuthInterceptor(storage: const FlutterSecureStorage()));

  Future<bool> addToFavorites(int courseId) async {
    try {
      final response = await dioWithAuth.post(
        "/MyCourses",
        data: {"courseId": courseId},
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Error adding to favorites: $e");
      return false;
    }
  }

  Future<List<Course>> getAllMyCourses() async {
    try {
      final response = await dioWithAuth.get("/MyCourses");

      if (response.statusCode == 200) {
        final List<dynamic> myCoursesJson = response.data['\$values'];

        List<Course> courses = [];

        for (var item in myCoursesJson) {
          final courseJson = item['course'];
          if (courseJson != null) {
            courses.add(Course.fromJson(courseJson));
          }
        }

        return courses;
      } else {
        throw Exception("Failed to load courses");
      }
    } catch (e) {
      print("Error fetching MyCourses: $e");
      return [];
    }
  }
}
