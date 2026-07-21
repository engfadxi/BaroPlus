import 'package:dio/dio.dart';
import '../../../core/services/api_client.dart';

class RevisionRepository {
  final Dio _dio = ApiClient.instance.dio;

  // ── Subjects & Topics (from revisions app) ──────────────────────────────────

  Future<List<Map<String, dynamic>>> getSubjects() async {
    try {
      final response = await _dio.get('/revisions/subjects/');
      if (response.data is Map && response.data.containsKey('results')) {
        return List<Map<String, dynamic>>.from(response.data['results']);
      }
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      print('Error fetching subjects: $e');
      // Fallback to academics subjects if revisions subjects not available
      try {
        final fallback = await _dio.get('/academics/subjects/');
        if (fallback.data is Map && fallback.data.containsKey('results')) {
          return List<Map<String, dynamic>>.from(fallback.data['results']);
        }
        return List<Map<String, dynamic>>.from(fallback.data);
      } catch (_) {
        return [];
      }
    }
  }

  // ── Revision Questions ──────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getQuestions(int topicId) async {
    try {
      final response = await _dio.get('/revisions/questions/', queryParameters: {
        'topic_id': topicId,
      });
      if (response.data is Map && response.data.containsKey('results')) {
        return List<Map<String, dynamic>>.from(response.data['results']);
      }
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      print('Error fetching revision questions: $e');
      // Fallback to exams questions
      try {
        final fallback = await _dio.get('/exams/questions/', queryParameters: {
          'topic_id': topicId,
        });
        if (fallback.data is Map && fallback.data.containsKey('results')) {
          return List<Map<String, dynamic>>.from(fallback.data['results']);
        }
        return List<Map<String, dynamic>>.from(fallback.data);
      } catch (_) {
        return [];
      }
    }
  }

  // ── Revision Materials ──────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getMaterials({int? topicId, int? subjectId}) async {
    try {
      final params = <String, dynamic>{};
      if (topicId != null) params['topic_id'] = topicId;
      if (subjectId != null) params['subject_id'] = subjectId;
      final response = await _dio.get('/revisions/materials/', queryParameters: params);
      if (response.data is Map && response.data.containsKey('results')) {
        return List<Map<String, dynamic>>.from(response.data['results']);
      }
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      print('Error fetching materials: $e');
      return [];
    }
  }

  // ── Revision Sessions ───────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getSessions() async {
    try {
      final response = await _dio.get('/revisions/sessions/');
      if (response.data is Map && response.data.containsKey('results')) {
        return List<Map<String, dynamic>>.from(response.data['results']);
      }
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      print('Error fetching sessions: $e');
      return [];
    }
  }

  /// Creates a new session and returns the session_id from the backend
  Future<int?> createSession({
    required int topicId,
    required String startTime,
    required int totalQuestions,
  }) async {
    try {
      final response = await _dio.post('/revisions/sessions/', data: {
        'topic': topicId,
        'start_time': startTime,
        'total_questions': totalQuestions,
        'score': 0,
        'completed': false,
      });
      return response.data['session_id'];
    } catch (e) {
      print('Error creating session: $e');
      return null;
    }
  }

  /// Updates a session when completed
  Future<void> completeSession({
    required int sessionId,
    required int score,
    required String endTime,
  }) async {
    try {
      await _dio.patch('/revisions/sessions/$sessionId/', data: {
        'score': score,
        'end_time': endTime,
        'completed': true,
      });
    } catch (e) {
      print('Error completing session: $e');
    }
  }

  // ── Revision Answers ────────────────────────────────────────────────────────

  /// Submits a single answer. Backend auto-grades it.
  Future<void> submitAnswer({
    required int sessionId,
    required int questionId,
    required String selectedAnswer,
  }) async {
    try {
      await _dio.post('/revisions/answers/', data: {
        'session': sessionId,
        'question': questionId,
        'selected_answer': selectedAnswer,
      });
    } catch (e) {
      print('Error submitting answer: $e');
    }
  }

  // ── Revision Settings ───────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getRevisionSettings() async {
    try {
      final response = await _dio.get('/revisions/settings/');
      return response.data;
    } catch (e) {
      print('Error fetching revision settings: $e');
      return {};
    }
  }

  Future<void> updateRevisionSettings(Map<String, dynamic> data) async {
    try {
      await _dio.put('/revisions/settings/', data: data);
    } catch (e) {
      print('Error updating revision settings: $e');
    }
  }
}
