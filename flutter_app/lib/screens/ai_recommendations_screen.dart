import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_theme.dart';
import '../features/revision/providers/session_history_provider.dart';

class AiRecommendationsScreen extends ConsumerStatefulWidget {
  const AiRecommendationsScreen({super.key});

  @override
  ConsumerState<AiRecommendationsScreen> createState() =>
      _AiRecommendationsScreenState();
}

class _AiRecommendationsScreenState
    extends ConsumerState<AiRecommendationsScreen> {
  bool _smartNudges = true;
  bool _dailyRecap = false;

  @override
  Widget build(BuildContext context) {
    // Read history data
    final history = ref.watch(sessionHistoryProvider);
    final notifier = ref.read(sessionHistoryProvider.notifier);

    // Calculate daily progress
    final today = DateTime.now();
    final todaySessions = history.where((s) =>
        s.completedAt.year == today.year &&
        s.completedAt.month == today.month &&
        s.completedAt.day == today.day);

    final totalSecondsToday =
        todaySessions.fold(0, (sum, s) => sum + s.timeSpentSeconds);
    final minutesToday = totalSecondsToday ~/ 60;
    const dailyGoalMins = 20;

    // Find weakest subject/topic for focus card
    String focusTitle = 'Great Job!';
    String focusSubject = 'Keep practicing to find gaps.';
    String focusDesc =
        "You haven't completed enough sessions yet. Complete more revision sessions so we can analyze your performance and suggest areas to focus on.";
    String? focusTopic;

    if (history.isNotEmpty) {
      // Find subject with lowest accuracy
      final acc = notifier.subjectAccuracy;
      if (acc.isNotEmpty) {
        final sorted = acc.entries.toList()
          ..sort((a, b) => a.value.compareTo(b.value));
        final weakestSubject = sorted.first;

        if (weakestSubject.value < 80) {
          focusSubject = weakestSubject.key;
          focusTitle = 'Revisit: $focusSubject';

          // Try to find the exact topic they struggled with recently
          final recentWeakSessions = history
              .where((s) =>
                  s.subject == focusSubject && s.percentageScore < 80)
              .toList()
            ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

          if (recentWeakSessions.isNotEmpty) {
            focusTopic = recentWeakSessions.first.topic;
            focusDesc =
                "We've noticed a gap in your $focusTopic scores in $focusSubject. Let's patch it up today to improve your overall mastery.";
          } else {
            focusDesc =
                "Your overall performance in $focusSubject could use some work. Let's run a quick drill to boost your confidence.";
          }
        } else {
          focusTitle = 'You\'re crushing it!';
          focusDesc =
              "All your subjects are above 80% accuracy! Keep up the amazing work and maintain your streaks.";
        }
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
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
      ),
      body: SingleChildScrollView(
        padding:
            const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Personalized Focus Hero Card ───────────────────────────────
            _PersonalizedFocusCard(
              title: focusTitle,
              description: focusDesc,
              hasAction: focusTopic != null || history.isNotEmpty,
              onTapAction: () {
                context.push('/new-revision');
              },
            ),
            const SizedBox(height: 20),

            // ── Daily Goal Card ──────────────────────────────────────────────
            _DailyGoalCard(
              currentMins: minutesToday,
              goalMins: dailyGoalMins,
            ),
            const SizedBox(height: 20),

            // ── Stats Summary Row ──────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _GridInfoCard(
                    icon: Icons.checklist_rtl_rounded,
                    title: 'Total Sessions',
                    subtitle: '${history.length} completed',
                    iconColor: const Color(0xFF1E3A8A),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _GridInfoCard(
                    icon: Icons.star_border_rounded,
                    title: 'Total XP',
                    subtitle: '${notifier.totalXp} earned',
                    iconColor: const Color(0xFF8B5CF6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Revision Reminders Card ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFEDE9FE)
                    .withOpacity(0.5), // Lavender background
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.notifications_active_outlined,
                          color: Color(0xFF6D28D9), size: 22),
                      SizedBox(width: 8),
                      Text(
                        'Revision Reminders',
                        style: TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Smart Nudges (Gap Detection)',
                        style: TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Switch(
                        value: _smartNudges,
                        activeColor: const Color(0xFF1E3A8A),
                        onChanged: (val) {
                          setState(() {
                            _smartNudges = val;
                          });
                        },
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Daily Recap at 8:00 PM',
                        style: TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Switch(
                        value: _dailyRecap,
                        activeColor: const Color(0xFF1E3A8A),
                        onChanged: (val) {
                          setState(() {
                            _dailyRecap = val;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 100), // Spacing for FAB
          ],
        ),
      ),
    );
  }
}

class _PersonalizedFocusCard extends StatelessWidget {
  final String title;
  final String description;
  final bool hasAction;
  final VoidCallback onTapAction;

  const _PersonalizedFocusCard({
    required this.title,
    required this.description,
    required this.hasAction,
    required this.onTapAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E3A8A), // Deep navy
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3A8A).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -10,
            top: -10,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 80,
              color: Colors.white.withOpacity(0.1),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'AI ANALYSIS',
                style: TextStyle(
                  color: Color(0xFF93C5FD),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: const TextStyle(
                  color: Color(0xFF93C5FD),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              if (hasAction)
                ElevatedButton(
                  onPressed: onTapAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF1E3A8A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Practice Now',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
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

class _DailyGoalCard extends StatelessWidget {
  final int currentMins;
  final int goalMins;

  const _DailyGoalCard({
    required this.currentMins,
    required this.goalMins,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = (currentMins / goalMins).clamp(0.0, 1.0);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFFCCFBF1), // Light green/teal
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.timer_outlined,
                color: Color(0xFF0D9488), size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily goal: $goalMins mins',
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$currentMins mins completed today',
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 4,
              backgroundColor: Colors.grey.shade100,
              valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF0D9488)),
            ),
          ),
        ],
      ),
    );
  }
}

class _GridInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;

  const _GridInfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF111827),
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
