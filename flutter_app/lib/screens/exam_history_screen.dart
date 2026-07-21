import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/exams/models/exam_models.dart';
import '../features/exams/providers/exams_provider.dart';
import '../widgets/shared_bottom_nav_bar.dart';

class ExamHistoryScreen extends ConsumerStatefulWidget {
  const ExamHistoryScreen({super.key});

  @override
  ConsumerState<ExamHistoryScreen> createState() => _ExamHistoryScreenState();
}

class _ExamHistoryScreenState extends ConsumerState<ExamHistoryScreen> {
  String _selectedSubject = 'All';

  @override
  Widget build(BuildContext context) {
    final prov = ref.watch(examsProvider);
    final attempts = prov.recentAttempts
        .where((a) => a.status.toLowerCase() == 'completed')
        .toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));

    final subjects = ['All', ...attempts.map((a) => a.subjectName).toSet()];
    final filteredAttempts = _selectedSubject == 'All'
        ? attempts
        : attempts.where((a) => a.subjectName == _selectedSubject).toList();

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
      body: prov.isLoadingStats || prov.isLoadingRecent
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00205B)))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeroCard(prov, attempts),
                  const SizedBox(height: 24),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Exam History', style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.w900)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: const Color(0xFFE8EEF9), borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          children: const [
                            Icon(Icons.tune_rounded, color: Color(0xFF6B8CC2), size: 14),
                            SizedBox(width: 6),
                            Text('ALL SUBJECTS', style: TextStyle(color: Color(0xFF6B8CC2), fontSize: 9, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Filter Pills
                  SizedBox(
                    height: 32,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: subjects.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final subject = subjects[i];
                        final isSelected = _selectedSubject == subject;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedSubject = subject),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF00205B) : const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              subject,
                              style: TextStyle(
                                color: isSelected ? Colors.white : const Color(0xFF6B7280),
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // History List
                  if (filteredAttempts.isEmpty)
                    const Center(child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Text('No completed exams found.', style: TextStyle(color: Color(0xFF9CA3AF))),
                    ))
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredAttempts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (_, i) => _buildHistoryCard(filteredAttempts[i], attempts),
                    ),
                  
                  const SizedBox(height: 32),
                  _buildWeeklyInsight(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: const Color(0xFF00205B),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: const SharedBottomNavBar(currentIndex: 2),
    );
  }

  Widget _buildHeroCard(ExamsProvider prov, List<ExamAttempt> attempts) {
    int streak = _computeStreak(attempts);
    int xp = (prov.stats?.done ?? 0) * 150 + 200; // Mock derived XP

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF00205B),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: const Color(0xFF00205B).withAlpha(50), blurRadius: 16, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ACADEMIC MOMENTUM', style: TextStyle(color: Color(0xFF8BA5D4), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.white.withAlpha(20), borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.local_fire_department_rounded, color: Color(0xFF93C5FD), size: 24),
                      ),
                      const SizedBox(width: 14),
                      Text('$streak Days', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, height: 1)),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: Colors.white.withAlpha(15), borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('XP EARNED', style: TextStyle(color: Color(0xFF8BA5D4), fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                    const SizedBox(height: 2),
                    Text(xp.toString(), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Icon(Icons.stars_rounded, color: Color(0xFF93C5FD), size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "You're in the top 5% of scholars this month!",
                  style: TextStyle(color: Colors.white.withAlpha(220), fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(ExamAttempt attempt, List<ExamAttempt> allAttempts) {
    // Determine icon based on subject
    IconData subjectIcon = Icons.functions_rounded;
    Color iconBg = const Color(0xFFA5F3FC);
    Color iconColor = const Color(0xFF0891B2);

    final subj = attempt.subjectName.toLowerCase();
    if (subj.contains('physics') || subj.contains('science')) {
      subjectIcon = Icons.science_rounded;
      iconBg = const Color(0xFFE9D5FF);
      iconColor = const Color(0xFF7E22CE);
    } else if (subj.contains('history') || subj.contains('geo')) {
      subjectIcon = Icons.public_rounded;
      iconBg = const Color(0xFFCCFBF1);
      iconColor = const Color(0xFF0F766E);
    } else if (subj.contains('chem')) {
      subjectIcon = Icons.science_outlined;
      iconBg = const Color(0xFFE9D5FF);
      iconColor = const Color(0xFF7E22CE);
    }

    // Trend calculation
    final subjAttempts = allAttempts.where((a) => a.subjectName == attempt.subjectName).toList().reversed.toList();
    double prevScore = attempt.score;
    final idx = subjAttempts.indexWhere((a) => a.id == attempt.id);
    if (idx > 0) {
      prevScore = subjAttempts[idx - 1].score;
    }
    final diff = attempt.score - prevScore;
    final isUp = diff >= 0;
    
    // Last 6 bars for this subject
    final barsData = subjAttempts.map((e) => e.score).toList();
    final recentBars = barsData.length > 6 ? barsData.sublist(barsData.length - 6) : barsData;
    while (recentBars.length < 6) {
      recentBars.insert(0, 0.0); // pad with empty
    }

    // Average determination
    final avg = barsData.isEmpty ? 50.0 : barsData.reduce((a, b) => a + b) / barsData.length;
    String trendLabel = attempt.score >= avg ? 'ABOVE AVERAGE' : 'BELOW AVERAGE';
    if (attempt.score > avg + 10) trendLabel = 'RECOVERY PEAK';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
                child: Icon(subjectIcon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(attempt.examTitle, style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                      '${_formatDate(attempt.startTime)} • ${_formatTime(attempt.startTime)}',
                      style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${attempt.score.toInt()}%', style: const TextStyle(color: Color(0xFF00205B), fontSize: 20, fontWeight: FontWeight.w900)),
                  if (diff != 0) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded, color: isUp ? const Color(0xFF059669) : const Color(0xFFDC2626), size: 12),
                        const SizedBox(width: 4),
                        Text('${isUp ? '+' : ''}${diff.toStringAsFixed(1)}%', style: TextStyle(color: isUp ? const Color(0xFF059669) : const Color(0xFFDC2626), fontSize: 9, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFF3F4F6))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('PERFORMANCE TREND', style: TextStyle(color: Color(0xFF6B7280), fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                    Row(
                      children: [
                        Icon(Icons.circle, size: 6, color: attempt.score >= avg ? const Color(0xFF00205B) : const Color(0xFF9CA3AF)),
                        const SizedBox(width: 4),
                        Text(trendLabel, style: const TextStyle(color: Color(0xFF111827), fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 32,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(recentBars.length, (index) {
                      final val = recentBars[index];
                      final isCurrent = index == recentBars.length - 1;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: FractionallySizedBox(
                            heightFactor: val > 0 ? (val / 100).clamp(0.1, 1.0) : 0.1,
                            child: Container(
                              decoration: BoxDecoration(
                                color: isCurrent ? const Color(0xFF00205B) : const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyInsight() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF3F4F6), style: BorderStyle.solid, width: 2),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFF0F4FF), borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.auto_graph_rounded, color: Color(0xFF00205B), size: 28),
          ),
          const SizedBox(height: 16),
          const Text('Weekly Insight', style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const Text(
            'Your average score has increased by 4% since last month. Keep up the consistent prep!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF6B7280), fontSize: 12, height: 1.5, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 100,
                height: 32,
                child: Stack(
                  children: [
                    Positioned(left: 0, child: _avatarMock(const Color(0xFFD1FAE5))),
                    Positioned(left: 20, child: _avatarMock(const Color(0xFFFEE2E2))),
                    Positioned(left: 40, child: _avatarMock(const Color(0xFFFEF3C7))),
                    Positioned(left: 60, child: _avatarMock(const Color(0xFF00205B), text: '+12')),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('JOINED BY 12 PEERS IN YOUR LEAGUE', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
        ],
      ),
    );
  }

  Widget _avatarMock(Color color, {String? text}) {
    return Container(
      width: 32, height: 32,
      decoration: BoxDecoration(
        color: color, shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      alignment: Alignment.center,
      child: text != null
          ? Text(text, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800))
          : const Icon(Icons.person, color: Colors.black12, size: 16),
    );
  }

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
          _navItem(Icons.rocket_launch_rounded, 'Future', false, () {}),
          _navItem(Icons.person_outline, 'Profile', true, () {}),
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

  int _computeStreak(List<ExamAttempt> sortedCompletedAttempts) {
    if (sortedCompletedAttempts.isEmpty) return 0;
    int streak = 1;
    for (int i = 1; i < sortedCompletedAttempts.length; i++) {
      final diff = sortedCompletedAttempts[i - 1].startTime.difference(sortedCompletedAttempts[i].startTime).inDays;
      if (diff <= 1) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
