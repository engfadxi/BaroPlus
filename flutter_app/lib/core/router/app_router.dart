import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../screens/login_screen.dart';
import '../../screens/dashboard_screen.dart';
import '../../screens/exam_screen.dart';
import '../../screens/learn_screen.dart';
import '../../screens/revision_analytics_screen.dart';
import '../../screens/ai_recommendations_screen.dart';
import '../../screens/revision_results_screen.dart';
import '../../screens/revision_results_screen.dart';
import '../../screens/new_revision_screen.dart';
import '../../screens/subject_library_screen.dart';
import '../../screens/active_session_screen.dart';
import '../../screens/revision_settings_screen.dart';
import '../../screens/past_exams_screen.dart';
import '../../screens/exam_detail_screen.dart';
import '../../screens/exam_session_screen.dart';
import '../../screens/exam_result_screen.dart';
import '../../screens/exam_analytics_screen.dart';
import '../../screens/exam_history_screen.dart';
import '../../screens/performance_report_screen.dart';
import '../../screens/smart_exams_screen.dart';
import '../../screens/smart_exam_detail_screen.dart';
import '../../screens/smart_exam_session_screen.dart';
import '../../screens/smart_exam_result_screen.dart';
import '../../screens/smart_exam_review_screen.dart';
import '../../screens/smart_exam_history_screen.dart';
import '../../screens/future_screen.dart';
import '../../screens/study_plan_screen.dart';
import '../../screens/career_guidance_screen.dart';
import '../../screens/profile_screen.dart';
import '../../screens/edit_profile_screen.dart';
import '../../screens/pdf_select_subject_screen.dart';
import '../../screens/splash_screen.dart';
import '../../screens/welcome_screen.dart';
import '../../screens/signup_screen.dart';
import '../../screens/university_portal_screen.dart';
import '../../screens/discover_universities_screen.dart';
import '../../screens/saved_universities_screen.dart';
import '../../screens/top_matches_screen.dart';
import '../../screens/university_directory_screen.dart';
import '../../screens/university_detail_screen.dart';
import '../../screens/university_application_screen.dart';
import '../../screens/application_tracking_screen.dart';
import '../../screens/faculties_programs_screen.dart';
import '../../screens/program_detail_screen.dart';
import '../../screens/admission_requirements_screen.dart';
import '../../screens/cutoff_marks_screen.dart';
import '../../screens/scholarship_marketplace_screen.dart';
import '../../screens/scholarship_detail_screen.dart';
import '../../screens/leaderboard_screen.dart';
import '../../screens/certificates_screen.dart';
import '../services/token_storage.dart';
import '../providers/auth_provider.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/splash',
    redirect: (BuildContext context, GoRouterState state) async {
      final loc = state.matchedLocation;

      // Always allow splash to render — it handles navigation itself
      if (loc == '/splash') return null;

      final hasToken = await TokenStorage.hasValidToken();
      final isAuthPage = loc == '/login' || loc == '/welcome' || loc == '/signup';

      // If has a stored token and is on login or welcome page → send to dashboard
      if (hasToken && isAuthPage) return '/dashboard';

      // If no token and trying to access protected page → redirect to welcome
      if (!hasToken && !isAuthPage) return '/welcome';

      return null; // No redirect needed
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => '/splash',
      ),
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/exam',
        builder: (context, state) => const ExamScreen(),
      ),
      GoRoute(
        path: '/past-exams',
        builder: (context, state) => const PastExamsScreen(),
      ),
      GoRoute(
        path: '/exam-detail',
        redirect: (context, state) => state.extra == null ? '/past-exams' : null,
        builder: (context, state) {
          final exam = state.extra as dynamic;
          return ExamDetailScreen(exam: exam);
        },
      ),
      GoRoute(
        path: '/smart-exam-detail',
        redirect: (context, state) => state.extra == null ? '/smart-exams' : null,
        builder: (context, state) {
          final exam = state.extra as dynamic;
          return SmartExamDetailScreen(exam: exam);
        },
      ),
      GoRoute(
        path: '/smart-exam-session',
        redirect: (context, state) => state.extra == null ? '/smart-exams' : null,
        builder: (context, state) {
          final exam = state.extra as dynamic;
          return SmartExamSessionScreen(exam: exam);
        },
      ),
      GoRoute(
        path: '/exam-session',
        redirect: (context, state) => state.extra == null ? '/past-exams' : null,
        builder: (context, state) {
          final exam = state.extra as dynamic;
          return ExamSessionScreen(exam: exam);
        },
      ),
      GoRoute(
        path: '/smart-exam-result',
        builder: (context, state) {
          final extras = state.extra as Map<String, dynamic>? ?? {};
          return SmartExamResultScreen(
            exam: extras['exam'],
            score: extras['score'] ?? 0.0,
            correctCount: extras['correctCount'] ?? 0,
            totalQuestions: extras['totalQuestions'] ?? 0,
            elapsedSeconds: extras['elapsedSeconds'] ?? 0,
            answers: extras['answers'] ?? [],
            questions: extras['questions'] ?? [],
          );
        },
      ),
      GoRoute(
        path: '/exam-result',
        redirect: (context, state) => state.extra == null ? '/past-exams' : null,
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          return ExamResultScreen(
            exam: data['exam'],
            score: (data['score'] as num).toDouble(),
            correctCount: data['correct'] as int,
            totalQuestions: data['total'] as int,
            elapsedSeconds: data['elapsed_seconds'] as int,
            answers: List<Map<String, dynamic>>.from(data['answers'] as List),
            questions: List<Map<String, dynamic>>.from(data['questions'] as List),
          );
        },
      ),
      GoRoute(
        path: '/exam-analytics',
        builder: (context, state) => const ExamAnalyticsScreen(),
      ),
      GoRoute(
        path: '/exam-history',
        builder: (context, state) => const ExamHistoryScreen(),
      ),
      GoRoute(
        path: '/performance-report',
        builder: (context, state) => const PerformanceReportScreen(),
      ),
      GoRoute(
        path: '/smart-exams',
        builder: (context, state) => const SmartExamsScreen(),
      ),
      GoRoute(
        path: '/university-portal',
        builder: (context, state) => const UniversityPortalScreen(),
      ),
      GoRoute(
        path: '/discover-universities',
        builder: (context, state) => const DiscoverUniversitiesScreen(),
      ),
      GoRoute(
        path: '/faculties-programs',
        builder: (context, state) => const FacultiesProgramsScreen(),
      ),
      GoRoute(
        path: '/program-detail/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '1') ?? 1;
          return ProgramDetailScreen(programId: id);
        },
      ),
      GoRoute(
        path: '/admission-requirements/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '1') ?? 1;
          return AdmissionRequirementsScreen(programId: id);
        },
      ),
      GoRoute(
        path: '/cutoff-marks',
        builder: (context, state) => const CutoffMarksScreen(),
      ),
      GoRoute(
        path: '/saved-universities',
        builder: (context, state) => const SavedUniversitiesScreen(),
      ),
      GoRoute(
        path: '/top-matches',
        builder: (context, state) => const TopMatchesScreen(),
      ),
      GoRoute(
        path: '/university-directory',
        builder: (context, state) => const UniversityDirectoryScreen(),
      ),
      GoRoute(
        path: '/university-detail',
        builder: (context, state) {
          final uni = state.extra as Map<String, dynamic>? ?? {};
          return UniversityDetailScreen(university: uni);
        },
      ),
      GoRoute(
        path: '/university-application',
        builder: (context, state) {
          final uni = state.extra as Map<String, dynamic>? ?? {};
          return UniversityApplicationScreen(university: uni);
        },
      ),
      GoRoute(
        path: '/application-tracking',
        builder: (context, state) => const ApplicationTrackingScreen(),
      ),
      GoRoute(
        path: '/learn',
        builder: (context, state) => const LearnScreen(),
      ),
      GoRoute(
        path: '/subject-library',
        builder: (context, state) {
          final params = state.uri.queryParameters;
          final subjectId = int.tryParse(params['subject_id'] ?? '0') ?? 0;
          final subjectName = params['subject_name'] ?? 'Library';
          return SubjectLibraryScreen(subjectId: subjectId, subjectName: subjectName);
        },
      ),
      GoRoute(
        path: '/revision-analytics',
        builder: (context, state) => const RevisionAnalyticsScreen(),
      ),
      GoRoute(
        path: '/ai-recommendations',
        builder: (context, state) => const AiRecommendationsScreen(),
      ),
      GoRoute(
        path: '/revision-settings',
        builder: (context, state) => const RevisionSettingsScreen(),
      ),
      GoRoute(
        path: '/revision-results',
        builder: (context, state) => const RevisionResultsScreen(),
      ),
      GoRoute(
        path: '/new-revision',
        builder: (context, state) => const NewRevisionScreen(),
      ),
      GoRoute(
        path: '/smart-exam-review',
        builder: (context, state) {
          final extras = state.extra as Map<String, dynamic>? ?? {};
          return SmartExamReviewScreen(
            exam: extras['exam'],
            resultData: extras['resultData'] ?? {},
          );
        },
      ),
      GoRoute(
        path: '/active-session',
        builder: (context, state) {
          final params = state.uri.queryParameters;
          final topicId = int.tryParse(params['topic_id'] ?? '0') ?? 0;
          final mode = params['mode'] ?? 'Study';
          final subject = params['subject'] ?? '';
          final topic = params['topic'] ?? '';
          return ActiveSessionScreen(
            topicId: topicId,
            mode: mode,
            subjectName: subject,
            topicName: topic,
          );
        },
      ),
      GoRoute(
        path: '/smart-exam-history',
        builder: (context, state) => const SmartExamHistoryScreen(),
      ),
      GoRoute(
        path: '/ai-hub',
        builder: (context, state) => const FutureScreen(),
      ),
      GoRoute(
        path: '/study-plan',
        builder: (context, state) => const StudyPlanScreen(),
      ),
      GoRoute(
        path: '/pdf-select-subject',
        builder: (context, state) => const PdfSelectSubjectScreen(),
      ),
      GoRoute(
        path: '/career-guidance',
        builder: (context, state) => const CareerGuidanceScreen(),
      ),
      GoRoute(
        path: '/scholarships',
        builder: (context, state) => const ScholarshipMarketplaceScreen(),
      ),
      GoRoute(
        path: '/scholarship-detail',
        builder: (context, state) {
          final scholarship = state.extra as Map<String, dynamic>? ?? {};
          return ScholarshipDetailScreen(scholarship: scholarship);
        },
      ),
      GoRoute(
        path: '/leaderboard',
        builder: (context, state) => const LeaderboardScreen(),
      ),
      GoRoute(
        path: '/certificates',
        builder: (context, state) => const CertificatesScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Page not found: ${state.uri}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/login'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
}
