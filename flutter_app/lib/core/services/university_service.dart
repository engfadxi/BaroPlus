import 'package:dio/dio.dart';
import 'dart:typed_data';
import 'api_client.dart';
import 'token_storage.dart';

class UniversityService {
  final Dio _dio = ApiClient.instance.dio;

  Future<List<Map<String, dynamic>>> getUniversities({String? search}) async {
    try {
      final params = <String, dynamic>{};
      if (search != null && search.isNotEmpty) {
        params['search'] = search;
      }
      final response = await _dio.get('/universities/universities/', queryParameters: params.isNotEmpty ? params : null);
      final data = response.data;
      if (data is List) return List<Map<String, dynamic>>.from(data);
      if (data is Map && data['results'] != null) return List<Map<String, dynamic>>.from(data['results']);
      return [];
    } catch (e) {
      throw Exception('Failed to load universities: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getPrograms(int universityId) async {
    try {
      final response = await _dio.get('/universities/programs/?university=$universityId');
      final data = response.data;
      if (data is List) return List<Map<String, dynamic>>.from(data);
      if (data is Map && data['results'] != null) return List<Map<String, dynamic>>.from(data['results']);
      return [];
    } catch (e) {
      throw Exception('Failed to load programs: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getAllPrograms() async {
    try {
      final response = await _dio.get('/universities/programs/');
      final data = response.data;
      if (data is List) return List<Map<String, dynamic>>.from(data);
      if (data is Map && data['results'] != null) return List<Map<String, dynamic>>.from(data['results']);
      return [];
    } catch (e) {
      throw Exception('Failed to load all programs: $e');
    }
  }

  Future<Map<String, dynamic>> getProgramDetails(int programId) async {
    try {
      final response = await _dio.get('/universities/programs/$programId/');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to load program details: $e');
    }
  }

  /// Look up a program by field_of_study name and return its ID for a specific university.
  Future<int?> getProgramIdByFieldOfStudy(String fieldOfStudy, int universityId) async {
    try {
      final response = await _dio.get('/universities/programs/?university=$universityId');
      final data = response.data;
      final list = data is List ? data : (data['results'] ?? []) as List;
      for (final p in list) {
        if ((p['field_of_study'] as String?)?.toLowerCase() == fieldOfStudy.toLowerCase()) {
          return p['id'] as int?;
        }
      }
      // fallback: return first program id
      if (list.isNotEmpty) return list[0]['id'] as int?;
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>> submitApplication(Map<String, dynamic> data) async {
    try {
      final token = await TokenStorage.getAccessToken();
      final response = await _dio.post(
        '/universities/applications/',
        data: data,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      final detail = e.response?.data?['detail'] ?? e.response?.data?.toString() ?? e.message;
      throw Exception('Submission failed: $detail');
    }
  }

  Future<Map<String, dynamic>> uploadDocument(
    int applicationId,
    String documentType,
    String title,
    String filename,
    Uint8List fileBytes,
  ) async {
    try {
      final token = await TokenStorage.getAccessToken();
      final formData = FormData.fromMap({
        'document_type': documentType,
        'title': title,
        'file': MultipartFile.fromBytes(fileBytes, filename: filename),
      });
      final response = await _dio.post(
        '/universities/applications/$applicationId/upload-document/',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      final detail = e.response?.data?['detail'] ?? e.response?.data?.toString() ?? e.message;
      throw Exception('Upload failed: $detail');
    }
  }
}
