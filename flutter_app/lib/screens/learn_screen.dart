import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_theme.dart';
import '../features/revision/providers/revision_providers.dart';
import '../features/revision/providers/session_history_provider.dart';
import '../widgets/shared_bottom_nav_bar.dart';

// ── Selected Subject State ────────────────────────────────────────────────────
final _selectedSubjectIndexProvider = StateProvider<int>((ref) => 0);

class LearnScreen extends ConsumerWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      drawer: const _CustomLearnDrawer(),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FE),
        elevation: 0,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu, color: Color(0xFF111827)),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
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
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications_none_rounded,
                    color: Color(0xFF111827), size: 28),
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                      border: Border.fromBorderSide(
                          BorderSide(color: Colors.white, width: 2)),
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
      body: ref.watch(subjectsProvider).when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: BaroTheme.primaryNavy)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (subjects) => _LearnBody(subjects: subjects),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/new-revision'),
        backgroundColor: BaroTheme.primaryNavy,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: const SharedBottomNavBar(currentIndex: 1),
    );
  }
}

// ── Main Body ─────────────────────────────────────────────────────────────────
class _LearnBody extends ConsumerWidget {
  final List<Map<String, dynamic>> subjects;
  const _LearnBody({required this.subjects});

  static const List<IconData> _subjectIcons = [
    Icons.science_outlined,
    Icons.biotech_outlined,
    Icons.bolt_outlined,
    Icons.translate,
    Icons.calculate_outlined,
    Icons.history_edu,
    Icons.menu_book_outlined,
    Icons.public_outlined,
  ];

  static const List<Color> _subjectColors = [
    Color(0xFF14B8A6),
    Color(0xFF10B981),
    Color(0xFF6366F1),
    Color(0xFFF59E0B),
    Color(0xFF3B82F6),
    Color(0xFFC084FC),
    Color(0xFF60A5FA),
    Color(0xFF2DD4BF),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIdx = ref.watch(_selectedSubjectIndexProvider);
    final history = ref.watch(sessionHistoryProvider);
    final lastSession = history.isNotEmpty ? history.first : null;

    // Selected subject and its topics
    final selectedSubject =
        subjects.isNotEmpty ? subjects[selectedIdx] : null;
    final topics = selectedSubject != null
        ? (selectedSubject['topics'] as List? ?? [])
        : [];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          const Text(
            'Revision Hub',
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827)),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pick your focus area to start leveling up your knowledge.',
            style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 24),

          // ── Resume / Last Session Card ──────────────────────────────────
          _ResumeProgressCard(lastSession: lastSession),
          const SizedBox(height: 30),

          // ── Choose Subject ──────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'CHOOSE SUBJECT',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6B7280),
                    letterSpacing: 1.2),
              ),
              GestureDetector(
                onTap: () => context.push('/new-revision'),
                child: Text(
                  'NEW SESSION',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: BaroTheme.primaryNavy,
                      letterSpacing: 1.2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          subjects.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text(
                      'No subjects found.\nAdd subjects via Django Admin.',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
                    ),
                  ),
                )
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.15,
                  ),
                  itemCount: subjects.length,
                  itemBuilder: (context, i) {
                    final subj = subjects[i];
                    final topicCount =
                        (subj['topics'] as List? ?? []).length;
                    final isSelected = i == selectedIdx;
                    final color =
                        _subjectColors[i % _subjectColors.length];
                    final icon =
                        _subjectIcons[i % _subjectIcons.length];
                    return _SubjectCard(
                      icon: icon,
                      color: color,
                      title: subj['subject_name'] ?? subj['name'] ?? '',
                      subtitle:
                          '$topicCount Topic${topicCount != 1 ? 's' : ''}',
                      isSelected: isSelected,
                      onTap: () => ref
                          .read(_selectedSubjectIndexProvider.notifier)
                          .state = i,
                    );
                  },
                ),
          const SizedBox(height: 30),

          // ── Active Topics for selected subject ──────────────────────────
          if (selectedSubject != null) ...[
            Text(
              'TOPICS — ${((selectedSubject['subject_name'] ?? selectedSubject['name'] ?? '') as String).toUpperCase()}',
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6B7280),
                  letterSpacing: 1.2),
            ),
            const SizedBox(height: 16),
            topics.isEmpty
                ? Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: const Center(
                      child: Text(
                        'No topics yet for this subject.\nAdd sub-topics via Django Admin.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Color(0xFF9CA3AF), fontSize: 14),
                      ),
                    ),
                  )
                : Column(
                    children: topics.asMap().entries.map((entry) {
                      final topic =
                          entry.value as Map<String, dynamic>;
                      final topicId = topic['topic_id'] as int? ?? topic['id'] as int? ?? 0;
                      final topicName = topic['topic_name'] ?? topic['name'] ?? '';
                      final subjectName =
                          selectedSubject['subject_name'] ?? selectedSubject['name'] ?? '';

                      // Check if user has done this topic before
                      final pastSessions = history.where(
                          (s) => s.topic == topicName).toList();
                      final bestScore = pastSessions.isNotEmpty
                          ? pastSessions
                              .map((s) => s.percentageScore)
                              .reduce((a, b) => a > b ? a : b)
                          : null;
                      final attempts = pastSessions.length;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _TopicCard(
                          topic: topic,
                          subjectName: subjectName,
                          bestScore: bestScore,
                          attempts: attempts,
                          onTap: () {
                            context.push(
                              '/active-session'
                              '?topic_id=$topicId'
                              '&mode=Study'
                              '&subject=${Uri.encodeComponent(subjectName)}'
                              '&topic=${Uri.encodeComponent(topicName)}',
                            );
                          },
                          onQuizTap: () {
                            context.push(
                              '/active-session'
                              '?topic_id=$topicId'
                              '&mode=Quiz'
                              '&subject=${Uri.encodeComponent(subjectName)}'
                              '&topic=${Uri.encodeComponent(topicName)}',
                            );
                          },
                        ),
                      );
                    }).toList(),
                  ),
            const SizedBox(height: 30),
          ],

          // ── Recent Milestones ───────────────────────────────────────────
          const Text(
            'RECENT MILESTONES',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B7280),
                letterSpacing: 1.2),
          ),
          const SizedBox(height: 16),
          _MilestonesRow(history: history),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

