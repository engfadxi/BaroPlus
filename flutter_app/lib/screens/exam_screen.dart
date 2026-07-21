import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_theme.dart';
import '../widgets/shared_bottom_nav_bar.dart';
import '../features/exams/providers/exams_provider.dart';
import '../features/exams/models/exam_models.dart';

class ExamScreen extends ConsumerStatefulWidget {
  const ExamScreen({super.key});

  @override
  ConsumerState<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends ConsumerState<ExamScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.read(examsProvider.notifier).fetchActiveAttempt();
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeAttempt = ref.watch(examsProvider).activeAttempt;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FE),
        elevation: 0,

        title: const Text(
          'BaroPlus',
          style: TextStyle(
            color: BaroTheme.primaryNavy,
            fontWeight: FontWeight.w900,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications_none_rounded, color: Color(0xFF111827), size: 28),
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                      border: Border.fromBorderSide(BorderSide(color: Colors.white, width: 2)),
                    ),
                  ),
                ),
              ],
            ),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            const Text(
              'Ready for your next\nchallenge?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Color(0xFF111827),
                height: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Welcome back, Alex. Your last session showed\ngreat progress in Quantum Physics.',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF6B7280),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),

            // ── Search Bar ────────────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
                    ),
                    child: const TextField(
                      decoration: InputDecoration(
                        hintText: 'Search exams or subjects...',
                        hintStyle: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                        prefixIcon: Icon(Icons.search, color: Color(0xFF9CA3AF), size: 20),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
                  ),
                  child: const Icon(Icons.tune, color: Color(0xFF4B5563), size: 20),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Stats Row ─────────────────────────────────────────────────────
            Row(
              children: const [
                Expanded(child: _StatCard(label: 'EXAMS', value: '42')),
                SizedBox(width: 12),
                Expanded(child: _StatCard(label: 'AVG SCORE', value: '88%')),
                SizedBox(width: 12),
                Expanded(child: _StatCard(label: 'RANK', value: '#12')),
              ],
            ),
            const SizedBox(height: 32),

            // ── Quick Actions ─────────────────────────────────────────────────
            const _SectionHeader(title: 'QUICK ACTIONS'),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _QuickActionCard(
                  icon: Icons.power_settings_new,
                  label: 'Start Mock Exam',
                  isPrimary: true,
                  onTap: () => context.push('/smart-exams'),
                ),
                _QuickActionCard(
                  icon: Icons.library_books_outlined,
                  label: 'Past Papers',
                  onTap: () => context.push('/past-exams'),
                ),
                _QuickActionCard(
                  icon: Icons.history,
                  label: 'Exam History',
                  onTap: () => context.push('/smart-exam-history'),
                ),
                _QuickActionCard(
                  icon: Icons.emoji_events_outlined,
                  label: 'Leaderboard',
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 32),

            // ── In Progress ───────────────────────────────────────────────────
            _InProgressCard(attempt: activeAttempt),
            const SizedBox(height: 24),

            // ── Smart Mock Exam ───────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2E4C9D), Color(0xFF1E3A8A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text('AI POWERED', style: TextStyle(color: Color(0xFF1E3A8A), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                      ),
                      const SizedBox(width: 12),
                      Text('Personalized for you', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Smart Mock Exam', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('MCQS', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                            const SizedBox(height: 4),
                            const Text('50', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 30, color: Colors.white.withOpacity(0.2)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('DURATION', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                            const SizedBox(height: 4),
                            const Text('60m', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 30, color: Colors.white.withOpacity(0.2)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('DIFFICULTY', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                            const SizedBox(height: 4),
                            const Text('Hard', style: TextStyle(color: const Color(0xFF93C5FD), fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => context.push('/smart-exams'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1E3A8A),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text('Launch Assessment', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded, size: 18),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ── Upcoming Scheduled ────────────────────────────────────────────
            const _SectionHeader(title: 'UPCOMING SCHEDULED'),
            const SizedBox(height: 16),
            const _ScheduleCard(date: 'OCT', day: '14', title: 'National Math Olympiad', time: 'Starts in 5 days • 10:00 AM'),
            const SizedBox(height: 12),
            const _ScheduleCard(date: 'OCT', day: '18', title: 'World Literature Review', time: 'Starts in 7 days • 02:30 PM'),
            const SizedBox(height: 32),

            // ── Focus Subjects ────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const _SectionHeader(title: 'FOCUS SUBJECTS'),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(12)),
                  child: const Text('VIEW ALL', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.1, color: Color(0xFF4B5563))),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 160,
              child: ListView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                children: const [
                  _FocusSubjectCard(title: 'Mathematics', mastery: 82, color: Color(0xFF3B82F6), icon: Icons.calculate_outlined),
                  SizedBox(width: 16),
                  _FocusSubjectCard(title: 'Physics', mastery: 75, color: Color(0xFFC084FC), icon: Icons.rocket_launch_outlined),
                  SizedBox(width: 16),
                  _FocusSubjectCard(title: 'Chemistry', mastery: 65, color: Color(0xFFF59E0B), icon: Icons.science_outlined),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ── Learning Insights ─────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: const Color(0xFFF8F9FE), borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.insights_rounded, color: Color(0xFF1E3A8A), size: 18),
                      ),
                      const SizedBox(width: 12),
                      const Text('Learning Insights', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF111827))),
                      const Spacer(),
                      const Text('UPDATED 1H AGO', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.1, color: Color(0xFF1E3A8A))),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(color: const Color(0xFFD1FAE5).withOpacity(0.5), borderRadius: BorderRadius.circular(8)),
                          child: Row(
                            children: const [
                              Icon(Icons.arrow_upward_rounded, color: Color(0xFF059669), size: 14),
                              SizedBox(width: 6),
                              Expanded(child: Text('STRONG:\nALGEBRA', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF059669), letterSpacing: 0.5))),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(color: const Color(0xFFFEF3C7).withOpacity(0.5), borderRadius: BorderRadius.circular(8)),
                          child: Row(
                            children: const [
                              Icon(Icons.arrow_downward_rounded, color: Color(0xFFD97706), size: 14),
                              SizedBox(width: 6),
                              Expanded(child: Text('WEAK:\nTHERMO', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFD97706), letterSpacing: 0.5))),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('Goal Progress', style: TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
                      Text('72%', style: TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Stack(
                    children: [
                      Container(height: 8, decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(4))),
                      FractionallySizedBox(widthFactor: 0.72, child: Container(height: 8, decoration: BoxDecoration(color: const Color(0xFF1E3A8A), borderRadius: BorderRadius.circular(4)))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Daily Insight ─────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF5B21B6), Color(0xFF4C1D95)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.lightbulb, color: Color(0xFFC4B5FD), size: 18),
                      SizedBox(width: 8),
                      Text('DAILY INSIGHT', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Time Management', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Spend no more than 1.5 minutes per MCQ.\nIf a question is too difficult, flag it and\nmove on. Return to flags only at the end.', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13, height: 1.5)),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ── Recent Results ────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                _SectionHeader(title: 'RECENT RESULTS'),
                Text('HISTORY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.1, color: Color(0xFF1E3A8A))),
              ],
            ),
            const SizedBox(height: 16),
            const _ResultCard(title: 'Advanced Algebra', date: 'Oct 24, 2023 • 45 mins', score: '82%', color: Color(0xFF10B981)),
            const SizedBox(height: 12),
            const _ResultCard(title: 'Statistics Intro', date: 'Oct 23, 2023 • 1h 30m', score: '94%', color: Color(0xFF10B981)),
            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: const SharedBottomNavBar(currentIndex: 2),
    );
  }
}

