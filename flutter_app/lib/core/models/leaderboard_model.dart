class LeaderboardEntry {
  final int userId;
  final String name;
  final String? school;
  final String? avatar;
  final double score;
  final int rank;

  const LeaderboardEntry({
    required this.userId,
    required this.name,
    this.school,
    this.avatar,
    required this.score,
    required this.rank,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      userId: json['user_id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Unknown',
      school: json['school'] as String?,
      avatar: json['avatar'] as String?,
      score: double.tryParse(json['score']?.toString() ?? '0') ?? 0.0,
      rank: json['rank'] as int? ?? 0,
    );
  }

  String get initials {
    if (name.trim().isEmpty) return '?';
    return name
        .trim()
        .split(' ')
        .map((w) => w.isNotEmpty ? w[0] : '')
        .take(2)
        .join()
        .toUpperCase();
  }
}

class LeaderboardResponse {
  final String scope;
  final List<LeaderboardEntry> leaderboard;
  final bool cached;

  const LeaderboardResponse({
    required this.scope,
    required this.leaderboard,
    required this.cached,
  });

  factory LeaderboardResponse.fromJson(Map<String, dynamic> json) {
    final list = json['leaderboard'] as List<dynamic>? ?? [];
    return LeaderboardResponse(
      scope: json['scope'] as String? ?? 'national',
      leaderboard: list.map((e) => LeaderboardEntry.fromJson(e as Map<String, dynamic>)).toList(),
      cached: json['cached'] as bool? ?? false,
    );
  }
}
