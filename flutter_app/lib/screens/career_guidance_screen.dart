import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_theme.dart';
import '../core/config/app_config.dart';
import '../core/services/api_client.dart';

// ─── Models ──────────────────────────────────────────────────────────────────

class SubjectBreakdown {
  final String title, label, percentText, bgHex, primaryHex, icon;
  final double percent;
  SubjectBreakdown({
    required this.title, required this.label, required this.percentText,
    required this.bgHex, required this.primaryHex, required this.icon,
    required this.percent,
  });
  factory SubjectBreakdown.fromJson(Map<String, dynamic> j) => SubjectBreakdown(
    title: j['title'] ?? '', label: j['label'] ?? '',
    percentText: j['percent_text'] ?? '', bgHex: j['bg_hex'] ?? '#ECFDF5',
    primaryHex: j['primary_hex'] ?? '#10B981', icon: j['icon'] ?? '',
    percent: (j['percent'] as num?)?.toDouble() ?? 0.0,
  );
}

class CareerPath {
  final String title, matchText, description, icon;
  final List<String> avatarLabels;
  CareerPath({
    required this.title, required this.matchText, required this.description,
    required this.icon, required this.avatarLabels,
  });
  factory CareerPath.fromJson(Map<String, dynamic> j) => CareerPath(
    title: j['title'] ?? '', matchText: j['match_text'] ?? '',
    description: j['description'] ?? '', icon: j['icon'] ?? '',
    avatarLabels: List<String>.from(j['avatar_labels'] ?? []),
  );
}

class CareerGuidanceState {
  final bool isUnlocked;
  final int completedSubjects, requiredSubjects;
  final List<String> completedSubjectNames;
  final String message;
  // Unlocked fields
  final int? potentialScore;
  final SubjectBreakdown? strongSubject, focusArea;
  final List<CareerPath> recommendedPaths;

  CareerGuidanceState({
    required this.isUnlocked, required this.completedSubjects,
    required this.requiredSubjects, required this.completedSubjectNames,
    required this.message, this.potentialScore, this.strongSubject,
    this.focusArea, this.recommendedPaths = const [],
  });

  factory CareerGuidanceState.fromJson(Map<String, dynamic> j) {
    return CareerGuidanceState(
      isUnlocked: j['is_unlocked'] ?? false,
      completedSubjects: j['completed_subjects'] ?? 0,
      requiredSubjects: j['required_subjects'] ?? 5,
      completedSubjectNames: List<String>.from(j['completed_subject_names'] ?? []),
      message: j['message'] ?? '',
      potentialScore: j['potential_score'],
      strongSubject: j['strong_subject'] != null
          ? SubjectBreakdown.fromJson(j['strong_subject']) : null,
      focusArea: j['focus_area'] != null
          ? SubjectBreakdown.fromJson(j['focus_area']) : null,
      recommendedPaths: (j['recommended_paths'] as List? ?? [])
          .map((p) => CareerPath.fromJson(p)).toList(),
    );
  }
}

// ─── Provider ────────────────────────────────────────────────────────────────

class CareerGuidanceNotifier extends StateNotifier<AsyncValue<CareerGuidanceState>> {
  CareerGuidanceNotifier() : super(const AsyncValue.loading()) {
    fetch();
  }

