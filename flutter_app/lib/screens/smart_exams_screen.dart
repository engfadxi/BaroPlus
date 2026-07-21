import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/exams/providers/exams_provider.dart';
import '../features/exams/models/exam_models.dart';
import '../widgets/shared_bottom_nav_bar.dart';

class SmartExamsScreen extends ConsumerStatefulWidget {
  const SmartExamsScreen({super.key});

  @override
  ConsumerState<SmartExamsScreen> createState() => _SmartExamsScreenState();
}

class _SmartExamsScreenState extends ConsumerState<SmartExamsScreen> {
  SmartExamSubject? _selectedSubject;
  int _questionCount = 40;
  String _difficulty = 'Medium';
  int _duration = 60;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(examsProvider.notifier).fetchSmartExamMetadata();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = ref.watch(examsProvider);
    final meta = prov.smartMetadata;

    // Auto-select first subject when data loads
    if (meta != null && _selectedSubject == null && meta.subjects.isNotEmpty) {
      _selectedSubject = meta.subjects.first;
    }


    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF00205B)),
          onPressed: () => context.go('/exam'),
        ),
        title: const Text(
          'Smart Exams',
          style: TextStyle(color: Color(0xFF00205B), fontSize: 18, fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Color(0xFF00205B)),
            onPressed: () => context.push('/smart-exam-history'),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF00205B)),
            onPressed: () {},
          ),
        ],
      ),
      body: prov.isLoadingSmartMeta
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00205B)))
          : prov.smartError != null && meta == null
              ? _buildError(prov.smartError!)
              : _buildContent(prov, meta),
      bottomNavigationBar: const SharedBottomNavBar(currentIndex: 2),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 64, color: Color(0xFFD1D5DB)),
            const SizedBox(height: 16),
            Text('Could not load Smart Exam data', style: const TextStyle(color: Color(0xFF111827), fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(error, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => ref.read(examsProvider.notifier).fetchSmartExamMetadata(),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00205B)),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(ExamsProvider prov, SmartExamMetadata? meta) {
    final total = meta?.yourTotal ?? 0;
    final avg = meta?.yourAvg.toStringAsFixed(1) ?? '0';
    final best = meta?.yourBest.toStringAsFixed(1) ?? '0';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Customize your learning journey with a\npersonalized evaluation.',
            style: TextStyle(color: Color(0xFF4B5563), fontSize: 12),
          ),
          const SizedBox(height: 24),

          _buildPerformanceCard(total, avg, best),
          const SizedBox(height: 20),

          _buildQuickSmartExamCard(prov),
          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subject Selection', style: TextStyle(color: Color(0xFF4B5563), fontSize: 12, fontWeight: FontWeight.bold)),
              Text('REQUIRED', style: TextStyle(color: const Color(0xFF00205B).withAlpha(150), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
            ],
          ),
          const SizedBox(height: 12),
          _buildSubjectSelection(meta?.subjects ?? []),
          const SizedBox(height: 24),

          _buildFilters(),
          const SizedBox(height: 24),



          _buildReadyToBeginCard(prov),
          const SizedBox(height: 32),

          if ((meta?.milestones ?? []).isNotEmpty) ...[
            const Text('Milestones', style: TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w900)),
            const SizedBox(height: 16),
            _buildMilestones(meta?.milestones ?? []),
            const SizedBox(height: 32),
          ],

          if ((meta?.peerRanking ?? []).isNotEmpty) ...[
            const Text('Peer Ranking', style: TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w900)),
            const SizedBox(height: 16),
            _buildPeerRanking(meta?.peerRanking ?? []),
            const SizedBox(height: 40),
          ],
        ],
      ),
    );
  }

  Widget _buildPerformanceCard(int total, String avg, String best) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('YOUR PERFORMANCE', style: TextStyle(color: Color(0xFF4B5563), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
              Icon(Icons.trending_up, color: Color(0xFF60A5FA), size: 16),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _statCol('TOTAL', '$total', const Color(0xFF00205B)),
              _vDivider(),
              _statCol('AVG %', avg, const Color(0xFF00205B)),
              _vDivider(),
              _statCol('BEST', best, const Color(0xFF0F766E)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statCol(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w900)),
      ],
    );
  }

  Widget _vDivider() => Container(width: 1, height: 30, color: const Color(0xFFF3F4F6));

  Widget _buildQuickSmartExamCard(ExamsProvider prov) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF224293), Color(0xFF1E3A8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.bolt, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text('Quick Smart Exam', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Curated questions from the last 5\nyears based on your recent activity.',
            style: TextStyle(color: Colors.white.withAlpha(200), fontSize: 12),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: prov.isGeneratingExam ? null : () => _generateExam(prov, quick: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF00205B),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('START INSTANTLY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectSelection(List<SmartExamSubject> subjects) {
    if (subjects.isEmpty) {
      return const Text('No subjects found.', style: TextStyle(color: Color(0xFF6B7280)));
    }
    final icons = [Icons.calculate_outlined, Icons.science_outlined, Icons.biotech_outlined, Icons.public, Icons.history_edu_outlined, Icons.functions_outlined];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: List.generate(subjects.length, (i) {
        final s = subjects[i];
        final isSelected = _selectedSubject?.id == s.id;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedSubject = s;
            });
          },
          child: Container(
            width: 75,
            height: 75,
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF224293) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isSelected ? const Color(0xFF224293) : const Color(0xFFE5E7EB)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icons[i % icons.length], color: isSelected ? Colors.white : const Color(0xFF4B5563), size: 22),
                const SizedBox(height: 6),
                Text(
                  s.name.length > 7 ? s.name.substring(0, 7) : s.name,
                  style: TextStyle(color: isSelected ? Colors.white : const Color(0xFF4B5563), fontSize: 9, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildFilters() {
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
          const Text('QUESTION COUNT', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [20, 40, 60, 100].map((c) => _qCountBtn(c)).toList(),
          ),
          const SizedBox(height: 20),
          const Text('DIFFICULTY LEVEL', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['Easy', 'Medium', 'Hard'].map((d) => _diffBtn(d)).toList(),
          ),
          const SizedBox(height: 20),
          const Text('DURATION', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          const SizedBox(height: 12),
          Row(
            children: [
              Text('$_duration Minutes', style: const TextStyle(color: Color(0xFF00205B), fontSize: 14, fontWeight: FontWeight.bold)),
              const Spacer(),
              _incDecBtn(Icons.remove, () => setState(() { if (_duration > 15) _duration -= 15; })),
              const SizedBox(width: 8),
              _incDecBtn(Icons.add, () => setState(() => _duration += 15)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _qCountBtn(int count) {
    final isSelected = _questionCount == count;
    return GestureDetector(
      onTap: () => setState(() => _questionCount = count),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF224293) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? const Color(0xFF224293) : const Color(0xFFE5E7EB)),
        ),
        child: Text('$count', style: TextStyle(color: isSelected ? Colors.white : const Color(0xFF4B5563), fontSize: 12, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _diffBtn(String diff) {
    final isSelected = _difficulty == diff;
    return GestureDetector(
      onTap: () => setState(() => _difficulty = diff),
      child: Container(
        width: 90,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF224293) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? const Color(0xFF224293) : const Color(0xFFE5E7EB)),
        ),
        child: Center(child: Text(diff, style: TextStyle(color: isSelected ? Colors.white : const Color(0xFF4B5563), fontSize: 12, fontWeight: FontWeight.bold))),
      ),
    );
  }

  Widget _incDecBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: const Color(0xFF4B5563), size: 16),
      ),
    );
  }



  Widget _buildReadyToBeginCard(ExamsProvider prov) {
    final subjectName = _selectedSubject?.name ?? 'Not selected';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          const Text('Ready to begin?', style: TextStyle(color: Color(0xFF00205B), fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text('$subjectName • $_questionCount Questions • ${_duration}m', style: const TextStyle(color: Color(0xFF4B5563), fontSize: 11)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('CURRICULUM DEPTH', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              Text('Past 5 Years', style: TextStyle(color: Color(0xFF00205B), fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Row(children: List.generate(5, (i) => Expanded(child: Container(
            height: 6,
            margin: EdgeInsets.only(right: i < 4 ? 4 : 0),
            decoration: BoxDecoration(
              color: i < 4 ? const Color(0xFF224293) : const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(3),
            ),
          )))),
          const SizedBox(height: 20),
          if (prov.smartError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(prov.smartError!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 11), textAlign: TextAlign.center),
            ),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: (prov.isGeneratingExam || _selectedSubject == null)
                  ? null
                  : () => _generateExam(prov),
              icon: prov.isGeneratingExam
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.play_circle_outline, size: 20),
              label: Text(prov.isGeneratingExam ? 'Generating...' : 'Generate Smart Exam', style: const TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF224293),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF9CA3AF),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generateExam(ExamsProvider prov, {bool quick = false}) async {
    if (_selectedSubject == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a subject first!')));
      return;
    }

    final exam = await prov.generateSmartExam(
      subjectId: _selectedSubject!.id,
      questionCount: quick ? 20 : _questionCount,
      difficulty: _difficulty.toLowerCase(),
      topics: [],
      duration: quick ? 30 : _duration,
    );

    if (!mounted) return;
    if (exam != null) {
      context.push('/smart-exam-detail', extra: exam);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(prov.smartError ?? 'Could not generate exam. Try different filters.'), backgroundColor: const Color(0xFFDC2626)),
      );
    }
  }



  Widget _buildMilestones(List<SmartExamMilestone> milestones) {
    final icons = [Icons.emoji_events, Icons.stars, Icons.bolt];
    final colors = [const Color(0xFFD97706), const Color(0xFF2563EB), const Color(0xFF059669)];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(milestones.length, (i) {
        final m = milestones[i];
        final color = m.earned ? colors[i % colors.length] : const Color(0xFFD1D5DB);
        return Column(
          children: [
            Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: color.withAlpha(m.earned ? 100 : 50), width: 2),
                boxShadow: m.earned ? [BoxShadow(color: color.withAlpha(30), blurRadius: 10, offset: const Offset(0, 4))] : [],
              ),
              child: Icon(icons[i % icons.length], color: color, size: 28),
            ),
            const SizedBox(height: 8),
            Text(m.key, style: TextStyle(color: m.earned ? const Color(0xFF111827) : const Color(0xFF9CA3AF), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
            Text(m.label, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 8), textAlign: TextAlign.center),
          ],
        );
      }),
    );
  }

  Widget _buildPeerRanking(List<SmartExamPeerEntry> ranking) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE5E7EB))),
      child: Column(
        children: [
          ...ranking.map((entry) => Column(
            children: [
              _rankingRow(entry),
              if (entry != ranking.last) const Divider(height: 1, color: Color(0xFFF3F4F6)),
            ],
          )),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          InkWell(
            onTap: () {
              // Add go_router import if missing, else context.push should work
              // Assuming go_router is available
              GoRouter.of(context).push('/leaderboard');
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: Text('VIEW FULL LEADERBOARD', style: TextStyle(color: Color(0xFF224293), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.0))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rankingRow(SmartExamPeerEntry entry) {
    return Container(
      color: entry.isMe ? const Color(0xFFEFF6FF) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Text('${entry.rank}', style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(width: 16),
            CircleAvatar(
              radius: 14,
              backgroundColor: entry.isMe ? const Color(0xFF224293) : const Color(0xFFE5E7EB),
              child: Text(
                entry.name.isNotEmpty ? entry.name[0].toUpperCase() : '?',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: entry.isMe ? Colors.white : const Color(0xFF4B5563)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Row(
              children: [
                Text(entry.name, style: const TextStyle(color: Color(0xFF111827), fontSize: 13, fontWeight: FontWeight.w600)),
                if (entry.isMe) const SizedBox(width: 6),
                if (entry.isMe) Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: const Color(0xFF224293), borderRadius: BorderRadius.circular(4)), child: const Text('YOU', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold))),
              ],
            )),
            Text('${entry.avgScore}%', style: const TextStyle(color: Color(0xFF00205B), fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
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