// ── Resume Progress Card ──────────────────────────────────────────────────────
class _ResumeProgressCard extends StatelessWidget {
  final SessionResult? lastSession;
  const _ResumeProgressCard({this.lastSession});

  @override
  Widget build(BuildContext context) {
    final hasSession = lastSession != null;
    final title =
        hasSession ? lastSession!.topic : 'Start Your First Session';
    final subtitle = hasSession
        ? '${lastSession!.subject} • ${lastSession!.percentageScore}% last score'
        : 'No sessions yet — tap + to begin';
    final progress =
        hasSession ? lastSession!.accuracy : 0.0;
    final progressLabel =
        hasSession ? '${lastSession!.percentageScore}%' : '0%';

    return GestureDetector(
      onTap: () => context.push('/new-revision'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF24448C),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF24448C).withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasSession ? 'LAST SESSION' : 'GET STARTED',
                    style: const TextStyle(
                        color: Color(0xFF93C5FD),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                        color: Color(0xFF93C5FD), fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: const Color(0xFF1E3A8A),
                            valueColor:
                                const AlwaysStoppedAnimation<Color>(
                                    Color(0xFF93C5FD)),
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        progressLabel,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
              child: Icon(
                hasSession
                    ? Icons.replay_rounded
                    : Icons.play_arrow_rounded,
                color: const Color(0xFF24448C),
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Subject Card ──────────────────────────────────────────────────────────────
class _SubjectCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _SubjectCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? BaroTheme.primaryNavy : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey.shade100,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? BaroTheme.primaryNavy.withOpacity(0.25)
                  : Colors.black.withOpacity(0.02),
              blurRadius: isSelected ? 12 : 5,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withOpacity(0.2)
                    : color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon,
                  color: isSelected ? Colors.white : color, size: 22),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                color:
                    isSelected ? Colors.white : const Color(0xFF111827),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                color: isSelected
                    ? const Color(0xFF93C5FD)
                    : const Color(0xFF6B7280),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Topic Card ────────────────────────────────────────────────────────────────
class _TopicCard extends StatelessWidget {
  final Map<String, dynamic> topic;
  final String subjectName;
  final int? bestScore;
  final int attempts;
  final VoidCallback onTap;
  final VoidCallback onQuizTap;

  const _TopicCard({
    required this.topic,
    required this.subjectName,
    required this.bestScore,
    required this.attempts,
    required this.onTap,
    required this.onQuizTap,
  });

  @override
  Widget build(BuildContext context) {
    final score = bestScore ?? 0;
    final hasAttempted = attempts > 0;
    final scoreColor = score >= 70
        ? const Color(0xFF10B981)
        : score > 0
            ? const Color(0xFFF59E0B)
            : const Color(0xFF9CA3AF);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 5,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        children: [
          // Score ring
          SizedBox(
            width: 52,
            height: 52,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: hasAttempted ? score / 100.0 : 0,
                  strokeWidth: 4,
                  backgroundColor: const Color(0xFFE5E7EB),
                  valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                ),
                Text(
                  hasAttempted ? '$score%' : 'NEW',
                  style: TextStyle(
                    color: hasAttempted
                        ? scoreColor
                        : const Color(0xFF9CA3AF),
                    fontSize: hasAttempted ? 11 : 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  topic['name'] ?? '',
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  hasAttempted
                      ? '$attempts attempt${attempts != 1 ? 's' : ''} • Best: $score%'
                      : 'Not attempted yet',
                  style: const TextStyle(
                      color: Color(0xFF6B7280), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Quick action buttons
          Column(
            children: [
              _ActionButton(
                label: 'Study',
                color: BaroTheme.primaryNavy,
                onTap: onTap,
              ),
              const SizedBox(height: 6),
              _ActionButton(
                label: 'Quiz',
                color: const Color(0xFF8B5CF6),
                onTap: onQuizTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// ── Milestones Row ────────────────────────────────────────────────────────────
class _MilestonesRow extends StatelessWidget {
  final List<SessionResult> history;
  const _MilestonesRow({required this.history});

  @override
  Widget build(BuildContext context) {
    final totalSessions = history.length;
    final totalXp = history.fold(0, (sum, s) => sum + s.xpEarned);
    final bestScore = history.isNotEmpty
        ? history
            .map((s) => s.percentageScore)
            .reduce((a, b) => a > b ? a : b)
        : 0;

    if (history.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: const Center(
          child: Text(
            'Complete sessions to unlock milestones!',
            style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: _MilestoneCard(
            icon: Icons.emoji_events,
            color: const Color(0xFF1E3A8A),
            title: 'Best Score',
            subtitle: '$bestScore%',
            iconColor: Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MilestoneCard(
            icon: Icons.local_fire_department,
            color: const Color(0xFFCCFBF1),
            title: 'Sessions',
            subtitle: '$totalSessions',
            iconColor: const Color(0xFF0F766E),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MilestoneCard(
            icon: Icons.stars_rounded,
            color: const Color(0xFFE9D5FF),
            title: 'XP Earned',
            subtitle: totalXp >= 1000
                ? '${(totalXp / 1000).toStringAsFixed(1)}k'
                : '$totalXp',
            iconColor: const Color(0xFF6B21A8),
          ),
        ),
      ],
    );
  }
}

class _MilestoneCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Color? iconColor;

  const _MilestoneCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 5,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor ?? Colors.white, size: 22),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: const TextStyle(
                color: Color(0xFF111827),
                fontSize: 16,
                fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Color(0xFF9CA3AF),
                fontSize: 11,
                fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

// ── Bottom Nav Bar ────────────────────────────────────────────────────────────
class _CustomBottomNavBarLearn extends StatelessWidget {
  const _CustomBottomNavBarLearn();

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
          padding:
              const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNavItem(context, Icons.home_outlined, 'Home', '/dashboard'),
              _buildActiveNavItem(Icons.menu_book, 'Learn'),
              _buildNavItem(context, Icons.assignment_outlined, 'Exam', '/exam'),
              _buildNavItem(context, Icons.rocket_launch_outlined, 'Future', null),
              _buildNavItem(context, Icons.person_outline, 'Profile', null),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
      BuildContext context, IconData icon, String label, String? route) {
    return GestureDetector(
      onTap: () {
        if (route != null) context.go(route);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.grey.shade500),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 10,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildActiveNavItem(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
          color: BaroTheme.primaryNavy,
          borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ── Drawer ────────────────────────────────────────────────────────────────────
class _CustomLearnDrawer extends StatelessWidget {
  const _CustomLearnDrawer();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('BaroPlus',
                      style: TextStyle(
                          color: BaroTheme.primaryNavy,
                          fontSize: 22,
                          fontWeight: FontWeight.w900)),
                  IconButton(
                    icon: const Icon(Icons.close,
                        color: BaroTheme.primaryNavy, size: 24),
                    onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
                  ),
                ],
              ),
              const SizedBox(height: 32),
              const Text('MENU',
                  style: TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2)),
              const SizedBox(height: 20),
              _buildDrawerItem(
                context: context,
                icon: Icons.add_circle_outline_rounded,
                title: 'New Revision',
                onTap: () {
                  if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); }
                  context.push('/new-revision');
                },
              ),
              _buildDrawerItem(
                context: context,
                icon: Icons.analytics_outlined,
                title: 'Revision Analytics',
                onTap: () {
                  if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); }
                  context.push('/revision-analytics');
                },
              ),
              _buildDrawerItem(
                context: context,
                icon: Icons.auto_awesome_outlined,
                title: 'AI Recommendations',
                onTap: () {
                  if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); }
                  context.push('/ai-recommendations');
                },
              ),
              _buildDrawerItem(
                context: context,
                icon: Icons.assignment_turned_in_outlined,
                title: 'Revision Results',
                onTap: () {
                  if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); }
                  context.push('/revision-results');
                },
              ),
              _buildDrawerItem(
                context: context,
                icon: Icons.picture_as_pdf_outlined,
                title: 'Topic Q&A (PDFs)',
                onTap: () {
                  if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); }
                  context.push('/pdf-select-subject');
                },
              ),
              const SizedBox(height: 12),
              const Divider(color: Color(0xFFF3F4F6), thickness: 1),
              const SizedBox(height: 12),
              _buildDrawerItem(
                context: context,
                icon: Icons.settings_outlined,
                title: 'Settings',
                onTap: () {
                  if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); }
                  context.push('/revision-settings');
                },
              ),
              _buildDrawerItem(
                context: context,
                icon: Icons.help_outline,
                title: 'Help & Support',
                onTap: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14.0),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: Colors.grey.shade600, size: 24),
            const SizedBox(width: 16),
            Text(title,
                style: const TextStyle(
                    color: Color(0xFF111827),
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