  Future<void> fetch() async {
    try {
      state = const AsyncValue.loading();
      final dio = ApiClient.instance.dio;
      final res = await dio.get('${AppConfig.baseUrl}/exams/career-guidance/');
      state = AsyncValue.data(CareerGuidanceState.fromJson(res.data));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final careerGuidanceProvider =
    StateNotifierProvider<CareerGuidanceNotifier, AsyncValue<CareerGuidanceState>>(
        (ref) => CareerGuidanceNotifier());

// ─── Screen ──────────────────────────────────────────────────────────────────

class CareerGuidanceScreen extends ConsumerWidget {
  const CareerGuidanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(careerGuidanceProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF111827)),
          onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
        ),
        title: const Text(
          'AI Career Guidance',
          style: TextStyle(color: Color(0xFF111827), fontSize: 18, fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFE0E7FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                icon: const Icon(Icons.smart_toy_outlined, color: Color(0xFF1E3A8A)),
                onPressed: () {},
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
      body: stateAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Color(0xFF9CA3AF)),
              const SizedBox(height: 16),
              Text('Unable to load: $err', textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF6B7280))),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.read(careerGuidanceProvider.notifier).fetch(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (state) => state.isUnlocked
            ? _buildUnlockedView(context, state, ref)
            : _buildLockedView(context, state, ref),
      ),
    );
  }

  // ── LOCKED STATE ─────────────────────────────────────────────────────────

  Widget _buildLockedView(BuildContext context, CareerGuidanceState state, WidgetRef ref) {
    final done = state.completedSubjects;
    final total = state.requiredSubjects;
    final remaining = total - done;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 32),

          // Lock animation container
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFBFDBFE), width: 3),
            ),
            child: const Icon(Icons.lock_outline_rounded, size: 52, color: Color(0xFF1E3A8A)),
          ),
          const SizedBox(height: 28),

          const Text('AI Career Guidance',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF111827)),
          ),
          const SizedBox(height: 12),
          Text(state.message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280), height: 1.6),
          ),
          const SizedBox(height: 40),

          // Progress tracker card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE5E7EB)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 4))],
            ),
            child: Column(
              children: [
                // Big circular progress
                SizedBox(
                  width: 140, height: 140,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: done / total,
                        strokeWidth: 10,
                        backgroundColor: const Color(0xFFF1F5F9),
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1E3A8A)),
                      ),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('$done/$total',
                              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF111827)),
                            ),
                            const Text('Subjects', style: TextStyle(fontSize: 12, color: Color(0xFF9CA3AF))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Text('$done of $total Subjects Completed',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
                ),
                const SizedBox(height: 8),
                Text('$remaining more subject${remaining == 1 ? '' : 's'} needed',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                ),
                const SizedBox(height: 28),

                // Completed subjects chips
                if (state.completedSubjectNames.isNotEmpty) ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Completed Subjects', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: state.completedSubjectNames.map((name) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1FAE5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle, size: 14, color: Color(0xFF059669)),
                          const SizedBox(width: 6),
                          Text(name, style: const TextStyle(fontSize: 13, color: Color(0xFF059669), fontWeight: FontWeight.w600)),
                        ],
                      ),
                    )).toList(),
                  ),
                  const SizedBox(height: 24),
                ],

                // Remaining slots as empty placeholders
                if (remaining > 0) ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Still Needed', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: List.generate(remaining, (i) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE5E7EB), style: BorderStyle.solid),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.lock, size: 14, color: Color(0xFF9CA3AF)),
                          const SizedBox(width: 6),
                          Text('Subject ${done + i + 1}', style: const TextStyle(fontSize: 13, color: Color(0xFF9CA3AF))),
                        ],
                      ),
                    )),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 32),

          // CTA button
          SizedBox(
            width: double.infinity, height: 56,
            child: ElevatedButton.icon(
              onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
              icon: const Icon(Icons.quiz_outlined, color: Colors.white),
              label: const Text('Take a Smart Exam', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A8A),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  // ── UNLOCKED STATE ───────────────────────────────────────────────────────

  Widget _buildUnlockedView(BuildContext context, CareerGuidanceState state, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTopCard(state),
          const SizedBox(height: 24),

          Row(children: [
            const Icon(Icons.bar_chart, color: Color(0xFF1E3A8A), size: 24),
            const SizedBox(width: 8),
            const Text('Subject Breakdown', style: TextStyle(color: Color(0xFF111827), fontSize: 18, fontWeight: FontWeight.w900)),
          ]),
          const SizedBox(height: 16),

          if (state.strongSubject != null && state.focusArea != null)
            Row(children: [
              Expanded(child: _buildSubjectCard(state.strongSubject!)),
              const SizedBox(width: 12),
              Expanded(child: _buildSubjectCard(state.focusArea!)),
            ]),

          const SizedBox(height: 32),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                const Icon(Icons.route, color: Color(0xFF1E3A8A), size: 24),
                const SizedBox(width: 8),
                const Text('Recommended Paths', style: TextStyle(color: Color(0xFF111827), fontSize: 18, fontWeight: FontWeight.w900)),
              ]),
              TextButton(
                onPressed: () => ref.read(careerGuidanceProvider.notifier).fetch(),
                child: const Text('REFRESH', style: TextStyle(color: Color(0xFF1E3A8A), fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),

          ...state.recommendedPaths.map((p) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildPathCard(p),
          )),

          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity, height: 56,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.school, color: Colors.white),
              label: const Text('View Recommended Universities', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A8A),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text('Recommendations based on your actual exam performance.',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildTopCard(CareerGuidanceState state) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: const Color(0xFF2563EB).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.auto_awesome, color: Colors.white, size: 14),
                  const SizedBox(width: 8),
                  Text('AI ANALYSIS ACTIVE',
                    style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                ]),
                const SizedBox(height: 12),
                const Text('Your Career Potential', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Based on your Smart Exam performance across all subjects.',
                  style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 70, height: 70,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(0.3), width: 4)),
            child: Center(
              child: Text('${state.potentialScore}%',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Color _hexColor(String hex) {
    return Color(int.parse('0xFF${hex.replaceAll('#', '')}'));
  }

  Widget _buildSubjectCard(SubjectBreakdown sub) {
    final bgColor = _hexColor(sub.bgHex);
    final primaryColor = _hexColor(sub.primaryHex);
    final icon = sub.icon == 'trending_up' ? Icons.trending_up : Icons.trending_flat;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primaryColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: primaryColor, size: 14),
            const SizedBox(width: 6),
            Text(sub.label, style: TextStyle(color: primaryColor, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          ]),
          const SizedBox(height: 12),
          Text(sub.title, style: const TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold, height: 1.3)),
          const SizedBox(height: 16),
          Stack(children: [
            Container(height: 6, decoration: BoxDecoration(color: primaryColor.withOpacity(0.2), borderRadius: BorderRadius.circular(3))),
            FractionallySizedBox(
              widthFactor: sub.percent.clamp(0.0, 1.0),
              child: Container(height: 6, decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(3))),
            ),
          ]),
          const SizedBox(height: 8),
          Text(sub.percentText, style: TextStyle(color: primaryColor, fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildPathCard(CareerPath path) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.work_outline, color: Color(0xFF1E3A8A)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(path.title,
                        style: const TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6)),
                        child: Text(path.matchText, style: const TextStyle(color: Color(0xFF1E3A8A), fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(path.description, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13, height: 1.5)),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: Color(0xFFF3F4F6), height: 1),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: path.avatarLabels.map((label) => Align(
                  widthFactor: 0.6,
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: const Color(0xFFE2E8F0),
                    child: Text(label, style: const TextStyle(color: Color(0xFF1E293B), fontSize: 8, fontWeight: FontWeight.bold)),
                  ),
                )).toList(),
              ),
              const Row(children: [
                Text('Explore Career', style: TextStyle(color: Color(0xFF1E3A8A), fontSize: 13, fontWeight: FontWeight.bold)),
                SizedBox(width: 4),
                Icon(Icons.chevron_right, color: Color(0xFF1E3A8A), size: 16),
              ]),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey.shade200))),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home_filled, 'Home', false),
              _buildNavItem(Icons.track_changes, 'Career', true),
              _buildNavItem(Icons.menu_book, 'Courses', false),
              _buildNavItem(Icons.person, 'Profile', false),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool active) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: active ? const Color(0xFF1E3A8A) : const Color(0xFF9CA3AF), size: 22),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(
          color: active ? const Color(0xFF1E3A8A) : const Color(0xFF9CA3AF),
          fontSize: 10, fontWeight: active ? FontWeight.bold : FontWeight.w600,
        )),
      ],
    );
  }
}
