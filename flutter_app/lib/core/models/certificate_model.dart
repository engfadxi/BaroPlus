class Achievement {
  final int id;
  final String name;
  final String code;
  final String description;
  final String achievementType;
  final String? icon;
  final String color;
  final int points;

  Achievement({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.achievementType,
    this.icon,
    required this.color,
    required this.points,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      description: json['description'] ?? '',
      achievementType: json['achievement_type'] ?? '',
      icon: json['icon'],
      color: json['color'] ?? '#FFD700',
      points: json['points'] ?? 0,
    );
  }
}

class StudentAchievement {
  final int id;
  final Achievement achievement;
  final String earnedAt;

  StudentAchievement({
    required this.id,
    required this.achievement,
    required this.earnedAt,
  });

  factory StudentAchievement.fromJson(Map<String, dynamic> json) {
    return StudentAchievement(
      id: json['id'],
      achievement: Achievement.fromJson(json['achievement']),
      earnedAt: json['earned_at'] ?? '',
    );
  }
}

class Certificate {
  final int id;
  final String title;
  final String issuer;
  final String dateIssued;
  final String? description;
  final String? credentialUrl;
  final String? fileUrl;
  final bool isInternal;

  Certificate({
    required this.id,
    required this.title,
    required this.issuer,
    required this.dateIssued,
    this.description,
    this.credentialUrl,
    this.fileUrl,
    required this.isInternal,
  });

  factory Certificate.fromJson(Map<String, dynamic> json) {
    return Certificate(
      id: json['id'],
      title: json['title'],
      issuer: json['issuer'],
      dateIssued: json['date_issued'],
      description: json['description'],
      credentialUrl: json['credential_url'],
      fileUrl: json['file'],
      isInternal: json['is_internal'] ?? true,
    );
  }
}
