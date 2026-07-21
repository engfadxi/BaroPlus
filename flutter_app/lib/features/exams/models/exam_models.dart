class Exam {
  final int id;
  final String title;
  final String description;
  final String examType;
  final int subjectId;
  final String subjectName;
  final int? year;
  final int durationMinutes;
  final double passPercentage;
  final int questionCount;
  final String? status;
  final int? attempts;
  final double? bestScore;

  Exam({
    required this.id,
    required this.title,
    required this.description,
    required this.examType,
    required this.subjectId,
    required this.subjectName,
    this.year,
    required this.durationMinutes,
    required this.passPercentage,
    required this.questionCount,
    this.status,
    this.attempts,
    this.bestScore,
  });

  factory Exam.fromJson(Map<String, dynamic> json) {
    return Exam(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      examType: json['exam_type'] ?? '',
      subjectId: json['subject'] ?? 0,
      subjectName: json['subject_name'] ?? '',
      year: json['year'],
      durationMinutes: json['duration_minutes'] ?? 0,
      passPercentage: double.tryParse(json['pass_percentage']?.toString() ?? '50') ?? 50.0,
      questionCount: json['question_count'] ?? 0,
      status: json['status'],
      attempts: json['attempts'],
      bestScore: json['best_score'] != null ? double.tryParse(json['best_score'].toString()) : null,
    );
  }
}

class ExamAttempt {
  final int id;
  final int examId;
  final String examTitle;
  final String subjectName;
  final int? examYear;
  final int attemptNumber;
  final DateTime startTime;
  final DateTime? endTime;
  final String status;
  final double score;
  final int questionsCompleted;
  final int totalQuestions;

  ExamAttempt({
    required this.id,
    required this.examId,
    required this.examTitle,
    required this.subjectName,
    this.examYear,
    required this.attemptNumber,
    required this.startTime,
    this.endTime,
    required this.status,
    required this.score,
    required this.questionsCompleted,
    required this.totalQuestions,
  });

  factory ExamAttempt.fromJson(Map<String, dynamic> json) {
    return ExamAttempt(
      id: json['id'],
      examId: json['exam'],
      examTitle: json['exam_title'] ?? '',
      subjectName: json['subject_name'] ?? '',
      examYear: json['exam_year'],
      attemptNumber: json['attempt_number'] ?? 1,
      startTime: DateTime.parse(json['start_time']),
      endTime: json['end_time'] != null ? DateTime.parse(json['end_time']) : null,
      status: json['status'] ?? 'in_progress',
      score: double.tryParse(json['score']?.toString() ?? '0') ?? 0.0,
      questionsCompleted: json['questions_completed'] ?? 0,
      totalQuestions: json['total_questions'] ?? 0,
    );
  }
}

class ExamStats {
  final int totalExams;
  final int done;
  final double averageScore;
  final double passRate;
  final String strongSubjectName;
  final int strongSubjectScore;
  final String weakSubjectName;
  final int weakSubjectScore;

  ExamStats({
    required this.totalExams,
    required this.done,
    required this.averageScore,
    required this.passRate,
    required this.strongSubjectName,
    required this.strongSubjectScore,
    required this.weakSubjectName,
    required this.weakSubjectScore,
  });

  factory ExamStats.fromJson(Map<String, dynamic> json) {
    return ExamStats(
      totalExams: json['total_exams'] ?? 0,
      done: json['done'] ?? 0,
      averageScore: double.tryParse(json['average_score']?.toString() ?? '0') ?? 0.0,
      passRate: double.tryParse(json['pass_rate']?.toString() ?? '0') ?? 0.0,
      strongSubjectName: json['strong_subject']?['name'] ?? 'N/A',
      strongSubjectScore: json['strong_subject']?['score'] ?? 0,
      weakSubjectName: json['weak_subject']?['name'] ?? 'N/A',
      weakSubjectScore: json['weak_subject']?['score'] ?? 0,
    );
  }
}

class ExamYear {
  final int year;
  final int count;

  ExamYear({required this.year, required this.count});

  factory ExamYear.fromJson(Map<String, dynamic> json) {
    return ExamYear(
      year: json['year'],
      count: json['count'] ?? 0,
    );
  }
}

// ── Smart Exam Models ────────────────────────────────────────────────────────

class SmartExamSubject {
  final int id;
  final String name;

  SmartExamSubject({required this.id, required this.name});

  factory SmartExamSubject.fromJson(Map<String, dynamic> json) {
    return SmartExamSubject(id: json['id'], name: json['name'] ?? '');
  }
}

class SmartExamTopic {
  final String name;
  final int? mastery; // null = not attempted
  final String status; // MASTERED | NEEDS REVIEW | NOT ATTEMPTED

  SmartExamTopic({required this.name, this.mastery, required this.status});

  factory SmartExamTopic.fromJson(Map<String, dynamic> json) {
    return SmartExamTopic(
      name: json['name'] ?? '',
      mastery: json['mastery'],
      status: json['status'] ?? 'NOT ATTEMPTED',
    );
  }
}

class SmartExamMilestone {
  final String key;
  final String label;
  final bool earned;

  SmartExamMilestone({required this.key, required this.label, required this.earned});

  factory SmartExamMilestone.fromJson(Map<String, dynamic> json) {
    return SmartExamMilestone(
      key: json['key'] ?? '',
      label: json['label'] ?? '',
      earned: json['earned'] ?? false,
    );
  }
}

class SmartExamPeerEntry {
  final int rank;
  final String name;
  final double avgScore;
  final bool isMe;

  SmartExamPeerEntry({required this.rank, required this.name, required this.avgScore, required this.isMe});

  factory SmartExamPeerEntry.fromJson(Map<String, dynamic> json) {
    return SmartExamPeerEntry(
      rank: json['rank'] ?? 0,
      name: json['name'] ?? '',
      avgScore: double.tryParse(json['avg_score']?.toString() ?? '0') ?? 0.0,
      isMe: json['is_me'] ?? false,
    );
  }
}

class SmartExamMetadata {
  final List<SmartExamSubject> subjects;
  final List<SmartExamTopic> topics;
  final List<SmartExamMilestone> milestones;
  final List<SmartExamPeerEntry> peerRanking;
  final int yourTotal;
  final double yourAvg;
  final double yourBest;

  SmartExamMetadata({
    required this.subjects,
    required this.topics,
    required this.milestones,
    required this.peerRanking,
    required this.yourTotal,
    required this.yourAvg,
    required this.yourBest,
  });

  factory SmartExamMetadata.fromJson(Map<String, dynamic> json) {
    final stats = json['your_stats'] ?? {};
    return SmartExamMetadata(
      subjects: (json['subjects'] as List? ?? [])
          .map((e) => SmartExamSubject.fromJson(e))
          .toList(),
      topics: (json['topics'] as List? ?? [])
          .map((e) => SmartExamTopic.fromJson(e))
          .toList(),
      milestones: (json['milestones'] as List? ?? [])
          .map((e) => SmartExamMilestone.fromJson(e))
          .toList(),
      peerRanking: (json['peer_ranking'] as List? ?? [])
          .map((e) => SmartExamPeerEntry.fromJson(e))
          .toList(),
      yourTotal: stats['total'] ?? 0,
      yourAvg: double.tryParse(stats['avg']?.toString() ?? '0') ?? 0.0,
      yourBest: double.tryParse(stats['best']?.toString() ?? '0') ?? 0.0,
    );
  }
}

