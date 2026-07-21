import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../core/config/app_config.dart';
import '../core/services/api_client.dart';
import '../core/theme/app_theme.dart';
import '../widgets/shared_bottom_nav_bar.dart';

// ── Model ─────────────────────────────────────────────────────────────────────
class SmartExamAttemptHistory {
  final int id;
  final int examId;
  final String examTitle;
  final String subjectName;
  final String difficulty;
  final double score;
  final DateTime startTime;

  SmartExamAttemptHistory({
    required this.id,
    required this.examId,
    required this.examTitle,
    required this.subjectName,
    required this.difficulty,
    required this.score,
    required this.startTime,
  });

  factory SmartExamAttemptHistory.fromJson(Map<String, dynamic> j) {
    return SmartExamAttemptHistory(
      id: j['id'] ?? 0,
      examId: j['exam_id'] ?? 0,
      examTitle: j['exam_title'] ?? '',
      subjectName: j['subject_name'] ?? '',
      difficulty: j['difficulty'] ?? 'Medium',
      score: double.tryParse(j['score']?.toString() ?? '0') ?? 0.0,
      startTime: DateTime.tryParse(j['start_time'] ?? '') ?? DateTime.now(),
    );
  }
}

class SmartHistoryData {
  final int total;
  final double avgScore;
  final String weakestSubject;
  final double weakestScore;
  final List<SmartExamAttemptHistory> attempts;

  SmartHistoryData({
    required this.total,
    required this.avgScore,
    required this.weakestSubject,
    required this.weakestScore,
    required this.attempts,
  });
}

// ── Provider ──────────────────────────────────────────────────────────────────
final smartHistoryProvider = FutureProvider<SmartHistoryData>((ref) async {
  final dio = ApiClient.instance.dio;
  final response = await dio.get('${AppConfig.baseUrl}/exams/smart-exams/history/');
  final data = response.data as Map<String, dynamic>;
  final attemptsList = (data['attempts'] as List? ?? [])
      .map((e) => SmartExamAttemptHistory.fromJson(e))
      .toList();
  return SmartHistoryData(
    total: data['total'] ?? 0,
    avgScore: double.tryParse(data['avg_score']?.toString() ?? '0') ?? 0.0,
    weakestSubject: data['weakest_subject'] ?? '',
    weakestScore: double.tryParse(data['weakest_score']?.toString() ?? '0') ?? 0.0,
    attempts: attemptsList,
  );
});

// ── Screen ────────────────────────────────────────────────────────────────────
class SmartExamHistoryScreen extends ConsumerStatefulWidget {
  const SmartExamHistoryScreen({super.key});

  @override
  ConsumerState<SmartExamHistoryScreen> createState() =>
      _SmartExamHistoryScreenState();
}

