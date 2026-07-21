import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_theme.dart';
import '../features/revision/providers/session_history_provider.dart';

class RevisionResultsScreen extends ConsumerWidget {
  const RevisionResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(sessionHistoryProvider);
    final session = history.isNotEmpty ? history.first : null;

    // If no session data, show a fallback
    if (session == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FE),
        appBar: _buildAppBar(context),
        body: const Center(
          child: Text('No session data found.'),
        ),
      );
    }

    final accuracy = session.accuracy;
    final score = session.percentageScore;
    final xp = session.xpEarned;
    final totalQ = session.totalQuestions;
    final correct = session.correctAnswers;
    final wrong = totalQ - correct;

    // Dynamic badge logic
    String badgeTitle;
    String badgeDesc;
    if (score >= 90) {
      badgeTitle = '${session.subject} Champion';
      badgeDesc = 'You scored $score% — outstanding mastery in ${session.topic}!';
    } else if (score >= 70) {
      badgeTitle = '${session.subject} Achiever';
      badgeDesc = 'Great job! $correct out of $totalQ correct in ${session.topic}.';
    } else {
      badgeTitle = 'Keep Practicing';
      badgeDesc = 'You got $correct/$totalQ right. Review the explanations to improve!';
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Hero Icon ─────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: score >= 70
                    ? const Color(0xFFA5F3FC)
                    : const Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                score >= 90
                    ? Icons.emoji_events_rounded
                    : score >= 70
                        ? Icons.auto_awesome_rounded
                        : Icons.refresh_rounded,
                color: score >= 70
                    ? const Color(0xFF0891B2)
                    : const Color(0xFFEF4444),
                size: 32,
              ),
            ),
            const SizedBox(height: 20),

            // ── Title ─────────────────────────────────────────────────────
            const Text(
              'Session Complete!',
              style: TextStyle(
                color: Color(0xFF111827),
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${session.topic} • ${session.subject}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 32),

            // ── Accuracy Ring ─────────────────────────────────────────────
            SizedBox(
              width: 180,
              height: 180,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 170,
                    height: 170,
                    child: CircularProgressIndicator(
                      value: accuracy,
                      strokeWidth: 16,
                      backgroundColor: const Color(0xFFF3F4F6),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        score >= 70
                            ? const Color(0xFF1E3A8A)
                            : const Color(0xFFEF4444),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$score%',
                        style: TextStyle(
                          color: score >= 70
                              ? const Color(0xFF1E3A8A)
                              : const Color(0xFFEF4444),
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'ACCURACY',
                        style: TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // ── Stats Row ─────────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _MiniMetricCard(
                    icon: Icons.stars_rounded,
                    label: 'XP EARNED',
                    value: '+$xp',
                    valueColor: const Color(0xFF1E3A8A),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MiniMetricCard(
                    icon: Icons.timer_outlined,
                    label: 'TIME',
                    value: session.formattedTime,
                    valueColor: const Color(0xFF0D9488),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MiniMetricCard(
                    icon: Icons.check_circle_outline_rounded,
                    label: 'CORRECT',
                    value: '$correct/$totalQ',
                    valueColor: const Color(0xFF10B981),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // ── Answer Breakdown ─────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ANSWER BREAKDOWN',
                    style: TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _BreakdownStat(
                        label: 'Correct',
                        value: correct,
                        color: const Color(0xFF10B981),
                        icon: Icons.check_circle,
                      ),
                      const SizedBox(width: 12),
                      _BreakdownStat(
                        label: 'Wrong',
                        value: wrong,
                        color: const Color(0xFFEF4444),
                        icon: Icons.cancel,
                      ),
                      const SizedBox(width: 12),
                      _BreakdownStat(
                        label: 'Total',
                        value: totalQ,
                        color: const Color(0xFF1E3A8A),
                        icon: Icons.quiz_outlined,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Visual score bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Row(
                      children: [
                        if (correct > 0)
                          Flexible(
                            flex: correct,
                            child: Container(
                              height: 12,
                              color: const Color(0xFF10B981),
                            ),
                          ),
                        if (wrong > 0)
                          Flexible(
                            flex: wrong,
                            child: Container(
                              height: 12,
                              color: const Color(0xFFEF4444),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Wrong Answers Review ──────────────────────────────────────
            if (session.answers.any((a) => !a.isCorrect)) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: const Text(
                  'REVIEW MISTAKES',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.3,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...session.answers
                  .where((a) => !a.isCorrect)
                  .map((a) => _MistakeCard(answer: a)),
              const SizedBox(height: 16),
            ],

            // ── Badge Card ────────────────────────────────────────────────
            Align(
              alignment: Alignment.centerLeft,
              child: const Text(
                'YOUR RESULT',
                style: TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: score >= 70
                    ? const Color(0xFF1E3A8A)
                    : const Color(0xFFF97316),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: (score >= 70
                            ? const Color(0xFF1E3A8A)
                            : const Color(0xFFF97316))
                        .withOpacity(0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      score >= 70
                          ? Icons.school_outlined
                          : Icons.trending_up_rounded,
                      color: score >= 70
                          ? const Color(0xFF1E3A8A)
                          : const Color(0xFFF97316),
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          badgeTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          badgeDesc,
                          style: const TextStyle(
                            color: Color(0xFF93C5FD),
                            fontSize: 13,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ── Action Buttons ────────────────────────────────────────────
            ElevatedButton.icon(
              onPressed: () => context.go('/learn'),
              icon: const Icon(Icons.done_all_rounded,
                  color: Colors.white, size: 20),
              label: const Text(
                'Done',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A8A),
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => context.push('/revision-analytics'),
              icon: const Icon(Icons.bar_chart_rounded,
                  color: Color(0xFF1E3A8A), size: 20),
              label: const Text(
                'View Analytics',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A8A)),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE5E7EB),
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFF8F9FE),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF111827), size: 20),
        onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
      ),
      title: const Text(
        'BaroPlus',
        style: TextStyle(
          color: BaroTheme.primaryNavy,
          fontWeight: FontWeight.w900,
          fontSize: 22,
        ),
      ),
      centerTitle: true,
    );
  }
}

class _MiniMetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color valueColor;

  const _MiniMetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: valueColor, size: 20),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF9CA3AF),
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownStat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;

  const _BreakdownStat({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(
              '$value',
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: color.withOpacity(0.7),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MistakeCard extends StatelessWidget {
  final SessionAnswer answer;

  const _MistakeCard({required this.answer});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            answer.questionText,
            style: const TextStyle(
              color: Color(0xFF111827),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.cancel, color: Color(0xFFEF4444), size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Your answer: ${answer.selectedAnswer}',
                  style: const TextStyle(
                    color: Color(0xFFEF4444),
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.check_circle,
                  color: Color(0xFF10B981), size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Correct: ${answer.correctAnswer}',
                  style: const TextStyle(
                    color: Color(0xFF10B981),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
