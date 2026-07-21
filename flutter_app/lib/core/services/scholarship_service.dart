import 'package:dio/dio.dart';
import 'api_client.dart';

class ScholarshipService {
  final Dio _dio = ApiClient.instance.dio;

  /// List active scholarships. Optionally filter by [type] or search [query].
  Future<List<Map<String, dynamic>>> getScholarships({
    String? type,
    String? query,
    bool featuredOnly = false,
  }) async {
    try {
      final params = <String, dynamic>{};
      if (type != null && type.isNotEmpty && type.toLowerCase() != 'all') {
        params['type'] = type.toLowerCase();
      }
      if (query != null && query.isNotEmpty) {
        params['search'] = query;
      }
      if (featuredOnly) {
        params['featured'] = 'true';
      }

      final response = await _dio.get(
        '/scholarships/scholarships/',
        queryParameters: params,
      );
      final data = response.data;
      if (data is List) return List<Map<String, dynamic>>.from(data);
      if (data is Map && data['results'] != null) {
        return List<Map<String, dynamic>>.from(data['results']);
      }
      return [];
    } catch (e) {
      // Return empty list on error — UI shows empty state
      return [];
    }
  }

  /// Fetch a single scholarship by its ID.
  Future<Map<String, dynamic>?> getScholarshipDetails(int scholarshipId) async {
    try {
      final response =
          await _dio.get('/scholarships/scholarships/$scholarshipId/');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Fetch latest scholarship news.
  Future<List<Map<String, dynamic>>> getScholarshipNews() async {
    try {
      final response = await _dio.get('/scholarships/scholarships/news/');
      final data = response.data;
      if (data is List) return List<Map<String, dynamic>>.from(data);
      if (data is Map && data['results'] != null) {
        return List<Map<String, dynamic>>.from(data['results']);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Submit or update a scholarship application for the currently logged-in student.
  Future<bool> applyForScholarship(int scholarshipId) async {
    try {
      await _dio.post(
        '/scholarships/applications/',
        data: {'scholarship': scholarshipId},
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Fetch the current user's scholarship applications.
  Future<List<Map<String, dynamic>>> getMyApplications() async {
    try {
      final response = await _dio.get('/scholarships/applications/mine/');
      final data = response.data;
      if (data is List) return List<Map<String, dynamic>>.from(data);
      if (data is Map && data['results'] != null) {
        return List<Map<String, dynamic>>.from(data['results']);
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}
