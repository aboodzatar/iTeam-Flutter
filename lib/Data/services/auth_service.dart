// services/auth_service.dart

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:newiteam/Data/models/LoginModel.dart';
import 'package:newiteam/Data/models/PromoteUserModel.dart';
import 'package:newiteam/Data/models/RegisterModel.dart';
import 'package:newiteam/Data/models/admin_change_password_model.dart';
import 'package:newiteam/Data/models/request_model.dart';
import 'package:newiteam/Data/models/update_user_model.dart';
import 'package:newiteam/Data/models/user_model.dart';
import 'package:newiteam/Data/models/user_with_role.dart';
import '../models/token_response.dart';
import 'auth_interceptor.dart';

class AuthService {
  final Dio _dio = Dio();
  final storage = const FlutterSecureStorage();

  final Dio dioWithAuth = Dio(
    BaseOptions(
      baseUrl: "https://itnation-api-836130517543.us-central1.run.app/api",
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  )..interceptors.add(AuthInterceptor(storage: const FlutterSecureStorage()));

  final String baseUrl =
      'https://itnation-api-836130517543.us-central1.run.app/api';

  // =================== LOGIN ===================
  Future<TokenResponse?> login(LoginModel model) async {
    try {
      final response = await _dio.post(
        '$baseUrl/Account/login',
        data: model.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final tokenResponse = TokenResponse.fromJson(response.data);
        final token = tokenResponse.token;

        final expiry =
            tokenResponse.expiry ?? DateTime.now().add(Duration(hours: 24));

        await storage.write(key: 'auth_token', value: token);
        await storage.write(
          key: 'auth_token_expiry',
          value: expiry.toIso8601String(),
        );

        return tokenResponse;
      } else {
        print("Login failed: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("Login error: $e");
      return null;
    }
  }

  Future<void> logout() async {
    await storage.delete(key: 'auth_token');
    await storage.delete(key: 'auth_token_expiry');
  }

  // =================== REGISTER ===================
  Future<String?> register(RegisterModel model) async {
    try {
      final response = await _dio.post(
        '$baseUrl/Account/register',
        data: model.toJson(),
      );

      if (response.statusCode == 200) {
        return "success";
      } else {
        return "Registration failed: ${response.statusMessage}";
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        final errors = e.response?.data['\$values'];
        if (errors != null && errors is List && errors.isNotEmpty) {
          return errors.first['description'];
        }
      }
      return "Unexpected error: ${e.message}";
    }
  }

  Future<UserProfile?> getProfile() async {
    try {
      final response = await dioWithAuth.get("/Account/profile");
      if (response.statusCode == 200) {
        final data = response.data;
        return UserProfile.fromJson(data);
      } else {
        throw Exception("Failed to load profile");
      }
    } catch (e) {
      print("Error fetching profile: $e");
      return null;
    }
  }

  Future<bool> updateUserInfo(UpdateUserModel model) async {
    try {
      final response = await dioWithAuth.post(
        '/Account/update-info',
        data: model.toJson(),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Error updating profile: $e");
      return false;
    }
  }

  Future<bool> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    try {
      final response = await dioWithAuth.post(
        "/Account/change-password",
        data: {"CurrentPassword": currentPassword, "NewPassword": newPassword},
      );

      return response.statusCode == 200;
    } on DioException catch (e) {
      print("Password change failed: ${e.message}");
      return false;
    }
  }

  // =================== GET TOKEN ===================
  Future<String?> getToken() async {
    return await storage.read(key: 'auth_token');
  }

  Future<bool> isTokenValid() async {
    final expiryStr = await storage.read(key: 'auth_token_expiry');
    if (expiryStr == null) return false;

    final expiry = DateTime.parse(expiryStr);
    return expiry.isAfter(DateTime.now());
  }

  Future<bool> submitITRequest(Map<String, dynamic> requestData) async {
    try {
      final response = await dioWithAuth.post(
        "/ITFactoryRequests",
        data: requestData,
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Error submitting request: $e");
      return false;
    }
  }

  Future<List<ITFactoryRequestDto>> fetchLostFoundItems(String type) async {
    try {
      final response = await dioWithAuth.get(
        "/ITFactoryRequests/requesttype/$type",
      );

      print("API raw response: ${response.data}");

      if (response.statusCode == 200) {
        if (response.data is List) {
          return (response.data as List)
              .map((item) => ITFactoryRequestDto.fromJson(item))
              .toList();
        } else if (response.data is Map &&
            response.data.containsKey(r'$values')) {
          final data = response.data[r'$values'] as List;
          return data
              .map((item) => ITFactoryRequestDto.fromJson(item))
              .toList();
        } else {
          print("Unexpected API response format: ${response.data}");
          return [];
        }
      } else {
        throw Exception("Failed with status: ${response.statusCode}");
      }
    } catch (e) {
      print("API error: $e");
      return [];
    }
  }

  Future<List<ITFactoryRequestDto>> fetchMyRequests() async {
    try {
      final response = await dioWithAuth.get("/ITFactoryRequests/my-requests");

      print("My Requests API Response: ${response.data}");

      if (response.statusCode == 200) {
        if (response.data is List) {
          return (response.data as List)
              .map((item) => ITFactoryRequestDto.fromJson(item))
              .toList();
        } else if (response.data is Map &&
            response.data.containsKey(r'$values')) {
          final data = response.data[r'$values'] as List;
          return data
              .map((item) => ITFactoryRequestDto.fromJson(item))
              .toList();
        } else {
          print("Unexpected format for my-requests: ${response.data}");
          return [];
        }
      } else {
        throw Exception(
          "Failed to fetch user requests: ${response.statusCode}",
        );
      }
    } catch (e) {
      print("Error fetching user requests: $e");
      return [];
    }
  }

  Future<bool> deleteRequestById(int id) async {
    try {
      final response = await dioWithAuth.delete('/ITFactoryRequests/$id');
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print("Delete error: $e");
      return false;
    }
  }

  Future<int> getDoctorCount() async {
    try {
      final response = await dioWithAuth.get("/Doctors/count");
      if (response.statusCode == 200) {
        return response.data as int;
      }
      throw Exception("Failed to get doctor count");
    } catch (e) {
      print("Error getting doctor count: $e");
      return 0;
    }
  }

  Future<int> getCourseCount() async {
    try {
      final response = await dioWithAuth.get("/Courses/count");
      if (response.statusCode == 200) {
        return response.data as int;
      }
      throw Exception("Failed to get course count");
    } catch (e) {
      print("Error getting course count: $e");
      return 0;
    }
  }

  Future<int> getUsersCount() async {
    try {
      final response = await dioWithAuth.get("/Account/users-count");
      if (response.statusCode == 200) {
        return response.data["userCount"] as int;
      }
      throw Exception("Failed to get user count");
    } catch (e) {
      print("Error getting user count: $e");
      return 0;
    }
  }

  Future<int> getITRequestsCount() async {
    try {
      final response = await dioWithAuth.get("/ITFactoryRequests/count");
      if (response.statusCode == 200) {
        return response.data as int;
      } else {
        throw Exception("Failed to get IT request count");
      }
    } catch (e) {
      print("Error getting IT request count: $e");
      return 0;
    }
  }

  Future<List<ITFactoryRequestDto>> fetchAllITFactoryRequests() async {
    try {
      final response = await dioWithAuth.get("/ITFactoryRequests");

      if (response.statusCode == 200) {
        // Handle nested format like {"$values": [...]}
        if (response.data is Map<String, dynamic> &&
            response.data.containsKey(r'$values')) {
          final List<dynamic> data = response.data[r'$values'];
          return data
              .map((json) => ITFactoryRequestDto.fromJson(json))
              .toList();
        }

        // Handle plain list of items
        if (response.data is List) {
          final List<dynamic> data = response.data;
          return data
              .map((json) => ITFactoryRequestDto.fromJson(json))
              .toList();
        }

        throw Exception("Unexpected response format");
      } else {
        throw Exception("Failed to load requests: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching requests: $e");
      throw Exception(
        "Something went wrong while fetching IT Factory requests.",
      );
    }
  }

  Future<bool> updateRequestStatus(
    int id,
    String newStatus, {
    String? adminNotes,
  }) async {
    try {
      final response = await dioWithAuth.put(
        "/ITFactoryRequests/update-status/$id",
        data: {"status": newStatus, "adminNotes": adminNotes},
      );

      return response.statusCode == 204;
    } catch (e) {
      print("Error updating request status: $e");
      return false;
    }
  }

  Future<bool> deleteAllRejectedRequests() async {
    try {
      final response = await dioWithAuth.delete(
        '/ITFactoryRequests/delete-rejected',
      );

      if (response.statusCode == 200) {
        print("Deleted successfully: ${response.data}");
        return true;
      } else {
        print("Failed to delete: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      print("Error deleting rejected requests: $e");
      return false;
    }
  }

  Future<List<UserWithRole>> getAllUsers() async {
    try {
      final response = await dioWithAuth.get("/Account/all-users");

      if (response.statusCode == 200) {
        // Handle {"$values": [...]}
        if (response.data is Map<String, dynamic> &&
            response.data.containsKey(r'$values')) {
          final List<dynamic> data = response.data[r'$values'];

          return data.map((json) => UserWithRole.fromJson(json)).toList();
        }

        // Handle plain list case
        if (response.data is List) {
          final List<dynamic> data = response.data;
          return data.map((json) => UserWithRole.fromJson(json)).toList();
        }

        throw Exception("Unexpected response format");
      } else {
        throw Exception("Failed to load users: ${response.statusMessage}");
      }
    } catch (e) {
      print("Error fetching users: $e");
      rethrow;
    }
  }

  Future<String> adminChangeUserPassword(AdminChangePasswordModel model) async {
    try {
      final response = await dioWithAuth.post(
        "/Account/admin-change-password",
        data: model.toJson(),
      );

      if (response.statusCode == 200) {
        return "Password changed successfully";
      } else {
        return "Failed to change password: ${response.statusMessage}";
      }
    } on DioException catch (e) {
      print("Password change error: $e");
      return "Error: ${e.message}";
    }
  }

  Future<bool> promoteUserToAdmin(PromoteUserModel model) async {
    try {
      final response = await dioWithAuth.post(
        "/Account/promote-to-admin",
        data: model.toJson(),
      );

      if (response.statusCode == 200) {
        print("User promoted successfully");
        return true;
      } else {
        print("Failed to promote user: ${response.statusMessage}");
        return false;
      }
    } catch (e) {
      print("Error promoting user: $e");
      return false;
    }
  }
}
