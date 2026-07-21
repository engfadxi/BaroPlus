import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:ui';
import '../core/providers/dashboard_provider.dart';
import '../core/models/dashboard_model.dart';
import '../widgets/shared_bottom_nav_bar.dart';
import '../core/services/university_service.dart';
import '../core/utils/university_image_helper.dart';

// Tailwind Colors
const Color _primary = Color(0xFF00246f);
const Color _primaryContainer = Color(0xFF1e3b8a);
const Color _primaryFixedDim = Color(0xFFb5c4ff);
const Color _primaryFixed = Color(0xFFdce1ff);
const Color _onPrimary = Color(0xFFffffff);
const Color _secondary = Color(0xFF2d676d);
const Color _secondaryContainer = Color(0xFFb0eaf1);
const Color _secondaryFixedDim = Color(0xFF97d0d7);
const Color _secondaryFixed = Color(0xFFb3ecf4);
const Color _onSecondaryContainer = Color(0xFF316b71);
const Color _tertiary = Color(0xFF350083);
const Color _tertiaryContainer = Color(0xFF4f05b8);
const Color _tertiaryFixedDim = Color(0xFFd0bcff);
const Color _tertiaryFixed = Color(0xFFe9ddff);
const Color _onTertiaryFixed = Color(0xFF23005c);
const Color _surface = Color(0xFFfaf8ff);
const Color _onSurface = Color(0xFF1a1b21);
const Color _onSurfaceVariant = Color(0xFF444651);
const Color _surfaceContainerHigh = Color(0xFFe9e7ef);
const Color _surfaceContainerHighest = Color(0xFFe3e1e9);
const Color _outline = Color(0xFF757682);
const Color _outlineVariant = Color(0xFFc5c6d3);
const Color _error = Color(0xFFba1a1a);
const Color _errorContainer = Color(0xFFffdad6);
const Color _onErrorContainer = Color(0xFF93000a);

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardProvider);

    return Scaffold(
      backgroundColor: _surface,
      extendBodyBehindAppBar: false,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: AppBar(
              backgroundColor: _surface.withValues(alpha: 0.9),
              elevation: 0,
              scrolledUnderElevation: 0,
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(
                  color: _outlineVariant.withValues(alpha: 0.3),
                  height: 1,
                ),
              ),
              title: dashboardAsync.when(
                data: (data) => Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: _primaryContainer, width: 2),
                        image: const DecorationImage(
                          image: NetworkImage(
                              'https://lh3.googleusercontent.com/aida-public/AB6AXuDq5BZyW6j3LewYFTaYxkvERp5_n_ZRFtJW_VY_a0-y7AdB6HeCw2R_buFFySw1Trrfuit2TaDy_MXNSiG9yrIqb9exFi0tI00iwN1iSg12fmmxMmxsl3gN9xXeWaJ3O4x4ZEiwTWSQXDcrpp_GoYmNiJeX3KYay_uATd-F8PdLxy9L__1j6nHR0W2mv44alJAXTSuCG5ha13zBS5r7Fi7tv0ewuU_0cAp8dI-rpb5zIW32fvY9NE50bg'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'WELCOME BACK',
                          style: TextStyle(
                            color: _outline,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                            fontFamily: 'Lexend',
                          ),
                        ),
                        Text(
                          data.userName,
                          style: const TextStyle(
                            color: _primary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                            fontFamily: 'Lexend',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                loading: () => const SizedBox(),
                error: (_, __) => const SizedBox(),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.search, color: _onSurfaceVariant),
                  onPressed: () {},
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_none, color: _onSurfaceVariant),
                      onPressed: () {},
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _error,
                          shape: BoxShape.circle,
                          border: Border.all(color: _surface, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
      body: dashboardAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: _primary),
        ),
        error: (err, _) => _ErrorView(
          message: err.toString(),
          onRetry: () => ref.refresh(dashboardProvider),
        ),
        data: (data) => _DashboardBody(data: data, ref: ref),
      ),
      bottomNavigationBar: const SharedBottomNavBar(currentIndex: 0),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  final DashboardData data;
  final WidgetRef ref;

  const _DashboardBody({required this.data, required this.ref});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.only(
        top: 16,
        left: 16,
        right: 16,
        bottom: 120, // Space for Bottom Nav
      ),
      children: [
        _buildHeroCard(),
        const SizedBox(height: 24),
        _buildQuickActions(context),
        const SizedBox(height: 24),
        _buildLearningProgress(data),
        const SizedBox(height: 24),
        _buildContinueFloating(),
        const SizedBox(height: 24),
        _buildPerformanceSummary(),
        const SizedBox(height: 24),
        _buildAiInsights(),
        const SizedBox(height: 24),
        _buildFeaturedUniversities(context),
        const SizedBox(height: 24),
        _buildUpcomingReminders(),
        const SizedBox(height: 24),
        _buildRecentActivity(),
      ],
    );
  }

  Widget _buildHeroCard() {
    final dailyGoalProgress = (data.stats.averageScore / 100.0).clamp(0.0, 1.0);
    final dailyGoalPct = (dailyGoalProgress * 100).toInt();
    return _HoverScale(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _primaryContainer,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: _primary.withValues(alpha: 0.2),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '"The beautiful thing about learning is that no one can take it away from you."',
              style: TextStyle(
                color: _primaryFixedDim,
                fontFamily: 'Lexend',
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Complete one Smart Exam',
              style: TextStyle(
                color: Colors.white,
                fontFamily: 'Lexend',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: const [
                Text(
                  'DAILY GOAL PROGRESS',
                  style: TextStyle(
                    color: _primaryFixed,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
                Text(
                  '%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: dailyGoalProgress,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation<Color>(_secondaryFixed),
                minHeight: 10,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: _primary,
                elevation: 0,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    'Continue Learning',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Lexend',
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, size: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _HoverScale(
                child: _QuickActionCard(
                  icon: Icons.menu_book,
                  iconColor: _primary,
                  iconBgColor: _primary.withValues(alpha: 0.1),
                  title: 'Revision',
                  subtitle: 'Track & study',
                  onTap: () => context.go('/learn'),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _HoverScale(
                child: _QuickActionCard(
                  icon: Icons.history_edu,
                  iconColor: _secondary,
                  iconBgColor: _secondary.withValues(alpha: 0.1),
                  title: 'Past Exams',
                  subtitle: 'National papers',
                  onTap: () => context.go('/exam'),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _HoverScale(
                child: _QuickActionCard(
                  icon: Icons.psychology,
                  iconColor: _tertiaryContainer,
                  iconBgColor: _tertiaryContainer.withValues(alpha: 0.1),
                  title: 'Smart Exams',
                  subtitle: 'AI-powered',
                  border: Border.all(color: _primaryContainer.withValues(alpha: 0.2), width: 2),
                  onTap: () => context.go('/exam'),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _HoverScale(
                child: _QuickActionCard(
                  icon: Icons.explore,
                  iconColor: _secondary,
                  iconBgColor: _secondaryFixedDim.withValues(alpha: 0.2),
                  title: 'AI Career',
                  subtitle: 'Career paths',
                  onTap: () => context.go('/career_guidance'),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _HoverScale(
          child: GestureDetector(
            onTap: () => context.go('/discover-universities'),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _surfaceContainerHighest.withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _primaryContainer.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.account_balance, color: _primaryContainer),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'University Portal',
                          style: TextStyle(
                            fontFamily: 'Lexend',
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: _onSurface,
                          ),
                        ),
                        Text(
                          'Explore campuses and programs',
                          style: TextStyle(
                            fontFamily: 'Lexend',
                            fontSize: 12,
                            color: _outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: _outline),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLearningProgress(DashboardData data) {
    final avgScore = data.stats.averageScore.clamp(0.0, 100.0);
    final passRate = data.stats.totalExamsTaken > 0 
        ? ((data.stats.examsPassed / data.stats.totalExamsTaken) * 100).clamp(0, 100).toInt()
        : 0;
    final studyProgress = ((data.stats.totalStudyHours / 10.0) * 100).clamp(0, 100).toInt();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Learning Progress',
              style: TextStyle(
                fontFamily: 'Lexend',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text(
                'View Analytics',
                style: TextStyle(
                  color: _primary,
                  fontFamily: 'Lexend',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _surfaceContainerHighest.withValues(alpha: 0.5)),
          ),
          child: Row(
            children: [
              // Circular Indicator
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 72,
                          height: 72,
                          child: CircularProgressIndicator(
                            value: avgScore / 100,
                            strokeWidth: 6,
                            backgroundColor: _surfaceContainerHighest,
                            valueColor: const AlwaysStoppedAnimation<Color>(_primary),
                          ),
                        ),
                        Text(
                          '${avgScore.toInt()}%',
                          style: const TextStyle(
                            fontFamily: 'Lexend',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'AVG SCORE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                        color: _outline,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              // Linear Stats
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLinearProgress('PASS RATE', passRate, _primaryContainer),
                    const SizedBox(height: 16),
                    _buildLinearProgress('STUDY GOAL', studyProgress, _secondary),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLinearProgress(String label, int value, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
                color: _outline,
              ),
            ),
            Text(
              '$value%',
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: _outline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value / 100,
            backgroundColor: _surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Widget _buildContinueFloating() {
    return _HoverScale(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(16),
          border: const Border(
            left: BorderSide(color: _primaryContainer, width: 4),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.science, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Biology Smart Exam',
                    style: TextStyle(
                      fontFamily: 'Lexend',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '24 questions remaining',
                    style: TextStyle(
                      fontFamily: 'Lexend',
                      fontSize: 12,
                      color: _outline,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: _primaryContainer,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.play_arrow, color: Colors.white, size: 20),
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceSummary() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _HoverScale(
                child: _SummaryStatCard(
                  label: 'AVG SCORE',
                  value: '84%',
                  valueColor: _primary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _HoverScale(
                child: _SummaryStatCard(
                  label: 'BEST SCORE',
                  value: '98%',
                  valueColor: _secondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _HoverScale(
                child: _SummaryStatCard(
                  label: 'COMPLETED',
                  value: '12',
                  valueColor: _onSurface,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _HoverScale(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(16),
                    border: const Border(
                      top: BorderSide(color: Color(0x33ba1a1a), width: 2), // _error with opacity
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text(
                            'STREAK',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                              color: _outline,
                            ),
                          ),
                          Icon(Icons.local_fire_department, color: _error, size: 14),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '5 Days',
                        style: TextStyle(
                          fontFamily: 'Lexend',
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAiInsights() {
    return _HoverScale(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _onTertiaryFixed,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _tertiaryContainer.withValues(alpha: 0.3),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.auto_awesome, color: _tertiaryFixedDim),
                    SizedBox(width: 8),
                    Text(
                      'AI Insights',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'Lexend',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2.0),
                      child: Icon(Icons.trending_up, color: _secondaryFixed, size: 16),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            fontFamily: 'Lexend',
                            fontSize: 14,
                            color: Colors.white,
                            height: 1.5,
                          ),
                          children: [
                            TextSpan(text: 'Biology performance improved by '),
                            TextSpan(text: '12%', style: TextStyle(color: _secondaryFixed, fontWeight: FontWeight.bold)),
                            TextSpan(text: ' this week.'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2.0),
                      child: Icon(Icons.lightbulb, color: _tertiaryFixed, size: 16),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            fontFamily: 'Lexend',
                            fontSize: 14,
                            color: Colors.white,
                            height: 1.5,
                          ),
                          children: [
                            TextSpan(text: 'Based on recent scores, we recommend practicing '),
                            TextSpan(text: 'Quantum Physics', style: TextStyle(decoration: TextDecoration.underline)),
                            TextSpan(text: ' fundamentals.'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _tertiaryContainer,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.white10),
                    ),
                  ),
                  child: const Text(
                    'View AI Career Pathways',
                    style: TextStyle(fontFamily: 'Lexend', fontSize: 14),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedUniversities(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text(
              'Featured Universities',
              style: TextStyle(
                fontFamily: 'Lexend',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            Icon(Icons.arrow_forward, color: _outline, size: 20),
          ],
        ),
        const SizedBox(height: 16),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: UniversityService().getUniversities(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 295, child: Center(child: CircularProgressIndicator()));
            }
            if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
              return const SizedBox(height: 295, child: Center(child: Text('No featured universities found.')));
            }
            final unis = snapshot.data!.take(3).toList();
            return SizedBox(
              height: 295,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: unis.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (context, index) {
                  final uni = unis[index];
                  final name = uni['name'] ?? 'Unknown';
                  return _buildUniversityCard(
                    name,
                    name.isNotEmpty ? name.substring(0, 1).toUpperCase() : 'U',
                    index % 2 == 0 ? _primaryContainer : _secondary,
                    '${uni['city'] ?? ''}, ${uni['country'] ?? ''}'.trim().replaceAll(RegExp(r'^, |,$'), ''),
                    [uni['type']?.toString().toUpperCase() ?? 'PUBLIC'],
                    getUniversityCoverImage(uni),
                    context,
                    uni,
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildUniversityCard(String name, String initials, Color initialColor, String location, List<String> tags, String imageUrl, BuildContext context, [Map<String, dynamic>? uni]) {
    return _HoverScale(
      child: GestureDetector(
        onTap: () => uni != null ? context.push('/university-detail', extra: uni) : context.go('/discover-universities'),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 256,
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Image section
                SizedBox(
                  height: 100,
                  width: 256,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(color: _surfaceContainerHigh),
                      ),
                      Positioned(
                        bottom: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: SizedBox(
                            width: 32,
                            height: 32,
                            child: Center(
                              child: Text(
                                initials,
                                style: TextStyle(
                                  color: initialColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Info section
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontFamily: 'Lexend',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 14, color: _outline),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              location,
                              style: const TextStyle(
                                fontFamily: 'Lexend',
                                fontSize: 12,
                                color: _outline,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: tags.map((tag) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: initialColor.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              tag,
                              style: TextStyle(
                                color: initialColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'View Details',
                          style: TextStyle(
                            fontFamily: 'Lexend',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUpcomingReminders() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Upcoming Reminders',
          style: TextStyle(
            fontFamily: 'Lexend',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 12),
        _buildReminderItem(
          '15',
          'MAY',
          _errorContainer,
          _onErrorContainer,
          'University Application Deadline',
          'Global early admissions',
          Icons.event,
          _error,
        ),
        const SizedBox(height: 12),
        _buildReminderItem(
          '22',
          'MAY',
          _secondaryContainer,
          _onSecondaryContainer,
          'National Mock Exam',
          'Physics & Chemistry focus',
          Icons.assignment,
          _secondary,
        ),
      ],
    );
  }

  Widget _buildReminderItem(String day, String month, Color dateBg, Color dateColor, String title, String subtitle, IconData icon, Color iconColor) {
    return _HoverScale(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 56,
              decoration: BoxDecoration(
                color: dateBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    day,
                    style: TextStyle(
                      color: dateColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.0,
                    ),
                  ),
                  Text(
                    month,
                    style: TextStyle(
                      color: dateColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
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
                    title,
                    style: const TextStyle(
                      fontFamily: 'Lexend',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Lexend',
                      fontSize: 12,
                      color: _outline,
                    ),
                  ),
                ],
              ),
            ),
            Icon(icon, color: iconColor),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Activity',
          style: TextStyle(
            fontFamily: 'Lexend',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.only(left: 24.0),
          child: Stack(
            children: [
              Positioned(
                left: 11, // align line with centers of circles (24/2 - line width/2 approximately)
                top: 8,
                bottom: 8,
                child: Container(
                  width: 2,
                  color: _surfaceContainerHighest,
                ),
              ),
              Column(
                children: [
                  _buildTimelineItem(
                    _primary,
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(fontFamily: 'Lexend', fontSize: 14, color: _onSurface),
                        children: [
                          TextSpan(text: 'Completed '),
                          TextSpan(text: 'Biology Smart Exam', style: TextStyle(fontWeight: FontWeight.bold, color: _primary)),
                        ],
                      ),
                    ),
                    '2 hours ago • Score: 92%',
                  ),
                  const SizedBox(height: 24),
                  _buildTimelineItem(
                    _secondary,
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(fontFamily: 'Lexend', fontSize: 14, color: _onSurface),
                        children: [
                          TextSpan(text: 'Revised '),
                          TextSpan(text: 'Mathematics', style: TextStyle(fontWeight: FontWeight.bold, color: _secondary)),
                        ],
                      ),
                    ),
                    'Yesterday • 45 minutes session',
                  ),
                  const SizedBox(height: 24),
                  _buildTimelineItem(
                    _outline,
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(fontFamily: 'Lexend', fontSize: 14, color: _onSurface),
                        children: [
                          TextSpan(text: 'Viewed '),
                          TextSpan(text: 'Global University', style: TextStyle(fontWeight: FontWeight.bold)),
                          TextSpan(text: ' Info'),
                        ],
                      ),
                    ),
                    '2 days ago',
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineItem(Color dotColor, Widget title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.only(top: 6, left: 7), // align center dot with line
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFfaf8ff), width: 4),
            boxShadow: [
              BoxShadow(
                color: dotColor.withValues(alpha: 0.5),
                blurRadius: 4,
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title,
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontFamily: 'Lexend',
                  fontSize: 12,
                  color: _outline,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final Border? border;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    this.border,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(16),
          border: border,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Lexend',
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: _onSurface,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(
                fontFamily: 'Lexend',
                fontSize: 12,
                color: _outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _SummaryStatCard({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
              color: _outline,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Lexend',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _HoverScale extends StatefulWidget {
  final Widget child;
  const _HoverScale({required this.child});

  @override
  State<_HoverScale> createState() => _HoverScaleState();
}

class _HoverScaleState extends State<_HoverScale> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _isHovered ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Could not load dashboard',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              message.contains('Connection') || message.contains('socket')
                  ? 'Make sure the Django server is running on port 8000.'
                  : message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
