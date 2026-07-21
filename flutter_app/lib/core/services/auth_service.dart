import 'package:dio/dio.dart';
import 'api_client.dart';
import 'token_storage.dart';
import '../models/user_model.dart';
import '../models/dashboard_model.dart';
import '../models/leaderboard_model.dart';

/// All API calls related to authentication and the user dashboard.
class AuthService {
  final Dio _dio = ApiClient.instance.dio;

  // ── Register ─────────────────────────────────────────────────────────────────
  Future<AuthResponse> register({
    required String email,
    required String password,
    required String passwordConfirm,
    required String firstName,
    required String lastName,
    String? phoneNumber,
  }) async {
    final response = await _dio.post('/auth/register/', data: {
      'email': email,
      'password': password,
      'password_confirm': passwordConfirm,
      'first_name': firstName,
      'last_name': lastName,
      if (phoneNumber != null && phoneNumber.isNotEmpty)
        'phone_number': phoneNumber,
    });
    final auth = AuthResponse.fromJson(response.data);
    await _persistSession(auth);
    return auth;
  }

  // ── Login ────────────────────────────────────────────────────────────────────
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post('/auth/login/', data: {
      'email': email,
      'password': password,
    });
    final auth = AuthResponse.fromJson(response.data);
    await _persistSession(auth);
    return auth;
  }

  // ── Logout ───────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    try {
      final refresh = await TokenStorage.getRefreshToken();
      await _dio.post('/auth/logout/', data: {'refresh': refresh});
    } catch (_) {
      // Server-side blacklist is best-effort
    } finally {
      await TokenStorage.clearAll();
    }
  }

  // ── Profile ──────────────────────────────────────────────────────────────────
  Future<UserProfile> getProfile() async {
    final response = await _dio.get('/auth/profile/');
    return UserProfile.fromJson(response.data);
  }

  Future<UserProfile> updateProfile(Map<String, dynamic> fields) async {
    final response = await _dio.patch('/auth/profile/', data: fields);
    return UserProfile.fromJson(response.data);
  }

  // ── Dashboard ────────────────────────────────────────────────────────────────
  Future<DashboardData> getDashboard() async {
    final response = await _dio.get('/auth/dashboard/');
    return DashboardData.fromJson(response.data);
  }

  // ── Change Password ───────────────────────────────────────────────────────────
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await _dio.post('/auth/change-password/', data: {
      'old_password': oldPassword,
      'new_password': newPassword,
    });
  }

  // ── Change Email ──────────────────────────────────────────────────────────────
  Future<UserModel> changeEmail({
    required String newEmail,
    required String password,
  }) async {
    final response = await _dio.post('/auth/change-email/', data: {
      'new_email': newEmail,
      'password': password,
    });
    // Backend returns { detail, user }
    final userJson = response.data['user'] as Map<String, dynamic>?;
    if (userJson != null) {
      return UserModel.fromJson(userJson);
    }
    throw Exception('Invalid response from server');
  }

  // ── Leaderboard ───────────────────────────────────────────────────────────────
  Future<LeaderboardResponse> getLeaderboard() async {
    final response = await _dio.get('/ranking/leaderboard/');
    return LeaderboardResponse.fromJson(response.data);
  }

  // ── Internal ──────────────────────────────────────────────────────────────────
  Future<void> _persistSession(AuthResponse auth) async {
    await TokenStorage.saveTokens(
      access: auth.tokens.access,
      refresh: auth.tokens.refresh,
    );
    await TokenStorage.saveUserInfo(
      email: auth.user.email,
      fullName: auth.user.fullName,
    );
  }
}
