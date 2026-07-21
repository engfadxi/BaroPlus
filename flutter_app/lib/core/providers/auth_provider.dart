import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

// ─── Service Provider ──────────────────────────────────────────────────────────
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

// ─── Auth State ───────────────────────────────────────────────────────────────

enum AuthStatus { initial, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;
  final bool isLoading;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
    this.isLoading = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? errorMessage,
    bool? isLoading,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// ─── Auth Notifier ─────────────────────────────────────────────────────────────
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _service;

  AuthNotifier(this._service) : super(const AuthState()) {
    _initialize();
  }

  /// On startup, reload user from the API if a token is stored.
  Future<void> _initialize() async {
    try {
      final profile = await _service.getProfile();
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: profile.user,
        isLoading: false,
      );
    } catch (_) {
      // No valid token — stay unauthenticated
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  /// Login with email and password.
  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _service.login(email: email, password: password);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: response.user,
        isLoading: false,
        clearError: true,
      );
      return true;
    } on DioException catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: _extractError(e),
        isLoading: false,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: 'Something went wrong. Please try again.',
        isLoading: false,
      );
      return false;
    }
  }

  /// Register a new student account.
  Future<bool> register({
    required String email,
    required String password,
    required String passwordConfirm,
    required String firstName,
    required String lastName,
    String? phoneNumber,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _service.register(
        email: email,
        password: password,
        passwordConfirm: passwordConfirm,
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
      );
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: response.user,
        isLoading: false,
        clearError: true,
      );
      return true;
    } on DioException catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: _extractError(e),
        isLoading: false,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: 'Something went wrong. Please try again.',
        isLoading: false,
      );
      return false;
    }
  }

  /// Logout and clear local session.
  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    await _service.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Change password for the currently authenticated user.
  /// Returns null on success or an error message string on failure.
  Future<String?> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      await _service.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
      return null; // success
    } on DioException catch (e) {
      return _extractError(e);
    } catch (_) {
      return 'Something went wrong. Please try again.';
    }
  }

  /// Change email for the currently authenticated user.
  /// Returns null on success or an error message string on failure.
  Future<String?> changeEmail({
    required String newEmail,
    required String password,
  }) async {
    try {
      final updatedUser = await _service.changeEmail(
        newEmail: newEmail,
        password: password,
      );
      // Update local state with the new user email
      state = state.copyWith(user: updatedUser);
      return null; // success
    } on DioException catch (e) {
      return _extractError(e);
    } catch (_) {
      return 'Something went wrong. Please try again.';
    }
  }

  String _extractError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      // DRF returns {'non_field_errors': [...]} or {'email': [...]} etc.
      for (final key in ['non_field_errors', 'detail', 'old_password',
                         'new_password', 'password', 'new_email', 'email']) {
        final val = data[key];
        if (val is List && val.isNotEmpty) return val.first.toString();
        if (val is String && val.isNotEmpty) return val;
      }
      // Fall back to first field with content
      for (final val in data.values) {
        if (val is List && val.isNotEmpty) return val.first.toString();
        if (val is String && val.isNotEmpty) return val;
      }
    }
    if (e.response?.statusCode == 401) return 'Invalid email or password.';
    if (e.response?.statusCode == 400) return 'Invalid input. Please check your details.';
    return e.message ?? 'Something went wrong. Please try again.';
  }
}

// ─── Global Auth Provider ──────────────────────────────────────────────────────
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final service = ref.read(authServiceProvider);
  return AuthNotifier(service);
});
