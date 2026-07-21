import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/exams/models/exam_models.dart';
import 'exam_session_screen.dart';

class ExamDetailScreen extends StatefulWidget {
  final Exam exam;

  const ExamDetailScreen({super.key, required this.exam});

  @override
  State<ExamDetailScreen> createState() => _ExamDetailScreenState();
}

class _ExamDetailScreenState extends State<ExamDetailScreen> {
  int _bottomNavIndex = 1; // "Learn" tab

  @override
  Widget build(BuildContext context) {
    final status = (widget.exam.status ?? 'not_started').toLowerCase();
    final hasAttempted = widget.exam.attempts != null && widget.exam.attempts! > 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroCard(status),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatsRow(),
                  if (hasAttempted) ...[
                    const SizedBox(height: 20),
                    _buildPreviousBestCard(),
                  ],
                  const SizedBox(height: 24),
                  _buildExamOverview(),
                  const SizedBox(height: 24),
                  _buildTopicsCovered(),
                  const SizedBox(height: 24),
                  _buildExamRules(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavArea(status),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFF8F9FC),
      elevation: 0,
      titleSpacing: 0,
      centerTitle: false,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF00205B)),
        onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
      ),
      title: const Text(
        'Exam Details',
        style: TextStyle(
          color: Color(0xFF00205B),
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(
          color: const Color(0xFFE5E7EB),
          height: 1.0,
        ),
      ),
    );
  }

  Widget _buildHeroCard(String status) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F2E74), Color(0xFF00154D)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00205B).withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background decorative icon
          Positioned(
            right: -20,
            top: -20,
            child: Opacity(
              opacity: 0.08,
              child: Icon(
                Icons.school_rounded,
                size: 140,
                color: Colors.white,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Subject chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFB6E6DF), // Light teal background
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.exam.subjectName.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF145455), // Dark teal text
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Exam title
              Text(
                widget.exam.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  height: 1.3,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 24),
              // Status chip
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF335084), // Slightly lighter blue background
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: Colors.white70, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          _getStatusLabel(status),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(String status) {
    if (status.contains('completed')) return 'COMPLETED';
    if (status.contains('progress')) return 'IN PROGRESS';
    return 'NOT STARTED';
  }

  Widget _buildStatsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: _statCard('QUESTIONS', widget.exam.questionCount.toString(), const Color(0xFF00205B)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statCard('DURATION', '${widget.exam.durationMinutes}m', const Color(0xFF00205B)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statCard('DIFFICULTY', 'Medium', const Color(0xFF1A6B68)), // Teal
        ),
      ],
    );
  }

  Widget _statCard(String label, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF4B5563),
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviousBestCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 5,
              decoration: const BoxDecoration(
                color: Color(0xFF3D5B9E),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'PREVIOUS BEST',
                            style: TextStyle(
                              color: Color(0xFF4B5563),
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '${widget.exam.bestScore?.toInt() ?? 0}%',
                                style: const TextStyle(
                                  color: Color(0xFF00205B),
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'Score',
                                style: TextStyle(
                                  color: Color(0xFF6B7280),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'LAST ATTEMPT',
                          style: TextStyle(
                            color: Color(0xFF4B5563),
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Oct 12, ${widget.exam.year ?? 2024}',
                          style: const TextStyle(
                            color: Color(0xFF111827),
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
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
    );
  }

  Widget _buildExamOverview() {
    final description = widget.exam.description.isNotEmpty
        ? widget.exam.description
        : 'This comprehensive assessment is designed to challenge your mathematical reasoning and problem-solving skills. As a core component of the preparation pathway for the national finals, this exam simulates competitive conditions and advanced difficulty levels.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Exam Overview',
          style: TextStyle(
            color: Color(0xFF00205B), // Same color as mock
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          description,
          style: const TextStyle(
            color: Color(0xFF374151),
            fontSize: 14,
            height: 1.6,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildTopicsCovered() {
    final topics = [
      _TopicItem(Icons.calculate_outlined, 'Algebra'),
      _TopicItem(Icons.architecture_outlined, 'Geometry'),
      _TopicItem(Icons.functions_outlined, 'Calculus'),
      _TopicItem(Icons.bar_chart_outlined, 'Statistics'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Topics Covered',
          style: TextStyle(
            color: Color(0xFF00205B),
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: topics
              .map((t) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(t.icon, size: 16, color: const Color(0xFF4B5563)),
                        const SizedBox(width: 8),
                        Text(
                          t.label,
                          style: const TextStyle(
                            color: Color(0xFF111827),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildExamRules() {
    final rules = [
      _RuleItem(Icons.block_outlined, const Color(0xFFDC2626), // Red
          'No external calculators or digital tools allowed during the session.'),
      _RuleItem(Icons.update_outlined, const Color(0xFF00205B), // Blue
          'One attempt per session; leaving the browser will submit your current progress.'),
      _RuleItem(Icons.cloud_done_outlined, const Color(0xFF059669), // Green
          'Results will be automatically saved to your academic profile and ranking.'),
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6), // Light gray background
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: Color(0xFF00205B), size: 20),
              const SizedBox(width: 10),
              const Text(
                'Exam Rules',
                style: TextStyle(
                  color: Color(0xFF00205B),
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...rules.map((rule) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(rule.icon, color: rule.color, size: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        rule.text,
                        style: const TextStyle(
                          color: Color(0xFF374151),
                          fontSize: 13,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildBottomNavArea(String status) {
    String buttonLabel;
    if (status.contains('completed')) {
      buttonLabel = 'Retake Exam';
    } else if (status.contains('progress')) {
      buttonLabel = 'Continue Exam';
    } else {
      buttonLabel = 'Start Exam Now';
    }

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Start Button Area
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () {
                  context.go('/exam-session', extra: widget.exam);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00205B),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  buttonLabel,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          
          // Divider
          Container(height: 1, color: const Color(0xFFE5E7EB)),
          
          // Standard Bottom Navigation Bar
          BottomNavigationBar(
            currentIndex: _bottomNavIndex,
            onTap: (i) => setState(() => _bottomNavIndex = i),
            type: BottomNavigationBarType.fixed,
            backgroundColor: const Color(0xFFF8F9FC), // Slightly gray
            elevation: 0,
            selectedItemColor: const Color(0xFF00205B),
            unselectedItemColor: const Color(0xFF9CA3AF),
            selectedFontSize: 10,
            unselectedFontSize: 10,
            items: const [
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.home_outlined),
                ),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.menu_book_outlined),
                ),
                label: 'Learn',
              ),
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.people_outline),
                ),
                label: 'Community',
              ),
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.show_chart_outlined),
                ),
                label: 'Future',
              ),
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.person_outline),
                ),
                label: 'Profile',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopicItem {
  final IconData icon;
  final String label;
  _TopicItem(this.icon, this.label);
}

class _RuleItem {
  final IconData icon;
  final Color color;
  final String text;
  _RuleItem(this.icon, this.color, this.text);
}