// ── In Progress Card (real data from backend) ─────────────────────────────────

class _InProgressCard extends StatelessWidget {
  final ExamAttempt? attempt;
  const _InProgressCard({required this.attempt});

  @override
  Widget build(BuildContext context) {
    final title = attempt?.examTitle ?? 'Smart Exam';
    final subtitle = attempt?.subjectName ?? 'Continue your last Smart Exam session';
    final completed = attempt?.questionsCompleted ?? 0;
    final total = attempt?.totalQuestions ?? 0;
    final progress = total > 0 ? completed / total : 0.0;
    final hasRealAttempt = attempt != null && total > 0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: BaroTheme.primaryNavy,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: BaroTheme.primaryNavy.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.circle, color: Color(0xFF60A5FA), size: 6),
                    SizedBox(width: 6),
                    Text('IN PROGRESS', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.timer_outlined, color: Colors.white, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
          const SizedBox(height: 20),
          if (hasRealAttempt) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('PROGRESS', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                Text('$completed / $total QUESTIONS', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              ],
            ),
            const SizedBox(height: 8),
            Stack(
              children: [
                Container(height: 6, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(3))),
                FractionallySizedBox(
                  widthFactor: progress.clamp(0.0, 1.0),
                  child: Container(height: 6, decoration: BoxDecoration(color: const Color(0xFF60A5FA), borderRadius: BorderRadius.circular(3))),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ] else ...[
            const SizedBox(height: 4),
          ],
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => context.push('/smart-exams'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: BaroTheme.primaryNavy,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text('Resume Exam', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared Widgets ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Color(0xFF6B7280),
        letterSpacing: 1.5,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 1.1)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF111827))),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isPrimary;
  final VoidCallback onTap;

