import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/exams/providers/exams_provider.dart';
import '../features/exams/models/exam_models.dart';
import '../core/services/token_storage.dart';
import '../widgets/shared_bottom_nav_bar.dart';

class PastExamsScreen extends ConsumerStatefulWidget {
  const PastExamsScreen({super.key});

  @override
  ConsumerState<PastExamsScreen> createState() => _PastExamsScreenState();
}

class _PastExamsScreenState extends ConsumerState<PastExamsScreen> {
  int _bottomNavIndex = 1;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.read(examsProvider.notifier).fetchAllData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = ref.watch(examsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: _appBar(),
      body: _body(prov),
      bottomNavigationBar: const SharedBottomNavBar(currentIndex: 2),
    );
  }

  // ── App Bar ─────────────────────────────────────────────────────────────────
  PreferredSizeWidget _appBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      titleSpacing: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF00205B)),
        onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
      ),
      title: const Text('Past Exams',
          style: TextStyle(
              color: Color(0xFF00205B), fontSize: 18, fontWeight: FontWeight.w900)),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: Color(0xFF4B5563)),
          onPressed: () {},
        ),
        const Padding(
          padding: EdgeInsets.only(right: 14),
          child: CircleAvatar(
            radius: 17,
            backgroundColor: Color(0xFF00205B),
            child: Icon(Icons.person, color: Colors.white, size: 18),
          ),
        ),
      ],
    );
  }

  // ── Body ────────────────────────────────────────────────────────────────────
  Widget _body(ExamsProvider prov) {
    // Show spinner while stats haven't arrived yet
    if (prov.stats == null && prov.error == null) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF00205B)));
    }

    // Show error state
    if (prov.stats == null && prov.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 64, color: Color(0xFFD1D5DB)),
              const SizedBox(height: 16),
              const Text('Could not load exams',
                  style: TextStyle(
                      color: Color(0xFF00205B), fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(prov.error ?? '',
                  style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
                  textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  final hasToken = await TokenStorage.hasValidToken();
                  if (!hasToken && context.mounted) {
                    context.go('/login');
                  } else {
                    ref.read(examsProvider.notifier).fetchAllData();
                  }
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00205B), foregroundColor: Colors.white),
                child: const Text('Try Again / Login'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(examsProvider.notifier).fetchAllData(),
      color: const Color(0xFF00205B),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (prov.stats != null) _statsRow(prov.stats!),
            if (prov.activeAttempt != null) _continueCard(prov.activeAttempt!),
            _quickActions(prov),
            const SizedBox(height: 20),
            _searchBar(),
            const SizedBox(height: 20),
            _yearSelector(prov),
            const SizedBox(height: 20),
            if (prov.stats != null) _performanceInsights(prov.stats!),
            const SizedBox(height: 20),
            _availableExams(prov),
            const SizedBox(height: 20),
            _recentAttempts(prov),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ── Stats Row ────────────────────────────────────────────────────────────────
  Widget _statsRow(ExamStats stats) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _statItem('TOTAL', stats.totalExams.toString(), const Color(0xFF00205B)),
          _vDivider(),
          _statItem('DONE', stats.done.toString(), const Color(0xFF059669)),
          _vDivider(),
          _statItem('SCORE', '${stats.averageScore.toInt()}%', const Color(0xFF00205B)),
          _vDivider(),
          _statItem('PASS', '${stats.passRate.toInt()}%', const Color(0xFF059669)),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2)),
        const SizedBox(height: 6),
        Text(value,
            style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w800)),
      ],
    );
  }

  Widget _vDivider() =>
      Container(width: 1, height: 36, color: const Color(0xFFE5E7EB));

  // ── Continue Card ────────────────────────────────────────────────────────────
  Widget _continueCard(ExamAttempt attempt) {
    final progress =
        attempt.totalQuestions > 0 ? attempt.questionsCompleted / attempt.totalQuestions : 0.0;
    final remaining = attempt.totalQuestions - attempt.questionsCompleted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Continue Where You Left Off',
            style: TextStyle(
                color: Color(0xFF00205B), fontSize: 16, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Container(
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E7EB)),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4))
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF00205B),
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(attempt.examTitle,
                                    style: const TextStyle(
                                        color: Color(0xFF111827),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                Text(
                                    '${attempt.questionsCompleted} / ${attempt.totalQuestions} Questions Completed',
                                    style: const TextStyle(
                                        color: Color(0xFF6B7280), fontSize: 11)),
                              ],
                            ),
                            Text('${(progress * 100).toInt()}%',
                                style: const TextStyle(
                                    color: Color(0xFF00205B),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: const Color(0xFFE5E7EB),
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00205B)),
                            minHeight: 6,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('$remaining Questions Remaining',
                                style: const TextStyle(
                                    color: Color(0xFF6B7280), fontSize: 11)),
                            ElevatedButton.icon(
                              onPressed: () {},
                              icon: const Text('Continue Exam',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                              label: const Icon(Icons.play_arrow, size: 16),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00205B),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Quick Actions ────────────────────────────────────────────────────────────
  Widget _quickActions(ExamsProvider prov) {
    return Row(
      children: [
        Expanded(
          child: Column(
            children: [
              _actionCard(
                Icons.shuffle_rounded, 
                'START RANDOM EXAM', 
                isBlue: true,
                onTap: () {
                  if (prov.exams.isNotEmpty) {
                    final randomExam = prov.exams[math.Random().nextInt(prov.exams.length)];
                    context.push('/exam-detail', extra: randomExam);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('No exams available right now!')),
                    );
                  }
                },
              ),
              const SizedBox(height: 10),
              _actionCard(Icons.history_rounded, 'EXAM HISTORY', onTap: () => context.push('/exam-history')),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            children: [
              _actionCard(Icons.bar_chart_rounded, 'VIEW RESULTS', onTap: () => context.push('/exam-analytics')),
              const SizedBox(height: 10),
              _actionCard(Icons.insights_rounded, 'PERFORMANCE REPORT', onTap: () => context.push('/performance-report')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actionCard(IconData icon, String title, {bool isBlue = false, VoidCallback? onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: isBlue ? const Color(0xFFE8EEF9) : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: isBlue ? const Color(0xFFD1E0F5) : const Color(0xFFE5E7EB)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
          Icon(icon,
              size: 26,
              color: isBlue ? const Color(0xFF00205B) : const Color(0xFF4B5563)),
          const SizedBox(height: 10),
          Text(title,
              style: TextStyle(
                  color:
                      isBlue ? const Color(0xFF6B8CC2) : const Color(0xFF111827),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5),
              textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  // ── Search Bar ───────────────────────────────────────────────────────────────
  Widget _searchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: const TextField(
        decoration: InputDecoration(
          hintText: 'Search past exams...',
          hintStyle: TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
          prefixIcon: Icon(Icons.search, color: Color(0xFF9CA3AF), size: 20),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  // ── Year Selector ────────────────────────────────────────────────────────────
  Widget _yearSelector(ExamsProvider prov) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Select Academic Year',
            style: TextStyle(
                color: Color(0xFF00205B), fontSize: 16, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        SizedBox(
          height: 88,
          child: prov.isLoadingYears
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF00205B)))
              : prov.years.isEmpty
                  ? const Center(
                      child: Text('No years available',
                          style: TextStyle(color: Color(0xFF6B7280))))
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: prov.years.length,
                      itemBuilder: (context, i) {
                        final y = prov.years[i];
                        final selected = prov.selectedYear == y.year;
                        return GestureDetector(
                          onTap: () =>
                              ref.read(examsProvider.notifier).selectYear(y.year),
                          child: Container(
                            width: 96,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFF00205B)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: selected
                                      ? const Color(0xFF00205B)
                                      : const Color(0xFFE5E7EB)),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(y.year.toString(),
                                    style: TextStyle(
                                        color: selected
                                            ? Colors.white
                                            : const Color(0xFF00205B),
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                Text('${y.count} Exams',
                                    style: TextStyle(
                                        color: selected
                                            ? Colors.white70
                                            : const Color(0xFF6B7280),
                                        fontSize: 11)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  // ── Performance Insights ─────────────────────────────────────────────────────
  Widget _performanceInsights(ExamStats stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Performance Insights',
                style: TextStyle(
                    color: Color(0xFF00205B),
                    fontSize: 16,
                    fontWeight: FontWeight.w900)),
            const Icon(Icons.auto_graph, color: Color(0xFF00205B), size: 20),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('STRONG SUBJECT',
                            style: TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                    color: Color(0xFF059669),
                                    shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                            Text(stats.strongSubjectName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 14)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text('Topic: Algebra',
                            style: TextStyle(color: Color(0xFF6B7280), fontSize: 11)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('WEAK SUBJECT',
                            style: TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                    color: Colors.redAccent,
                                    shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                            Text(stats.weakSubjectName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 14)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text('Topic: Thermo',
                            style: TextStyle(color: Color(0xFF6B7280), fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
              const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14), child: Divider()),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('HIGHEST SCORE',
                            style: TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1)),
                        const SizedBox(height: 4),
                        Text('${stats.strongSubjectScore}%',
                            style: const TextStyle(
                                color: Color(0xFF00205B),
                                fontSize: 20,
                                fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('AVERAGE SCORE',
                            style: TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1)),
                        const SizedBox(height: 4),
                        Text('${stats.averageScore.toInt()}%',
                            style: const TextStyle(
                                color: Color(0xFF059669),
                                fontSize: 20,
                                fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Available Exams ──────────────────────────────────────────────────────────
  Widget _availableExams(ExamsProvider prov) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Available Exams',
                style: TextStyle(
                    color: Color(0xFF00205B),
                    fontSize: 16,
                    fontWeight: FontWeight.w900)),
            Text('${prov.exams.length} Results',
                style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 16),
        if (prov.isLoadingExams)
          const Center(child: CircularProgressIndicator(color: Color(0xFF00205B)))
        else if (prov.exams.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB))),
            child: const Center(
                child: Text('No exams found for this year.',
                    style: TextStyle(color: Color(0xFF6B7280)))),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: prov.exams.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (_, i) => _examCard(prov.exams[i]),
          ),
      ],
    );
  }

  Widget _examCard(Exam exam) {
    final status = (exam.status ?? '').toUpperCase();
    Color tagColor;
    Color tagBg;
    String tagText;

    if (status == 'COMPLETED') {
      tagColor = const Color(0xFF059669);
      tagBg = const Color(0xFFDCFCE7);
      tagText = 'COMPLETED';
    } else if (status == 'IN_PROGRESS' || status == 'IN PROGRESS') {
      tagColor = const Color(0xFF00205B);
      tagBg = const Color(0xFFE8EEF9);
      tagText = 'IN PROGRESS';
    } else {
      tagColor = const Color(0xFF6B7280);
      tagBg = const Color(0xFFF3F4F6);
      tagText = 'NOT STARTED';
    }

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => context.push('/exam-detail', extra: exam),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5E7EB))),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                            color: tagBg,
                            borderRadius: BorderRadius.circular(6)),
                        child: Text(tagText,
                            style: TextStyle(
                                color: tagColor,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5)),
                      ),
                      const SizedBox(width: 8),
                      Text('Attempts: ${exam.attempts ?? 0}',
                          style: const TextStyle(
                              color: Color(0xFF6B7280), fontSize: 11)),
                    ],
                  ),
                  if (status == 'COMPLETED')
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('BEST\nSCORE',
                            style: TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 8,
                                fontWeight: FontWeight.bold),
                            textAlign: TextAlign.right),
                        Text('${exam.bestScore?.toInt() ?? 0}%',
                            style: const TextStyle(
                                color: Color(0xFF059669),
                                fontSize: 14,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(exam.title,
                  style: const TextStyle(
                      color: Color(0xFF111827),
                      fontSize: 14,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(
                '${exam.subjectName} • ${exam.year ?? "All"} • ${exam.questionCount} Qs • ${exam.durationMinutes}m',
                style:
                    const TextStyle(color: Color(0xFF6B7280), fontSize: 11),
              ),
              const SizedBox(height: 16),
              // Action buttons
              Row(
                children: [
                  if (status == 'COMPLETED') ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            context.push('/exam-analytics', extra: exam),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF00205B),
                          backgroundColor: const Color(0xFFE8EEF9),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Review Results',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () =>
                            context.push('/exam-detail', extra: exam),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00205B),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Retake Exam',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ] else if (status == 'IN_PROGRESS' || status == 'IN PROGRESS') ...[
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () =>
                            context.push('/exam-detail', extra: exam),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00205B),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Text('Continue Exam',
                                style: TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w700)),
                            SizedBox(width: 6),
                            Icon(Icons.play_arrow_rounded, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () =>
                            context.push('/exam-detail', extra: exam),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00205B),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Start Exam',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Recent Attempts ──────────────────────────────────────────────────────────
  Widget _recentAttempts(ExamsProvider prov) {
    if (prov.recentAttempts.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Recent Attempts',
                style: TextStyle(
                    color: Color(0xFF00205B),
                    fontSize: 16,
                    fontWeight: FontWeight.w900)),
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                  padding: EdgeInsets.zero, minimumSize: const Size(0, 0)),
              child: const Text('View History',
                  style: TextStyle(
                      color: Color(0xFF00205B),
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: prov.recentAttempts.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final a = prov.recentAttempts[i];
            final passed = a.score >= 50;
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: passed
                          ? const Color(0xFFDCFCE7)
                          : const Color(0xFFE8EEF9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      passed
                          ? Icons.check_circle_outline
                          : Icons.history_rounded,
                      color: passed
                          ? const Color(0xFF059669)
                          : const Color(0xFF00205B),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.examTitle,
                            style: const TextStyle(
                                color: Color(0xFF111827),
                                fontSize: 13,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                                '${a.startTime.day}/${a.startTime.month}/${a.startTime.year}',
                                style: const TextStyle(
                                    color: Color(0xFF6B7280), fontSize: 11)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                  color: passed
                                      ? const Color(0xFFDCFCE7)
                                      : const Color(0xFFF3F4F6),
                                  borderRadius: BorderRadius.circular(4)),
                              child: Text(
                                passed ? 'PASSED' : 'RETRY!',
                                style: TextStyle(
                                    color: passed
                                        ? const Color(0xFF059669)
                                        : const Color(0xFF6B7280),
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${a.score.toInt()}%',
                          style: TextStyle(
                              color: passed
                                  ? const Color(0xFF059669)
                                  : const Color(0xFF00205B),
                              fontSize: 16,
                              fontWeight: FontWeight.w800)),
                      Text('${a.questionsCompleted}/${a.totalQuestions} Correct',
                          style: const TextStyle(
                              color: Color(0xFF9CA3AF), fontSize: 9)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                            borderRadius: BorderRadius.circular(6)),
                        child: const Text('VIEW DETAILS',
                            style: TextStyle(
                                color: Color(0xFF00205B),
                                fontSize: 8,
                                fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // ── Bottom Nav ───────────────────────────────────────────────────────────────
  Widget _bottomNav() {
    final items = [
      (Icons.home_outlined, 'Home'),
      (Icons.school_outlined, 'Learn'),
      (Icons.people_outline, 'Community'),
      (Icons.auto_awesome_outlined, 'Future'),
      (Icons.person_outline, 'Profile'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: BottomNavigationBar(
        currentIndex: _bottomNavIndex,
        onTap: (i) => setState(() => _bottomNavIndex = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 0,
        selectedItemColor: const Color(0xFF00205B),
        unselectedItemColor: const Color(0xFF9CA3AF),
        selectedFontSize: 10,
        unselectedFontSize: 10,
        items: items.asMap().entries.map((e) {
          final selected = e.key == _bottomNavIndex;
          return BottomNavigationBarItem(
            icon: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFFE8EEF9)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(e.value.$1,
                  color: selected
                      ? const Color(0xFF00205B)
                      : const Color(0xFF9CA3AF)),
            ),
            label: e.value.$2,
          );
        }).toList(),
      ),
    );
  }
}
