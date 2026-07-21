import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/exams/providers/exams_provider.dart';
import '../widgets/shared_bottom_nav_bar.dart';

class PerformanceReportScreen extends ConsumerWidget {
  const PerformanceReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prov = ref.watch(examsProvider);
    final stats = prov.stats;
    
    final avgScore = stats?.averageScore.toInt() ?? 0;
    final examsDone = stats?.done ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF00205B)),
          onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
        ),
        title: const Text(
          'Performance Analytics',
          style: TextStyle(color: Color(0xFF00205B), fontSize: 18, fontWeight: FontWeight.w900),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xFFE5E7EB),
              child: const Icon(Icons.person, color: Color(0xFF9CA3AF), size: 20),
            ),
          ),
        ],
      ),
      body: prov.isLoadingStats
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00205B)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopStatsCard(avgScore, examsDone),
                  const SizedBox(height: 24),
                  
                  const Text('Score Trends', style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 16),
                  _buildScoreTrendsChart(),
                  const SizedBox(height: 24),
                  
                  const Text('Subject Mastery', style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 16),
                  _buildSubjectMasteryCards(prov),
                  const SizedBox(height: 24),
                  
                  const Text('Topic Breakdown', style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 16),
                  _buildTopicBreakdown(),
                  const SizedBox(height: 24),
                  
                  const Text('Learning Velocity', style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 16),
                  _buildLearningVelocity(examsDone),
                  const SizedBox(height: 40),
                ],
              ),
            ),
      bottomNavigationBar: const SharedBottomNavBar(currentIndex: 2),
    );
  }

  Widget _buildTopStatsCard(int avgScore, int examsDone) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _statCol('AVG SCORE', '$avgScore%', const Color(0xFF00205B)),
          _vDivider(),
          _statCol('RANK', 'Top\n5%', const Color(0xFF0F766E), isRank: true),
          _vDivider(),
          _statCol('EXAMS', '$examsDone', const Color(0xFF4C1D95)),
        ],
      ),
    );
  }

  Widget _statCol(String label, String value, Color color, {bool isRank = false}) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF111827), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
        const SizedBox(height: 8),
        Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(color: color, fontSize: isRank ? 24 : 32, fontWeight: FontWeight.w900, height: 1.1),
        ),
      ],
    );
  }

  Widget _vDivider() => Container(width: 1, height: 40, color: const Color(0xFFF3F4F6));

  Widget _buildScoreTrendsChart() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _SmoothLineChartPainter(),
            ),
          ),
          Positioned(
            bottom: 16, left: 0, right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                Text('JAN', style: TextStyle(color: Color(0xFF4B5563), fontSize: 10, fontWeight: FontWeight.w800)),
                Text('FEB', style: TextStyle(color: Color(0xFF4B5563), fontSize: 10, fontWeight: FontWeight.w800)),
                Text('MAR', style: TextStyle(color: Color(0xFF4B5563), fontSize: 10, fontWeight: FontWeight.w800)),
                Text('APR', style: TextStyle(color: Color(0xFF4B5563), fontSize: 10, fontWeight: FontWeight.w800)),
                Text('MAY', style: TextStyle(color: Color(0xFF4B5563), fontSize: 10, fontWeight: FontWeight.w800)),
                Text('JUN', style: TextStyle(color: Color(0xFF4B5563), fontSize: 10, fontWeight: FontWeight.w800)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSubjectMasteryCards(ExamsProvider prov) {
    // Generate subjects with mockup scores if backend doesn't provide them all
    return Column(
      children: [
        _masteryCard('Mathematics', 92, const Color(0xFF00205B)),
        const SizedBox(height: 12),
        _masteryCard('Physics', 68, const Color(0xFFDC2626), isFocus: true, msg: "Reviewing 'Optics' could boost your score by 12%."),
        const SizedBox(height: 12),
        _masteryCard('English', 85, const Color(0xFF0F766E)),
        const SizedBox(height: 12),
        _masteryCard('Chemistry', 74, const Color(0xFF4C1D95)),
      ],
    );
  }

  Widget _masteryCard(String subject, int score, Color color, {bool isFocus = false, String? msg}) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, isFocus ? 12 : 16, 16, msg != null ? 12 : 16),
      decoration: BoxDecoration(
        color: isFocus ? const Color(0xFFEFF6FF) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isFocus ? const Color(0xFFBFDBFE) : const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(subject, style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w800)),
              if (isFocus)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFBFDBFE), borderRadius: BorderRadius.circular(4)),
                  child: const Text('FOCUS AREA', style: TextStyle(color: Color(0xFF1E3A8A), fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                )
              else
                Text('$score%', style: const TextStyle(color: Color(0xFF00205B), fontSize: 14, fontWeight: FontWeight.w900)),
            ],
          ),
          if (isFocus) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('$score%', style: const TextStyle(color: Color(0xFFDC2626), fontSize: 14, fontWeight: FontWeight.w900)),
              ],
            ),
          ],
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: score / 100,
              backgroundColor: color.withAlpha(30),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
          if (msg != null) ...[
            const SizedBox(height: 10),
            Text(msg, style: const TextStyle(color: Color(0xFF4B5563), fontSize: 11, fontStyle: FontStyle.italic)),
          ],
        ],
      ),
    );
  }

  Widget _buildTopicBreakdown() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _topicCard('STRENGTHS', [
            _topicItem('Algebra', true),
            _topicItem('Geometry', true),
          ]),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _topicCard('IMPROVEMENTS', [
            _topicItem('Thermodynamics', false),
            _topicItem('Quantum Mech.', false),
          ]),
        ),
      ],
    );
  }

  Widget _topicCard(String title, List<Widget> items) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF111827), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.0)),
          const SizedBox(height: 12),
          ...items,
        ],
      ),
    );
  }

  Widget _topicItem(String name, bool isStrength) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            isStrength ? Icons.check_circle_outline : Icons.warning_amber_rounded,
            color: isStrength ? const Color(0xFF059669) : const Color(0xFFDC2626),
            size: 14,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(name, style: const TextStyle(color: Color(0xFF111827), fontSize: 11, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  Widget _buildLearningVelocity(int examsDone) {
    int totalTime = examsDone * 2 + 34; // Derived stat
    int xp = examsDone * 150 + 200; // Derived stat
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF00205B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white.withAlpha(20), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.timer_outlined, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('TOTAL STUDY TIME', style: TextStyle(color: Color(0xFF8BA5D4), fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                  const SizedBox(height: 2),
                  Text('${totalTime}h', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                ],
              ),
            ],
          ),
          Container(width: 1, height: 40, color: Colors.white.withAlpha(30)),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('TOTAL XP EARNED', style: TextStyle(color: Color(0xFF8BA5D4), fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                  const SizedBox(height: 2),
                  Text('$xp', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white.withAlpha(20), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.auto_awesome, color: Colors.white, size: 24),
              ),
            ],
          ),
        ],
      ),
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
          _navItem(Icons.menu_book_rounded, 'Learn', true, () => context.go('/learn')),
          _navItem(Icons.people_outline, 'Community', false, () {}),
          _navItem(Icons.rocket_launch_rounded, 'Future', false, () {}),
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
        ],
      ),
    );
  }
}

