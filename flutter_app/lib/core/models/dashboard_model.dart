/// Dashboard stats returned by /api/auth/dashboard/
class DashboardStats {
  final double totalXp;
  final String rankTier;
  final int totalExamsTaken;
  final int examsPassed;
  final double averageScore;
  final int achievementsCount;
  final double totalStudyHours;
  final int dailyStreak;

  const DashboardStats({
    required this.totalXp,
    required this.rankTier,
    required this.totalExamsTaken,
    required this.examsPassed,
    required this.averageScore,
    required this.achievementsCount,
    required this.totalStudyHours,
    required this.dailyStreak,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) => DashboardStats(
        totalXp: double.tryParse(json['total_xp']?.toString() ?? '0') ?? 0.0,
        rankTier: json['rank_tier'] as String? ?? 'Bronze I',
        totalExamsTaken: json['total_exams_taken'] as int? ?? 0,
        examsPassed: json['exams_passed'] as int? ?? 0,
        averageScore:
            double.tryParse(json['average_score']?.toString() ?? '0') ?? 0.0,
        achievementsCount: json['achievements_count'] as int? ?? 0,
        totalStudyHours:
            double.tryParse(json['total_study_hours']?.toString() ?? '0') ??
                0.0,
        dailyStreak: json['daily_streak'] as int? ?? 0,
      );

  String get formattedXp {
    if (totalXp >= 1000) {
      return '${(totalXp / 1000).toStringAsFixed(1)}k XP';
    }
    return '${totalXp.toInt()} XP';
  }
}

/// Ranking info embedded in the dashboard response.
class RankingInfo {
  final int? position;
  final String? rankType;
  final int positionChange;

  const RankingInfo({
    this.position,
    this.rankType,
    required this.positionChange,
  });

  factory RankingInfo.fromJson(Map<String, dynamic> json) => RankingInfo(
        position: json['position'] as int?,
        rankType: json['rank_type'] as String?,
        positionChange: json['position_change'] as int? ?? 0,
      );
}

/// Full dashboard payload.
class DashboardData {
  final Map<String, dynamic> user;
  final Map<String, dynamic>? profile;
  final DashboardStats stats;
  final RankingInfo? ranking;

  const DashboardData({
    required this.user,
    this.profile,
    required this.stats,
    this.ranking,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
        user: json['user'] as Map<String, dynamic>? ?? {},
        profile: json['profile'] as Map<String, dynamic>?,
        stats: DashboardStats.fromJson(
            json['stats'] as Map<String, dynamic>? ?? {}),
        ranking: json['ranking'] != null
            ? RankingInfo.fromJson(json['ranking'] as Map<String, dynamic>)
            : null,
      );

  String get userName {
    final first = user['first_name'] as String? ?? '';
    final last = user['last_name'] as String? ?? '';
    if (first.isNotEmpty) return first;
    return user['email'] as String? ?? 'Student';
  }
}
