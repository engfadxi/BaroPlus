import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/exams/models/exam_models.dart';
import '../widgets/shared_bottom_nav_bar.dart';

class ExamResultScreen extends StatelessWidget {
  final Exam exam;
  final double score;
  final int correctCount;
  final int totalQuestions;
  final int elapsedSeconds;
  final List<Map<String, dynamic>> answers;
  final List<Map<String, dynamic>> questions;

  const ExamResultScreen({
    super.key,
    required this.exam,
    required this.score,
    required this.correctCount,
    required this.totalQuestions,
    required this.elapsedSeconds,
    required this.answers,
    required this.questions,
  });

  String get _timeDisplay {
    final m = elapsedSeconds ~/ 60;
    final s = elapsedSeconds % 60;
    return '${m}m ${s}s';
  }

  String get _grade {
    if (score >= 90) return 'A+';
    if (score >= 85) return 'A';
    if (score >= 75) return 'B';
    if (score >= 65) return 'C';
    if (score >= 50) return 'D';
    return 'F';
  }

  String get _badgeLabel {
    if (score >= 80) return 'EXCELLENT WORK';
    if (score >= 60) return 'GOOD JOB';
    if (score >= 40) return 'KEEP PRACTICING';
    return 'NEEDS IMPROVEMENT';
  }


  /// Derive wrong answers from real answers list
  List<Map<String, dynamic>> get _wrongAnswers =>
      answers.where((a) => a['is_correct'] != true).toList();

