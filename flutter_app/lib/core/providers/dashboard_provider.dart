import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../services/auth_service.dart';
import '../models/dashboard_model.dart';
import 'auth_provider.dart';

/// Async provider — fetches dashboard data from /api/auth/dashboard/
final dashboardProvider = FutureProvider<DashboardData>((ref) async {
  // Re-fetch when auth state changes (e.g. after login)
  ref.watch(authProvider);
  final service = ref.read(authServiceProvider);
  return service.getDashboard();
});
