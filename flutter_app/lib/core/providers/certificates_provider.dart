import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/certificate_model.dart';
import '../services/api_client.dart';
import 'package:dio/dio.dart';

class CertificatesState {
  final bool isLoading;
  final String? error;
  final List<StudentAchievement> achievements;
  final List<Certificate> certificates;

  const CertificatesState({
    this.isLoading = false,
    this.error,
    this.achievements = const [],
    this.certificates = const [],
  });

  CertificatesState copyWith({
    bool? isLoading,
    String? error,
    List<StudentAchievement>? achievements,
    List<Certificate>? certificates,
  }) {
    return CertificatesState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      achievements: achievements ?? this.achievements,
      certificates: certificates ?? this.certificates,
    );
  }
}

class CertificatesNotifier extends StateNotifier<CertificatesState> {
  CertificatesNotifier() : super(const CertificatesState());

  Future<void> fetchCertificatesAndAchievements() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await ApiClient.instance.dio.get('/ranking/certificates-achievements/');
      
      final data = response.data;
      final achievementsData = data['achievements'] as List;
      final certificatesData = data['certificates'] as List;
      
      final achievements = achievementsData.map((e) => StudentAchievement.fromJson(e)).toList();
      final certificates = certificatesData.map((e) => Certificate.fromJson(e)).toList();

      state = state.copyWith(
        isLoading: false,
        achievements: achievements,
        certificates: certificates,
      );
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?['message'] ?? e.message,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final certificatesProvider = StateNotifierProvider<CertificatesNotifier, CertificatesState>(
  (ref) => CertificatesNotifier()..fetchCertificatesAndAchievements(),
);
