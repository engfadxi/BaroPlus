/// Represents the authenticated user returned by login / register.
class UserModel {
  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String fullName;
  final String role;
  final String? phoneNumber;
  final bool isVerified;
  final String createdAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.role,
    this.phoneNumber,
    required this.isVerified,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Backend may return either the new split fields OR the legacy single `name` field.
    final String rawFirstName = json['first_name'] as String? ?? '';
    final String rawLastName = json['last_name'] as String? ?? '';
    final String rawFullName = json['full_name'] as String? ?? '';
    final String rawName = json['name'] as String? ?? '';

    // Derive the best possible values from whatever the backend returns.
    final String firstName = rawFirstName.isNotEmpty
        ? rawFirstName
        : (rawName.split(' ').first);

    final String lastName = rawLastName.isNotEmpty
        ? rawLastName
        : (rawName.contains(' ') ? rawName.split(' ').sublist(1).join(' ') : '');

    final String fullName = rawFullName.isNotEmpty
        ? rawFullName
        : (rawName.isNotEmpty ? rawName : (json['email'] as String? ?? ''));

    return UserModel(
      id: json['id'] as int? ?? 0,
      email: json['email'] as String? ?? '',
      firstName: firstName,
      lastName: lastName,
      fullName: fullName,
      role: json['role'] as String? ?? 'student',
      phoneNumber: json['phone_number'] as String?,
      isVerified: json['is_verified'] as bool? ?? false,
      createdAt: json['created_at'] as String? ?? json['date_joined'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'first_name': firstName,
        'last_name': lastName,
        'full_name': fullName,
        'role': role,
        'phone_number': phoneNumber,
        'is_verified': isVerified,
        'created_at': createdAt,
      };
}

/// JWT token pair returned by the backend.
class TokenPair {
  final String access;
  final String refresh;

  const TokenPair({required this.access, required this.refresh});

  factory TokenPair.fromJson(Map<String, dynamic> json) => TokenPair(
        access: json['access'] as String,
        refresh: json['refresh'] as String,
      );
}

/// Top-level response from /auth/login/ and /auth/register/
class AuthResponse {
  final String message;
  final UserModel user;
  final TokenPair tokens;

  const AuthResponse({
    required this.message,
    required this.user,
    required this.tokens,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
        message: json['message'] as String? ?? '',
        user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
        tokens: TokenPair.fromJson(json['tokens'] as Map<String, dynamic>),
      );
}

/// Extended user profile returned by /auth/profile/
class UserProfile {
  final UserModel user;
  final String? firstName;
  final String? lastName;
  final String? bio;
  final String? city;
  final String? region;
  final String? country;
  final String? gender;
  final int totalExamsTaken;
  final double totalStudyHours;
  final bool notificationsEnabled;

  const UserProfile({
    required this.user,
    this.firstName,
    this.lastName,
    this.bio,
    this.city,
    this.region,
    this.country,
    this.gender,
    required this.totalExamsTaken,
    required this.totalStudyHours,
    required this.notificationsEnabled,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    // Profile endpoint may return flat user data or nested under 'user' key
    final userJson = json['user'] as Map<String, dynamic>? ?? json;
    return UserProfile(
      user: UserModel.fromJson(userJson),
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      bio: json['bio'] as String?,
      city: json['city'] as String?,
      region: json['region'] as String?,
      country: json['country'] as String?,
      gender: json['gender'] as String?,
      totalExamsTaken: json['total_exams_taken'] as int? ?? 0,
      totalStudyHours:
          double.tryParse(json['total_study_hours']?.toString() ?? '0') ?? 0.0,
      notificationsEnabled: json['notifications_enabled'] as bool? ?? true,
    );
  }

  String get displayName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    return user.fullName;
  }
}
