import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/revision_repository.dart';
import 'revision_settings_provider.dart';

/// Holds results for a single completed revision session
class SessionResult {
  final String subject;
  final String topic;
  final int topicId;
  final int correctAnswers;
  final int totalQuestions;
  final int timeSpentSeconds;
  final List<SessionAnswer> answers;
  final DateTime completedAt;
  int? backendSessionId; // The session_id from the Django backend

  SessionResult({
    required this.subject,
    required this.topic,
    this.topicId = 0,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.timeSpentSeconds,
    required this.answers,
    required this.completedAt,
    this.backendSessionId,
  });

  double get accuracy =>
      totalQuestions > 0 ? correctAnswers / totalQuestions : 0.0;

  int get percentageScore => (accuracy * 100).round();

  int get xpEarned => (correctAnswers * 10) + (percentageScore >= 80 ? 50 : 0);

  String get formattedTime {
    final m = (timeSpentSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (timeSpentSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

class SessionAnswer {
  final String questionText;
  final String selectedAnswer;  // The text of the selected option
  final String correctAnswer;   // The text of the correct option
  final bool isCorrect;
  final int? questionId;        // The question_id from the backend
  final String? selectedLetter; // 'A', 'B', 'C', or 'D'

  const SessionAnswer({
    required this.questionText,
    required this.selectedAnswer,
    required this.correctAnswer,
    required this.isCorrect,
    this.questionId,
    this.selectedLetter,
  });
}

/// Notifier that holds the latest session result + history of all past sessions
class SessionHistoryNotifier extends StateNotifier<List<SessionResult>> {
  final RevisionRepository _repository;

  SessionHistoryNotifier(this._repository) : super([]) {
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    try {
      final data = await _repository.getSessions();
      final List<SessionResult> loaded = [];
      for (var s in data) {
        loaded.add(SessionResult(
          subject: s['subject_name'] as String? ?? s['topic_name'] as String? ?? '',
          topic: s['topic_name'] as String? ?? '',
          topicId: s['topic'] as int? ?? 0,
          correctAnswers: s['score'] as int? ?? 0,
          totalQuestions: s['total_questions'] as int? ?? 0,
          timeSpentSeconds: _computeTimeSpent(s),
          answers: [],
          completedAt: DateTime.tryParse(s['start_time'] as String? ?? '') ?? DateTime.now(),
          backendSessionId: s['session_id'] as int?,
        ));
      }
      state = loaded;
    } catch (e) {
      print('Could not load sessions from backend: $e');
    }
  }

  int _computeTimeSpent(Map<String, dynamic> s) {
    final startStr = s['start_time'] as String?;
    final endStr = s['end_time'] as String?;
    if (startStr != null && endStr != null) {
      final start = DateTime.tryParse(startStr);
      final end = DateTime.tryParse(endStr);
      if (start != null && end != null) {
        return end.difference(start).inSeconds;
      }
    }
    return 0;
  }

  /// Create a session on the backend BEFORE the user starts answering
  Future<int?> startSession({
    required int topicId,
    required int totalQuestions,
  }) async {
    try {
      final sessionId = await _repository.createSession(
        topicId: topicId,
        startTime: DateTime.now().toUtc().toIso8601String(),
        totalQuestions: totalQuestions,
      );
      return sessionId;
    } catch (e) {
      print('Error starting session: $e');
      return null;
    }
  }

  /// Submit an answer to the backend (auto-graded)
  Future<void> submitAnswer({
    required int sessionId,
    required int questionId,
    required String selectedLetter,
  }) async {
    try {
      await _repository.submitAnswer(
        sessionId: sessionId,
        questionId: questionId,
        selectedAnswer: selectedLetter,
      );
    } catch (e) {
      print('Error submitting answer: $e');
    }
  }

  /// Complete the session on the backend and add to local state
  Future<void> completeSession({
    required int sessionId,
    required int score,
    required SessionResult result,
  }) async {
    try {
      await _repository.completeSession(
        sessionId: sessionId,
        score: score,
        endTime: DateTime.now().toUtc().toIso8601String(),
      );
    } catch (e) {
      print('Error completing session: $e');
    }
    // Add to local state regardless
    state = [result, ...state];
  }

  /// Legacy method for backward compatibility
  void addSession(SessionResult result) {
    state = [result, ...state];
  }

  SessionResult? get latestSession => state.isNotEmpty ? state.first : null;

  Map<String, double> get subjectAccuracy {
    final Map<String, List<int>> data = {};
    for (final s in state) {
      data.putIfAbsent(s.subject, () => [0, 0]);
      data[s.subject]![0] += s.correctAnswers;
      data[s.subject]![1] += s.totalQuestions;
    }
    return data.map((k, v) => MapEntry(k, v[1] > 0 ? v[0] / v[1] * 100 : 0));
  }

  int get totalXp => state.fold(0, (sum, s) => sum + s.xpEarned);

  int get totalSessions => state.length;
}

final sessionHistoryProvider =
    StateNotifierProvider<SessionHistoryNotifier, List<SessionResult>>(
  (ref) => SessionHistoryNotifier(ref.watch(revisionRepositoryProvider)),
);
