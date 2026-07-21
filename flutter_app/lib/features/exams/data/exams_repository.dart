import 'package:dio/dio.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/api_client.dart';
import '../models/exam_models.dart';

class ExamsRepository {
  final Dio _dio = ApiClient.instance.dio;

  Future<ExamStats> getPastExamsStats() async {
    final response = await _dio.get('${AppConfig.baseUrl}/exams/past-exams/stats/');
    return ExamStats.fromJson(response.data);
  }

  Future<List<ExamYear>> getAvailableYears() async {
    final response = await _dio.get('${AppConfig.baseUrl}/exams/past-exams/years/');
    Iterable l = response.data;
    return List<ExamYear>.from(l.map((model) => ExamYear.fromJson(model)));
  }

  Future<List<Exam>> getPastExams({int? year}) async {
    String url = '${AppConfig.baseUrl}/exams/past-exams/';
    if (year != null) {
      url += '?year=$year';
    }
    final response = await _dio.get(url);
    
    // Handle Django REST Framework pagination
    final responseData = response.data;
    Iterable l = (responseData is Map && responseData.containsKey('results')) 
        ? responseData['results'] 
        : responseData;
        
    return List<Exam>.from(l.map((model) => Exam.fromJson(model)));
  }

  Future<ExamAttempt?> getActiveAttempt() async {
    try {
      final response = await _dio.get('${AppConfig.baseUrl}/exams/attempts/active/');
      final data = response.data;
      if (data == null || data == '' || data is! Map) return null;
      return ExamAttempt.fromJson(data as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<List<ExamAttempt>> getRecentAttempts() async {
    try {
      final response = await _dio.get('${AppConfig.baseUrl}/exams/attempts/recent/');
      final responseData = response.data;
      Iterable l = (responseData is Map && responseData.containsKey('results'))
          ? responseData['results']
          : (responseData is List ? responseData : []);
      return l
          .where((model) => model != null && model is Map)
          .map((model) => ExamAttempt.fromJson(model as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<SmartExamMetadata> getSmartExamMetadata() async {
    final response = await _dio.get('${AppConfig.baseUrl}/exams/smart-exams/metadata/');
    return SmartExamMetadata.fromJson(response.data);
  }

  Future<Exam> generateSmartExam({
    required int subjectId,
    required int questionCount,
    required String difficulty,
    required List<String> topics,
    required int duration,
  }) async {
    final response = await _dio.post(
      '${AppConfig.baseUrl}/exams/smart-exams/generate/',
      data: {
        'subject_id': subjectId,
        'question_count': questionCount,
        'difficulty': difficulty,
        'topics': topics,
        'duration': duration,
      },
    );
    return Exam.fromJson(response.data);
  }
}

