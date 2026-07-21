import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/exams_repository.dart';
import '../models/exam_models.dart';

final examsProvider = ChangeNotifierProvider<ExamsProvider>((ref) {
  return ExamsProvider();
});

class ExamsProvider with ChangeNotifier {
  final ExamsRepository _repository = ExamsRepository();

  bool _isLoadingStats = false;
  bool _isLoadingYears = false;
  bool _isLoadingExams = false;
  bool _isLoadingRecent = false;
  bool _isLoadingActive = false;
  bool _isLoadingSmartMeta = false;
  bool _isGeneratingExam = false;

  String? _error;
  String? _smartError;

  ExamStats? _stats;
  List<ExamYear> _years = [];
  List<Exam> _exams = [];
  List<ExamAttempt> _recentAttempts = [];
  ExamAttempt? _activeAttempt;
  SmartExamMetadata? _smartMetadata;
  int? _selectedYear;

  // Getters
  bool get isLoadingStats => _isLoadingStats;
  bool get isLoadingYears => _isLoadingYears;
  bool get isLoadingExams => _isLoadingExams;
  bool get isLoadingRecent => _isLoadingRecent;
  bool get isLoadingActive => _isLoadingActive;
  bool get isLoadingSmartMeta => _isLoadingSmartMeta;
  bool get isGeneratingExam => _isGeneratingExam;

  bool get isLoading => _isLoadingStats || _isLoadingYears || _isLoadingExams || _isLoadingRecent || _isLoadingActive;

  String? get error => _error;
  String? get smartError => _smartError;
  ExamStats? get stats => _stats;
  List<ExamYear> get years => _years;
  List<Exam> get exams => _exams;
  List<ExamAttempt> get recentAttempts => _recentAttempts;
  ExamAttempt? get activeAttempt => _activeAttempt;
  SmartExamMetadata? get smartMetadata => _smartMetadata;
  int? get selectedYear => _selectedYear;

  void selectYear(int? year) {
    _selectedYear = year;
    notifyListeners();
    fetchExams();
  }

  String _formatError(dynamic e) {
    final msg = e.toString();
    if (msg.contains('401')) {
      return 'Session expired. Please log in again.';
    }
    return msg;
  }

  Future<void> fetchAllData() async {
    _error = null;
    notifyListeners();

    await Future.wait([
      fetchStats(),
      fetchYears(),
      fetchActiveAttempt(),
      fetchRecentAttempts(),
    ]);

    await fetchExams();
  }

  Future<void> fetchStats() async {
    _isLoadingStats = true;
    notifyListeners();
    try {
      _stats = await _repository.getPastExamsStats();
      _error = null;
    } catch (e) {
      _error = _formatError(e);
    } finally {
      _isLoadingStats = false;
      notifyListeners();
    }
  }

  Future<void> fetchYears() async {
    _isLoadingYears = true;
    notifyListeners();
    try {
      _years = await _repository.getAvailableYears();
      if (_years.isNotEmpty && _selectedYear == null) {
        _selectedYear = _years.first.year;
      }
      _error = null;
    } catch (e) {
      _error = _formatError(e);
    } finally {
      _isLoadingYears = false;
      notifyListeners();
    }
  }

  Future<void> fetchExams() async {
    _isLoadingExams = true;
    notifyListeners();
    try {
      _exams = await _repository.getPastExams(year: _selectedYear);
      _error = null;
    } catch (e) {
      _error = _formatError(e);
    } finally {
      _isLoadingExams = false;
      notifyListeners();
    }
  }

  Future<void> fetchActiveAttempt() async {
    _isLoadingActive = true;
    notifyListeners();
    try {
      _activeAttempt = await _repository.getActiveAttempt();
      _error = null;
    } catch (e) {
      _error = _formatError(e);
    } finally {
      _isLoadingActive = false;
      notifyListeners();
    }
  }

  Future<void> fetchRecentAttempts() async {
    _isLoadingRecent = true;
    notifyListeners();
    try {
      _recentAttempts = await _repository.getRecentAttempts();
      _error = null;
    } catch (e) {
      _error = _formatError(e);
    } finally {
      _isLoadingRecent = false;
      notifyListeners();
    }
  }

  Future<void> fetchSmartExamMetadata() async {
    _isLoadingSmartMeta = true;
    _smartError = null;
    notifyListeners();
    try {
      _smartMetadata = await _repository.getSmartExamMetadata();
    } catch (e) {
      _smartError = _formatError(e);
    } finally {
      _isLoadingSmartMeta = false;
      notifyListeners();
    }
  }

  /// Returns the generated Exam on success, or null on failure.
  Future<Exam?> generateSmartExam({
    required int subjectId,
    required int questionCount,
    required String difficulty,
    required List<String> topics,
    required int duration,
  }) async {
    _isGeneratingExam = true;
    _smartError = null;
    notifyListeners();
    try {
      final exam = await _repository.generateSmartExam(
        subjectId: subjectId,
        questionCount: questionCount,
        difficulty: difficulty,
        topics: topics,
        duration: duration,
      );
      return exam;
    } catch (e) {
      _smartError = _formatError(e);
      return null;
    } finally {
      _isGeneratingExam = false;
      notifyListeners();
    }
  }
}