class _SmoothLineChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00205B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final dataPoints = [40.0, 50.0, 45.0, 80.0, 70.0, 95.0];
    final maxData = 100.0;
    
    // Available height for drawing the line (leaving space for bottom text)
    final drawHeight = size.height - 40; 
    final startY = 20.0;
    
    final path = Path();
    final points = <Offset>[];
    
    for (int i = 0; i < dataPoints.length; i++) {
      final x = size.width / (dataPoints.length * 2) + i * (size.width / dataPoints.length);
      final y = startY + drawHeight - (dataPoints[i] / maxData * drawHeight);
      points.add(Offset(x, y));
    }

    if (points.isNotEmpty) {
      path.moveTo(points.first.dx, points.first.dy);
      for (int i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        // cubic bezier for smooth curves
        final controlPoint1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
        final controlPoint2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
        path.cubicTo(controlPoint1.dx, controlPoint1.dy, controlPoint2.dx, controlPoint2.dy, p1.dx, p1.dy);
      }
    }

    // Draw gradient fill below the line
    final fillPath = Path.from(path);
    fillPath.lineTo(points.last.dx, size.height - 40);
    fillPath.lineTo(points.first.dx, size.height - 40);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF00205B).withAlpha(40),
          Colors.white.withAlpha(0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height - 40));

    canvas.drawPath(fillPath, fillPaint);
    
    // Draw the main line
    canvas.drawPath(path, paint);

    // Draw dots
    final dotPaint = Paint()..color = const Color(0xFF00205B)..style = PaintingStyle.fill;
    for (final p in points) {
      canvas.drawCircle(p, 4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