  const _QuickActionCard({required this.icon, required this.label, this.isPrimary = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: isPrimary ? BaroTheme.primaryNavy : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isPrimary ? Colors.transparent : const Color(0xFFF3F4F6), width: 1.5),
          boxShadow: isPrimary ? [BoxShadow(color: BaroTheme.primaryNavy.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))] : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isPrimary ? Colors.white : const Color(0xFF1E3A8A), size: 28),
            const SizedBox(height: 12),
            Text(label, style: TextStyle(color: isPrimary ? Colors.white : const Color(0xFF111827), fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final String date;
  final String day;
  final String title;
  final String time;

  const _ScheduleCard({required this.date, required this.day, required this.title, required this.time});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(color: const Color(0xFFF5F3FF), borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                Text(date, style: const TextStyle(color: Color(0xFF6D28D9), fontSize: 10, fontWeight: FontWeight.bold)),
                Text(day, style: const TextStyle(color: Color(0xFF6D28D9), fontSize: 18, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.schedule, color: Color(0xFF9CA3AF), size: 12),
                    const SizedBox(width: 4),
                    Text(time, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.calendar_today_outlined, color: Color(0xFFD1D5DB), size: 20),
        ],
      ),
    );
  }
}

class _FocusSubjectCard extends StatelessWidget {
  final String title;
  final int mastery;
  final Color color;
  final IconData icon;

  const _FocusSubjectCard({required this.title, required this.mastery, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 24),
          ),
          const Spacer(),
          Text(title, style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Stack(
            children: [
              Container(height: 4, decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(2))),
              FractionallySizedBox(widthFactor: mastery / 100, child: Container(height: 4, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)))),
            ],
          ),
          const SizedBox(height: 8),
          Text('$mastery% Mastery', style: const TextStyle(color: Color(0xFF6B7280), fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String title;
  final String date;
  final String score;
  final Color color;

  const _ResultCard({required this.title, required this.date, required this.score, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(date, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
              ],
            ),
          ),
          Text(score, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(width: 12),
          const Icon(Icons.chevron_right, color: Color(0xFFD1D5DB), size: 20),
        ],
      ),
    );
  }
}

// ── Navigation & Drawer ───────────────────────────────────────────────────────

class _CustomExamDrawer extends StatelessWidget {
  const _CustomExamDrawer();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: BaroTheme.primaryNavy),
            child: const Text('Menu', style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); }
              context.push('/revision-settings');
            },
          ),
        ],
      ),
    );
  }
}

class _CustomBottomNavBarExam extends StatelessWidget {
  const _CustomBottomNavBarExam();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNavItem(context, Icons.home_outlined, 'Home', '/dashboard'),
              _buildNavItem(context, Icons.menu_book_outlined, 'Learn', '/learn'),
              _buildActiveNavItem(Icons.assignment, 'Exam'),
              _buildNavItem(context, Icons.rocket_launch_outlined, 'Future', null),
              _buildNavItem(context, Icons.person_outline, 'Profile', null),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, String label, String? route) {
    return GestureDetector(
      onTap: () {
        if (route != null) context.go(route);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.grey.shade500),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildActiveNavItem(IconData icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(color: BaroTheme.primaryNavy.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
          child: Icon(icon, color: BaroTheme.primaryNavy),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: BaroTheme.primaryNavy, fontSize: 11, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