class _SmartExamHistoryScreenState
    extends ConsumerState<SmartExamHistoryScreen> {
  String _selectedSubject = 'All Subjects';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(smartHistoryProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F3F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF2F3F8),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A367C)),
          onPressed: () => context.go('/smart-exams'),
        ),
        title: const Text(
          'Exam History',
          style: TextStyle(
            color: Color(0xFF1A367C),
            fontWeight: FontWeight.w900,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Color(0xFF1A367C)),
            onPressed: () {},
          ),
        ],
      ),
      body: historyAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFF1A367C)),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 12),
              Text('Failed to load history', style: TextStyle(color: Colors.grey.shade600)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => ref.refresh(smartHistoryProvider),
                style: ElevatedButton.styleFrom(backgroundColor: BaroTheme.primaryNavy),
                child: const Text('Retry', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
        data: (data) => _buildBody(data),
      ),
      bottomNavigationBar: const SharedBottomNavBar(currentIndex: 2),
    );
  }

  Widget _buildBody(SmartHistoryData data) {
    // Build subject list from attempts
    final subjects = ['All Subjects', ...data.attempts.map((a) => a.subjectName).toSet()];

    // Filter
    var filtered = data.attempts.where((a) {
      final matchSubject = _selectedSubject == 'All Subjects' || a.subjectName == _selectedSubject;
      final matchSearch = _searchQuery.isEmpty ||
          a.examTitle.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          a.subjectName.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchSubject && matchSearch;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Stats Row ────────────────────────────────────────────────────
          _buildStatsRow(data),
          const SizedBox(height: 16),

          // ── Search Bar ───────────────────────────────────────────────────
          _buildSearchBar(),
          const SizedBox(height: 16),

          // ── Subject Filter Chips ─────────────────────────────────────────
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: subjects.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final s = subjects[i];
                final isActive = _selectedSubject == s;
                return GestureDetector(
                  onTap: () => setState(() => _selectedSubject = s),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: isActive ? BaroTheme.primaryNavy : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isActive ? BaroTheme.primaryNavy : const Color(0xFFE5E7EB),
                      ),
                    ),
                    child: Text(
                      s,
                      style: TextStyle(
                        color: isActive ? Colors.white : const Color(0xFF6B7280),
                        fontSize: 13,
                        fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // ── Recent Attempts ──────────────────────────────────────────────
          const Text(
            'RECENT ATTEMPTS',
            style: TextStyle(
              color: Color(0xFF9CA3AF),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),

          if (filtered.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(Icons.history_toggle_off, color: Colors.grey.shade400, size: 56),
                    const SizedBox(height: 12),
                    Text(
                      'No smart exam history yet.',
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _buildAttemptCard(filtered[i]),
            ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildStatsRow(SmartHistoryData data) {
    return Column(
      children: [
        // Total exams card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('TOTAL EXAMS', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                  const SizedBox(height: 6),
                  Text(
                    '${data.total}',
                    style: const TextStyle(color: Color(0xFF111827), fontSize: 36, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF2FB),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.assignment_outlined, color: Color(0xFF1A367C), size: 26),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Avg score + weakest area row
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('AVG SCORE', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                    const SizedBox(height: 6),
                    Text(
                      '${data.avgScore}%',
                      style: const TextStyle(color: Color(0xFF059669), fontSize: 22, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: (data.avgScore / 100).clamp(0.0, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF059669),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('WEAKEST AREA', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                    const SizedBox(height: 6),
                    Text(
                      data.weakestSubject.isNotEmpty ? data.weakestSubject : 'N/A',
                      style: const TextStyle(color: Color(0xFFDC2626), fontSize: 16, fontWeight: FontWeight.w900),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      data.weakestSubject.isNotEmpty ? '${data.weakestScore}% Proficiency' : '',
                      style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _searchQuery = v),
        decoration: const InputDecoration(
          hintText: 'Search exams, topics...',
          hintStyle: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
          prefixIcon: Icon(Icons.search, color: Color(0xFF9CA3AF), size: 20),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildAttemptCard(SmartExamAttemptHistory attempt) {
    final score = attempt.score;
    final scoreColor = score >= 80
        ? const Color(0xFF059669)
        : score >= 60
            ? const Color(0xFFD97706)
            : const Color(0xFFDC2626);

    final difficultyColor = attempt.difficulty.toLowerCase() == 'hard'
        ? const Color(0xFFDC2626)
        : attempt.difficulty.toLowerCase() == 'easy'
            ? const Color(0xFF059669)
            : const Color(0xFF6B7280);

    final difficultyBg = attempt.difficulty.toLowerCase() == 'hard'
        ? const Color(0xFFFEE2E2)
        : attempt.difficulty.toLowerCase() == 'easy'
            ? const Color(0xFFD1FAE5)
            : const Color(0xFFF3F4F6);

    final dateStr = DateFormat('MMM dd, yyyy').format(attempt.startTime);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // Subject icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF2FB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _subjectIcon(attempt.subjectName),
              color: BaroTheme.primaryNavy,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),

          // Title + date + difficulty
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attempt.examTitle,
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  dateStr,
                  style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: difficultyBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    attempt.difficulty.toUpperCase(),
                    style: TextStyle(
                      color: difficultyColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Circular score indicator
          _CircularScore(score: score, color: scoreColor),
        ],
      ),
    );
  }

  IconData _subjectIcon(String subject) {
    final s = subject.toLowerCase();
    if (s.contains('math') || s.contains('calculus') || s.contains('algebra')) return Icons.calculate_outlined;
    if (s.contains('phys')) return Icons.rocket_launch_outlined;
    if (s.contains('chem') || s.contains('bio')) return Icons.science_outlined;
    if (s.contains('bio')) return Icons.biotech_outlined;
    if (s.contains('english') || s.contains('lit')) return Icons.menu_book_outlined;
    if (s.contains('data') || s.contains('comp')) return Icons.computer_outlined;
    return Icons.assignment_outlined;
  }
}

// ── Circular Score Widget ─────────────────────────────────────────────────────
class _CircularScore extends StatelessWidget {
  final double score;
  final Color color;

  const _CircularScore({required this.score, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(56, 56),
            painter: _ArcPainter(progress: score / 100, color: color),
          ),
          Text(
            '${score.toStringAsFixed(0)}%',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double progress;
  final Color color;

  _ArcPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    final trackPaint = Paint()
      ..color = color.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.progress != progress;
}