  /// Generate a personalized insight based on missed questions
  String get _insightText {
    final wrongCount = _wrongAnswers.length;
    final wrongTopic = _wrongAnswers.isNotEmpty
        ? (_wrongAnswers.first['question_text']?.toString() ?? '').split(' ').take(4).join(' ')
        : null;

    if (wrongCount == 0) {
      return "Perfect score! You answered every question correctly. Keep up this outstanding performance!";
    } else if (wrongCount <= 2) {
      return "Great performance! You missed $wrongCount question${wrongCount > 1 ? 's' : ''}. Review those topics to achieve a perfect score next time.";
    } else {
      return "You're doing well, but you missed $wrongCount questions${wrongTopic != null ? ' including topics like \"$wrongTopic...\"' : ''}. We recommend reviewing those topics before your next attempt.";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF00205B)),
          onPressed: () => context.go('/past-exams'),
        ),
        title: const Text(
          'BaroPlus',
          style: TextStyle(color: Color(0xFF00205B), fontSize: 20, fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF00205B)),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            const SizedBox(height: 24),

            // ── Circular Score ─────────────────────────────────────────────
            _buildCircularScore(),
            const SizedBox(height: 28),

            // ── Badge ──────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: score >= 60 ? const Color(0xFFA5F3FC) : const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    score >= 60 ? Icons.stars : Icons.refresh_rounded,
                    color: score >= 60 ? const Color(0xFF0891B2) : const Color(0xFFDC2626),
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _badgeLabel,
                    style: TextStyle(
                      color: score >= 60 ? const Color(0xFF0891B2) : const Color(0xFFDC2626),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ── Exam Title ─────────────────────────────────────────────────
            Text(
              exam.title,
              style: const TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'You answered $correctCount out of $totalQuestions correctly',
              style: const TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 28),

            // ── Percentage & Grade ─────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _summaryCard('PERCENTAGE', '${score.toStringAsFixed(1)}%', const Color(0xFF00205B)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _summaryCard('GRADE', _grade, const Color(0xFF047857)),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Accuracy Card ──────────────────────────────────────────────
            _buildAccuracyCard(),
            const SizedBox(height: 20),

            // ── Personalized Insight ───────────────────────────────────────
            _buildInsightCard(context),
            const SizedBox(height: 20),

            // ── Review Detailed Answers ────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () => _handleReviewAnswers(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00205B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.history_edu_rounded),
                label: const Text('Review Detailed Answers', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
            ),
            const SizedBox(height: 14),

            // ── Retake & Back Buttons ──────────────────────────────────────
            Row(
              children: [
                Expanded(child: _actionBtn('Retake', Icons.refresh_rounded, () => context.go('/exam-session', extra: exam))),
                const SizedBox(width: 16),
                Expanded(child: _actionBtn('Back to Exams', Icons.arrow_back_rounded, () => context.go('/past-exams'))),
              ],
            ),
            const SizedBox(height: 32),

            // ── Wrong Answers Summary ──────────────────────────────────────
            if (_wrongAnswers.isNotEmpty) ...[
              _buildWrongAnswersSummary(),
              const SizedBox(height: 40),
            ],
          ],
        ),
      ),
      bottomNavigationBar: const SharedBottomNavBar(currentIndex: 2),
    );
  }

  // ── Widgets ────────────────────────────────────────────────────────────────

  Widget _buildCircularScore() {
    final progress = totalQuestions == 0 ? 0.0 : correctCount / totalQuestions;
    final arcColor = score >= 60 ? const Color(0xFF00205B) : const Color(0xFFDC2626);

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 180, height: 180,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFF3F4F6), width: 12),
          ),
        ),
        SizedBox(
          width: 180, height: 180,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 12,
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation(arcColor),
            strokeCap: StrokeCap.round,
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${score.toInt()}',
              style: TextStyle(color: arcColor, fontSize: 48, fontWeight: FontWeight.w900, height: 1.0),
            ),
            const Text(
              'SCORE',
              style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 2),
            ),
          ],
        ),
        Positioned(
          top: 0, left: -20,
          child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFCBD5E1), shape: BoxShape.circle)),
        ),
        Positioned(
          top: 40, right: -10,
          child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF94A3B8), shape: BoxShape.circle)),
        ),
      ],
    );
  }

  Widget _summaryCard(String label, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3F4F6)),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: valueColor, fontSize: 26, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _buildAccuracyCard() {
    final accuracyFraction = totalQuestions == 0 ? 0.0 : correctCount / totalQuestions;
    final wrongCount = totalQuestions - correctCount;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('ACCURACY', style: TextStyle(color: Color(0xFF4B5563), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$correctCount/$totalQuestions Correct',
                style: const TextStyle(color: Color(0xFF00205B), fontSize: 15, fontWeight: FontWeight.w900),
              ),
              Text(
                '${score.toInt()}%',
                style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: accuracyFraction,
              minHeight: 10,
              backgroundColor: const Color(0xFFE5E7EB),
              color: score >= 60 ? const Color(0xFF00205B) : const Color(0xFFDC2626),
            ),
          ),
          const SizedBox(height: 16),
          // Correct / Wrong chips
          Row(
            children: [
              _chip('✓ $correctCount Correct', const Color(0xFF059669), const Color(0xFFF0FDF4)),
              const SizedBox(width: 12),
              _chip('✗ $wrongCount Wrong', const Color(0xFFDC2626), const Color(0xFFFEF2F2)),
            ],
          ),
          const SizedBox(height: 20),
          // Time & Rank row
          Row(
            children: [
              Expanded(child: _metricTile(Icons.timer_outlined, const Color(0xFF00205B), const Color(0xFFF3F4F6), 'TIME SPENT', _timeDisplay)),
              const SizedBox(width: 16),
              Expanded(child: _metricTile(Icons.leaderboard_outlined, const Color(0xFF6D28D9), const Color(0xFFF3E8FF), 'PASS MARK', '${exam.passPercentage.toInt()}%')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }

  Widget _metricTile(IconData icon, Color iconColor, Color iconBg, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
            Text(value, style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w900)),
          ],
        ),
      ],
    );
  }

  Widget _buildInsightCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00205B), Color(0xFF1E3A8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.auto_awesome, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text('Personalized Insight', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            _insightText,
            style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5, fontWeight: FontWeight.w500),
          ),
          if (_wrongAnswers.isNotEmpty) ...[
            const SizedBox(height: 18),
            GestureDetector(
              onTap: () => _handleReviewAnswers(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: const Color(0xFFE0E7FF), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text('Start Review', style: TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.w800, fontSize: 13)),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward, color: Color(0xFF1E3A8A), size: 16),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWrongAnswersSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Missed Questions (${_wrongAnswers.length})',
              style: const TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(12)),
              child: const Text('REVIEW', style: TextStyle(color: Color(0xFFDC2626), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._wrongAnswers.asMap().entries.map((e) => _missedCard(e.key, e.value)),
      ],
    );
  }

  Widget _missedCard(int idx, Map<String, dynamic> answer) {
    final q = idx < questions.length ? questions[idx] : <String, dynamic>{};
    final questionText = answer['question_text']?.toString() ?? (q['text']?.toString() ?? '');
    final correctText = answer['correct_choice_text']?.toString() ?? '';
    final explanation = answer['explanation']?.toString() ?? (q['explanation']?.toString() ?? '');
    final year = q['year']?.toString() ?? 'Recent';
    final subject = q['subject_name']?.toString() ?? exam.subjectName;
    final difficulty = q['difficulty']?.toString() ?? 'General';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFECACA), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 2),
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(color: Color(0xFFFEE2E2), shape: BoxShape.circle),
                child: const Icon(Icons.close, color: Color(0xFFDC2626), size: 12),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      questionText.isNotEmpty ? questionText : 'Question ${idx + 1}',
                      style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w700, height: 1.4),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text('[$year National Exam]', style: const TextStyle(color: Color(0xFF0369A1), fontSize: 10, fontWeight: FontWeight.w800)),
                        Text('[${subject.toUpperCase()}]', style: const TextStyle(color: Color(0xFF224293), fontSize: 10, fontWeight: FontWeight.w800)),
                        Text('[${difficulty.toUpperCase()}]', style: const TextStyle(color: Color(0xFF4B5563), fontSize: 10, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (correctText.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(10)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle, color: Color(0xFF059669), size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Correct Answer', style: TextStyle(color: Color(0xFF059669), fontSize: 11, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 2),
                        Text(correctText, style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (explanation.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFF0F4FF), borderRadius: BorderRadius.circular(10)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_outline, color: Color(0xFF4F46E5), size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Explanation', style: TextStyle(color: Color(0xFF4F46E5), fontSize: 11, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 2),
                        Text(explanation, style: const TextStyle(color: Color(0xFF374151), fontSize: 13, height: 1.4)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _actionBtn(String label, IconData icon, VoidCallback onTap) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB).withAlpha(128),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFF111827), size: 18),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: Color(0xFF111827), fontWeight: FontWeight.w700, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }

  // ── Full Answer Review Sheet ────────────────────────────────────────────────
  void _handleReviewAnswers(BuildContext context) {
    _showAnswerReview(context);
  }

  void _showAnswerReview(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.92,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF9FAFB),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle + header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 16, 8),
                child: Column(
                  children: [
                    Container(
                      width: 40, height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(color: const Color(0xFFD1D5DB), borderRadius: BorderRadius.circular(2)),
                    ),
                    Row(
                      children: [
                        const Expanded(
                          child: Text('Answer Review', style: TextStyle(color: Color(0xFF00205B), fontSize: 18, fontWeight: FontWeight.w900)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Color(0xFF6B7280)),
                          onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
                        ),
                      ],
                    ),
                    // Score summary row
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _chip('✓ $correctCount Correct', const Color(0xFF059669), const Color(0xFFF0FDF4)),
                        const SizedBox(width: 10),
                        _chip('✗ ${totalQuestions - correctCount} Wrong', const Color(0xFFDC2626), const Color(0xFFFEF2F2)),
                        const SizedBox(width: 10),
                        _chip('${score.toInt()}%', const Color(0xFF00205B), const Color(0xFFE0E7FF)),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // All answers list
              Expanded(
                child: ListView.builder(
                  controller: controller,
                  padding: const EdgeInsets.all(16),
                  itemCount: questions.length,
                  itemBuilder: (_, i) {
                    final q = questions[i];
                    final a = i < answers.length ? answers[i] : <String, dynamic>{};
                    final isCorrect = a['is_correct'] == true;
                    final choicesRaw = q['choices'];
                    final choices = choicesRaw is List ? choicesRaw : [];

                    // Find the user selected choice text
                    String selectedText = 'Not answered';
                    String correctChoiceText = '';
                    for (final c in choices) {
                      if (c is Map) {
                        if (c['id'] == a['choice_id']) selectedText = c['text']?.toString() ?? '';
                        if (c['is_correct'] == true) correctChoiceText = c['text']?.toString() ?? '';
                      }
                    }
                    // Fallback from answer object
                    if (correctChoiceText.isEmpty) {
                      correctChoiceText = a['correct_choice_text']?.toString() ?? '';
                    }

                    final explanation = a['explanation']?.toString() ?? q['explanation']?.toString() ?? '';
                    final year = q['year']?.toString() ?? 'Recent';
                    final subject = q['subject_name']?.toString() ?? exam.subjectName;
                    final difficulty = q['difficulty']?.toString() ?? 'General';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isCorrect ? const Color(0xFF86EFAC) : const Color(0xFFFCA5A5),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Q number + status
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: isCorrect ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isCorrect ? Icons.check : Icons.close,
                                  color: isCorrect ? const Color(0xFF059669) : const Color(0xFFDC2626),
                                  size: 14,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Question ${i + 1}',
                                style: const TextStyle(color: Color(0xFF00205B), fontSize: 13, fontWeight: FontWeight.w800),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: isCorrect ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  isCorrect ? 'Correct' : 'Wrong',
                                  style: TextStyle(
                                    color: isCorrect ? const Color(0xFF059669) : const Color(0xFFDC2626),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Text('[$year National Exam]', style: const TextStyle(color: Color(0xFF0369A1), fontSize: 10, fontWeight: FontWeight.w800)),
                              Text('[${subject.toUpperCase()}]', style: const TextStyle(color: Color(0xFF224293), fontSize: 10, fontWeight: FontWeight.w800)),
                              Text('[${difficulty.toUpperCase()}]', style: const TextStyle(color: Color(0xFF4B5563), fontSize: 10, fontWeight: FontWeight.w800)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          // Question text
                          Text(
                            q['text']?.toString() ?? '',
                            style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
                          ),
                          const SizedBox(height: 12),
                          // Your answer
                          _answerRow('Your Answer', selectedText, isCorrect ? const Color(0xFF059669) : const Color(0xFFDC2626)),
                          // Correct answer (only if wrong)
                          if (!isCorrect && correctChoiceText.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            _answerRow('Correct Answer', correctChoiceText, const Color(0xFF059669)),
                          ],
                          // Explanation
                          if (explanation.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: const Color(0xFFF0F4FF), borderRadius: BorderRadius.circular(10)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('💡 Explanation', style: TextStyle(color: Color(0xFF4F46E5), fontSize: 11, fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 4),
                                  Text(explanation, style: const TextStyle(color: Color(0xFF374151), fontSize: 13, height: 1.4)),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _answerRow(String label, String value, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ', style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w800)),
        Expanded(
          child: Text(value, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF3F4F6))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(Icons.home_outlined, 'Home', false, () => context.go('/dashboard')),
          _navItem(Icons.menu_book_rounded, 'Learn', true, () => context.go('/learn')),
          _navItem(Icons.people_outline, 'Community', false, () {}),
          _navItem(Icons.rocket_launch_outlined, 'Future', false, () {}),
          _navItem(Icons.person_outline, 'Profile', false, () {}),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isActive ? const Color(0xFF00205B) : const Color(0xFF9CA3AF), size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? const Color(0xFF00205B) : const Color(0xFF9CA3AF),
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          if (isActive) ...[
            const SizedBox(height: 4),
            Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFF00205B), shape: BoxShape.circle)),
          ]
        ],
      ),
    );
  }
}
