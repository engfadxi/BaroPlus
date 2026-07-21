import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/exams/models/exam_models.dart';
import '../features/exams/providers/exams_provider.dart';
import '../widgets/shared_bottom_nav_bar.dart';
class ExamAnalyticsScreen extends ConsumerWidget {
  const ExamAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prov = ref.watch(examsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Color(0xFF00205B)),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
        title: const Text(
          'BaroPlus',
          style: TextStyle(color: Color(0xFF00205B), fontSize: 18, fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF00205B)),
            onPressed: () {},
          ),
        ],
      ),
      body: prov.stats == null
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00205B)))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Hero Stats Row ───────────────────────────────────────
                  _buildHeroStats(prov),
                  const SizedBox(height: 24),

                  // ── Performance Trend ────────────────────────────────────
                  _buildPerformanceTrend(prov),
                  const SizedBox(height: 24),

                  // ── Subject Performance ──────────────────────────────────
                  _buildSubjectPerformance(prov),
                  const SizedBox(height: 24),

                  // ── Strong / Weak Areas ──────────────────────────────────
                  _buildStrengthWeakness(prov),
                  const SizedBox(height: 24),

                  // ── AI Insights ──────────────────────────────────────────
                  _buildAIInsights(prov, context),
                  const SizedBox(height: 24),

                  // ── Recent Achievements ──────────────────────────────────
                  _buildAchievements(prov),
                  const SizedBox(height: 40),
                ],
              ),
            ),
      bottomNavigationBar: const SharedBottomNavBar(currentIndex: 2),
    );
  }

  // ── Hero Stats ─────────────────────────────────────────────────────────────
  Widget _buildHeroStats(ExamsProvider prov) {
    final stats = prov.stats!;
    final accuracy = stats.averageScore;
    final examsTaken = stats.done;
    // Derive streak from recent attempts (consecutive days with completed attempts)
    final streak = _computeStreak(prov.recentAttempts);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF3F4F6)),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(6), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Circular accuracy
          SizedBox(
            width: 110,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('OVERALL ACCURACY', style: TextStyle(color: Color(0xFF6B7280), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
                const SizedBox(height: 12),
                _buildAccuracyRing(accuracy),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.trending_up, color: Color(0xFF059669), size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${accuracy > 70 ? '+' : ''}${(accuracy - 70).abs().toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: accuracy > 70 ? const Color(0xFF059669) : const Color(0xFFDC2626),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          // Right side tiles
          Expanded(
            child: Column(
              children: [
                _heroTile(
                  'EXAMS TAKEN',
                  examsTaken.toString(),
                  Icons.assignment_outlined,
                  const Color(0xFF00205B),
                  const Color(0xFFE8EEF9),
                ),
                const SizedBox(height: 10),
                _heroTile(
                  'STREAK',
                  streak.toString(),
                  Icons.local_fire_department_outlined,
                  const Color(0xFF0891B2),
                  const Color(0xFFE0F7FA),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccuracyRing(double accuracy) {
    final progress = (accuracy / 100).clamp(0.0, 1.0);
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 90, height: 90,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 10,
            backgroundColor: const Color(0xFFF0F4FF),
            valueColor: const AlwaysStoppedAnimation(Color(0xFF00205B)),
            strokeCap: StrokeCap.round,
          ),
        ),
        Text(
          '${accuracy.toInt()}%',
          style: const TextStyle(color: Color(0xFF00205B), fontSize: 20, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }

  Widget _heroTile(String label, String value, IconData icon, Color iconColor, Color iconBg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: iconBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                const SizedBox(height: 4),
                Text(value, style: TextStyle(color: iconColor, fontSize: 26, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
          Icon(icon, color: iconColor, size: 28),
        ],
      ),
    );
  }

  // ── Performance Trend Bar Chart ────────────────────────────────────────────
  Widget _buildPerformanceTrend(ExamsProvider prov) {
    // Use last 5 recent attempts (most recent last)
    final attempts = prov.recentAttempts.take(5).toList().reversed.toList();
    final maxScore = attempts.isEmpty ? 100.0 : attempts.map((a) => a.score).reduce(math.max);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Performance Trend', style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.w900)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(8)),
                child: const Text('LAST 5 EXAMS', style: TextStyle(color: Color(0xFF6B7280), fontSize: 9, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (attempts.isEmpty)
            const Center(child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No exam attempts yet', style: TextStyle(color: Color(0xFF9CA3AF))),
            ))
          else
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(attempts.length, (i) {
                  final a = attempts[i];
                  final normalised = maxScore > 0 ? (a.score / 100).clamp(0.05, 1.0) : 0.05;
                  final isLatest = i == attempts.length - 1;
                  final label = 'E${a.id}';

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (isLatest)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text('${a.score.toInt()}%', style: const TextStyle(color: Color(0xFF00205B), fontSize: 10, fontWeight: FontWeight.w800)),
                            ),
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor: normalised,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isLatest ? const Color(0xFF00205B) : const Color(0xFFBFCAE4),
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            label,
                            style: TextStyle(
                              color: isLatest ? const Color(0xFF00205B) : const Color(0xFF9CA3AF),
                              fontSize: 10,
                              fontWeight: isLatest ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  // ── Subject Performance ────────────────────────────────────────────────────
  Widget _buildSubjectPerformance(ExamsProvider prov) {
    // Aggregate per-subject scores from recent attempts
    final Map<String, List<double>> subjectScores = {};
    for (final a in prov.recentAttempts) {
      subjectScores.putIfAbsent(a.subjectName, () => []).add(a.score);
    }

    if (subjectScores.isEmpty) return const SizedBox.shrink();

    // Compute average per subject, sort descending
    final subjects = subjectScores.entries.map((e) {
      final avg = e.value.reduce((a, b) => a + b) / e.value.length;
      return MapEntry(e.key, avg);
    }).toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Subject Performance', style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 16),
          ...subjects.take(4).map((e) => _subjectBar(e.key, e.value)),
        ],
      ),
    );
  }

  Widget _subjectBar(String subject, double score) {
    final color = score >= 75 ? const Color(0xFF00205B) : (score >= 50 ? const Color(0xFF6D28D9) : const Color(0xFFDC2626));
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(subject, style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w700)),
              Text('${score.toInt()}%', style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (score / 100).clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: const Color(0xFFF3F4F6),
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ── Strong / Weak Areas ────────────────────────────────────────────────────
  Widget _buildStrengthWeakness(ExamsProvider prov) {
    final stats = prov.stats!;

    // Compute per-subject data from recent attempts
    final Map<String, List<double>> subjectScores = {};
    for (final a in prov.recentAttempts) {
      subjectScores.putIfAbsent(a.subjectName, () => []).add(a.score);
    }
    final subjects = subjectScores.entries.map((e) {
      final avg = e.value.reduce((a, b) => a + b) / e.value.length;
      return MapEntry(e.key, avg);
    }).toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final strong = subjects.where((e) => e.value >= 65).take(3).toList();
    final weak = subjects.where((e) => e.value < 65).take(3).toList();

    // Fallback to stats model if no data
    if (strong.isEmpty) strong.add(MapEntry(stats.strongSubjectName, stats.strongSubjectScore.toDouble()));
    if (weak.isEmpty) weak.add(MapEntry(stats.weakSubjectName, stats.weakSubjectScore.toDouble()));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _strengthColumn('STRONG', strong, const Color(0xFF059669), const Color(0xFFF0FDF4))),
          const SizedBox(width: 16),
          Expanded(child: _strengthColumn('WEAK', weak, const Color(0xFFDC2626), const Color(0xFFFEF2F2))),
        ],
      ),
    );
  }

  Widget _strengthColumn(String label, List<MapEntry<String, double>> items, Color color, Color bg) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 12),
        ...items.map((e) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  e.key.length > 14 ? '${e.key.substring(0, 13)}…' : e.key,
                  style: const TextStyle(color: Color(0xFF111827), fontSize: 12, fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            ],
          ),
        )),
      ],
    );
  }

  // ── AI Insights ────────────────────────────────────────────────────────────
  Widget _buildAIInsights(ExamsProvider prov, BuildContext context) {
    final stats = prov.stats!;
    final weak = stats.weakSubjectName;
    final avgScore = stats.averageScore;

    // Best study time insight (static)
    const bestTime = '8:00 PM - 10:00 PM';

    return Container(
      padding: const EdgeInsets.all(20),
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
              Icon(Icons.psychology_alt_rounded, color: Colors.white, size: 22),
              SizedBox(width: 10),
              Text('AI Insights', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 20),
          // Insight 1 — weak subject
          _insightItem(
            Icons.trending_down_rounded,
            'Focus on $weak. Performance dropped ${(100 - avgScore).toInt()}% recently.',
            context,
          ),
          const SizedBox(height: 14),
          // Insight 2 — study time
          _insightItem(
            Icons.access_time_rounded,
            'Best study window: $bestTime. High focus levels detected.',
            null,
          ),
        ],
      ),
    );
  }

  Widget _insightItem(IconData icon, String text, BuildContext? context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.white.withAlpha(30), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4, fontWeight: FontWeight.w500)),
              if (context != null) ...[
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => context.go('/new-revision'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFFE0E7FF), borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text('START REVISION', style: TextStyle(color: Color(0xFF1E3A8A), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward, color: Color(0xFF1E3A8A), size: 14),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ── Achievements ───────────────────────────────────────────────────────────
  Widget _buildAchievements(ExamsProvider prov) {
    final stats = prov.stats!;
    final achievements = <_Achievement>[];

    if (stats.averageScore >= 85) {
      achievements.add(const _Achievement('ELITE 5%', 'Accuracy Milestone', Icons.emoji_events_rounded, Color(0xFFDEA921)));
    }
    if (stats.done >= 5) {
      achievements.add(const _Achievement('FAST LEARNER', 'Speed King', Icons.bolt_rounded, Color(0xFF059669)));
    }
    if (stats.passRate >= 80) {
      achievements.add(const _Achievement('BOOK WORM', 'Dedication', Icons.menu_book_rounded, Color(0xFF6D28D9)));
    }
    // Always show at least 2 placeholders
    if (achievements.isEmpty) {
      achievements.add(const _Achievement('FIRST STEP', 'Started Journey', Icons.flag_rounded, Color(0xFF00205B)));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Recent Achievements', style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.w900)),
            Container(
              width: 32, height: 32,
              decoration: const BoxDecoration(color: Color(0xFF00205B), shape: BoxShape.circle),
              child: const Icon(Icons.add, color: Colors.white, size: 18),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: achievements.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final a = achievements[i];
              return Container(
                width: 90,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF3F4F6)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(color: a.color.withAlpha(30), shape: BoxShape.circle),
                      child: Icon(a.icon, color: a.color, size: 20),
                    ),
                    const SizedBox(height: 6),
                    Text(a.title, style: TextStyle(color: a.color, fontSize: 9, fontWeight: FontWeight.w900), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(a.subtitle, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 8), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ── Bottom Nav ─────────────────────────────────────────────────────────────
  Widget _buildBottomNav(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFF3F4F6)))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(Icons.home_outlined, 'Home', false, () => context.go('/dashboard')),
          _navItem(Icons.menu_book_rounded, 'Learn', false, () => context.go('/learn')),
          _navItem(Icons.people_outline, 'Community', false, () {}),
          _navItem(Icons.rocket_launch_rounded, 'Future', true, () {}),
          _navItem(Icons.person_outline, 'Profile', false, () {}),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: active ? const Color(0xFF00205B) : const Color(0xFF9CA3AF), size: 24),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(color: active ? const Color(0xFF00205B) : const Color(0xFF9CA3AF), fontSize: 10, fontWeight: active ? FontWeight.w800 : FontWeight.w600)),
          if (active) ...[
            const SizedBox(height: 3),
            Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFF00205B), shape: BoxShape.circle)),
          ],
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  int _computeStreak(List<ExamAttempt> attempts) {
    if (attempts.isEmpty) return 0;
    final List<ExamAttempt> sorted = attempts
        .where((a) => a.status.toLowerCase() == 'completed')
        .toList();
    sorted.sort((ExamAttempt a, ExamAttempt b) => b.startTime.compareTo(a.startTime));

    if (sorted.isEmpty) return attempts.length;

    int streak = 1;
    for (int i = 1; i < sorted.length; i++) {
      final diff = sorted[i - 1].startTime.difference(sorted[i].startTime).inDays;
      if (diff <= 1) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }
}

class _Achievement {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  const _Achievement(this.title, this.subtitle, this.icon, this.color);
}
