import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/exams/models/exam_models.dart';

class SmartExamDetailScreen extends StatelessWidget {
  final Exam exam;

  const SmartExamDetailScreen({super.key, required this.exam});

  bool get _isSmartExam => exam.examType == 'smart_exam';

  String get _difficultyLabel {
    final title = exam.title.toLowerCase();
    if (title.contains('easy')) return 'Easy';
    if (title.contains('hard')) return 'Hard';
    return 'Dynamic';
  }

  String get _subtitle {
    final sub = exam.subjectName;
    if (sub.toLowerCase().contains('math')) return 'Leveling up your algebraic logic';
    if (sub.toLowerCase().contains('phys')) return 'Mastering the laws of the universe';
    if (sub.toLowerCase().contains('chem')) return 'Unlocking the science of matter';
    if (sub.toLowerCase().contains('bio')) return 'Exploring the science of life';
    if (sub.toLowerCase().contains('eng')) return 'Strengthening your language skills';
    return 'Sharpening your critical thinking';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroCard(),
            _buildConfigSummary(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildExamOverview(),
                  const SizedBox(height: 28),
                  _buildExamRules(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildStartButton(context),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF00205B)),
        onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
      ),
      title: Text(
        exam.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Color(0xFF00205B),
          fontSize: 16,
          fontWeight: FontWeight.w900,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFFE0E7FF),
            child: const Icon(Icons.person, color: Color(0xFF224293), size: 20),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: const Color(0xFFE5E7EB)),
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F2574), Color(0xFF00154D)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: icon + PERSONALIZED badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.grid_view_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                ),
                child: const Text(
                  'PERSONALIZED',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Exam title
          Text(
            exam.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              height: 1.2,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),

          // Subtitle
          Text(
            _subtitle,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 28),

          // Stats row: Questions | Duration | Difficulty
          Row(
            children: [
              _heroStat(Icons.help_outline_rounded, exam.questionCount.toString(), 'QUESTIONS'),
              _heroDivider(),
              _heroStat(Icons.timer_outlined, '${exam.durationMinutes}m', 'DURATION'),
              _heroDivider(),
              _heroStat(Icons.flash_on_rounded, _difficultyLabel, 'DIFFICULTY'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroStat(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white.withValues(alpha: 0.7), size: 18),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroDivider() {
    return Container(
      width: 1,
      height: 40,
      color: Colors.white.withValues(alpha: 0.2),
    );
  }

  Widget _buildConfigSummary() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F4FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.settings_outlined, color: Color(0xFF224293), size: 18),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'CONFIGURATION SUMMARY',
                style: TextStyle(
                  color: Color(0xFF9CA3AF),
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  const Text('Source: ', style: TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w500)),
                  const Text('2020–2024', style: TextStyle(color: Color(0xFF00205B), fontSize: 13, fontWeight: FontWeight.w900)),
                  const SizedBox(width: 16),
                  const Text('Type: ', style: TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w500)),
                  const Text('Mixed Smart', style: TextStyle(color: Color(0xFF224293), fontSize: 13, fontWeight: FontWeight.w900)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExamOverview() {
    final description = exam.description.isNotEmpty
        ? exam.description
        : 'This is a custom-generated exam based on the student\'s performance history and selected preferences. The engine prioritizes weak areas in ${exam.subjectName} while maintaining proficiency in core topics to ensure a balanced high-performance assessment.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Exam Overview',
          style: TextStyle(
            color: Color(0xFF00205B),
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Text(
            description,
            style: const TextStyle(
              color: Color(0xFF374151),
              fontSize: 14,
              height: 1.65,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExamRules() {
    final rules = [
      _RuleItem(
        Icons.auto_awesome,
        const Color(0xFF224293),
        const Color(0xFFEEF2FF),
        'AI-Powered question selection',
        'Questions are curated by our algorithm to challenge your specific knowledge gaps.',
      ),
      _RuleItem(
        Icons.flash_on_rounded,
        const Color(0xFF0F766E),
        const Color(0xFFECFDF5),
        'Performance-based scaling',
        'Difficulty scales in real-time as you answer correctly, maximizing score potential.',
      ),
      _RuleItem(
        Icons.security_outlined,
        const Color(0xFFDC2626),
        const Color(0xFFFEF2F2),
        'Strict Exam Conditions',
        'Exiting the app or switching tabs will automatically submit your attempt.',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Exam Rules',
          style: TextStyle(
            color: Color(0xFF00205B),
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 14),
        ...rules.map((rule) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: rule.iconBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(rule.icon, color: rule.iconColor, size: 18),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 2),
                        Text(
                          rule.title,
                          style: const TextStyle(
                            color: Color(0xFF111827),
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          rule.subtitle,
                          style: const TextStyle(
                            color: Color(0xFF6B7280),
                            fontSize: 12,
                            height: 1.5,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildStartButton(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () => context.go('/smart-exam-session', extra: exam),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00205B),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Start Smart Exam',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.3,
                  ),
                ),
                SizedBox(width: 8),
                Text('🚀', style: TextStyle(fontSize: 18)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RuleItem {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  _RuleItem(this.icon, this.iconColor, this.iconBg, this.title, this.subtitle);
}
