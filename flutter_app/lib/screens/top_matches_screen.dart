import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dart:math' as math;
import '../widgets/custom_explore_nav_bar.dart';
import '../core/services/university_service.dart';
import '../core/utils/university_image_helper.dart';

class TopMatchesScreen extends StatelessWidget {
  const TopMatchesScreen({super.key});

  // Colors based on Tailwind config
  static const Color _primary = Color(0xFF00246f);
  static const Color _onPrimary = Color(0xFFffffff);
  static const Color _surface = Color(0xFFfaf8ff);
  static const Color _onSurface = Color(0xFF1a1b21);
  static const Color _onSurfaceVariant = Color(0xFF444651);
  static const Color _outline = Color(0xFF757682);
  static const Color _outlineVariant = Color(0xFFc5c6d3);
  static const Color _surfaceContainer = Color(0xFFeeedf4);
  static const Color _surfaceContainerHigh = Color(0xFFe9e7ef);
  static const Color _surfaceContainerLowest = Color(0xFFffffff);
  static const Color _primaryContainer = Color(0xFF1e3b8a);
  static const Color _onPrimaryContainer = Color(0xFF90a9ff);
  static const Color _tertiary = Color(0xFF350083);
  static const Color _onTertiary = Color(0xFFffffff);
  static const Color _tertiaryFixed = Color(0xFFe9ddff);
  static const Color _onTertiaryFixedVariant = Color(0xFF5516be);
  static const Color _secondary = Color(0xFF2d676d);
  static const Color _secondaryContainer = Color(0xFFb0eaf1);
  static const Color _surfaceDim = Color(0xFFdad9e0);
  static const Color _surfaceVariant = Color(0xFFe3e1e9);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      appBar: AppBar(
        backgroundColor: _surface.withOpacity(0.9),
        elevation: 0,
        scrolledUnderElevation: 1,
        automaticallyImplyLeading: false, // Custom header
        title: Row(
          children: [
            const Icon(Icons.school, color: _primary, size: 28),
            const SizedBox(width: 8),
            const Text(
              'BaroPlus',
              style: TextStyle(
                color: _primary,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                fontFamily: 'Lexend',
                letterSpacing: -1.0,
              ),
            ),
          ],
        ),
        actions: [
          _HoverScale(
            child: IconButton(
              icon: const Icon(Icons.notifications_outlined, color: _primary),
              onPressed: () {},
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildFilterChips(),
            const SizedBox(height: 16),
            _buildMatchCards(),
            const SizedBox(height: 32),
            _buildFloatingInfoCard(),
            const SizedBox(height: 100), // Padding for bottom nav
          ],
        ),
      ),
      floatingActionButton: _HoverScale(
        child: FloatingActionButton(
          onPressed: () {},
          backgroundColor: _primary,
          foregroundColor: _onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
            side: const BorderSide(color: _surface, width: 4),
          ),
          elevation: 8,
          child: const Icon(Icons.bolt, size: 28),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: const CustomExploreNavBar(currentIndex: 1),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Top Matches',
              style: TextStyle(
                color: _primary,
                fontSize: 26,
                fontWeight: FontWeight.bold,
                fontFamily: 'Lexend',
                height: 1.2,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Based on your academic profile & goals',
              style: TextStyle(
                color: _onSurfaceVariant,
                fontSize: 12,
                fontFamily: 'Lexend',
              ),
            ),
          ],
        ),
        const _PulseIcon(),
      ],
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          _buildChip('All Matches', isSelected: true),
          const SizedBox(width: 8),
          _buildChip('Ivy League'),
          const SizedBox(width: 8),
          _buildChip('AI & Tech'),
          const SizedBox(width: 8),
          _buildChip('Research'),
        ],
      ),
    );
  }

  Widget _buildChip(String label, {bool isSelected = false}) {
    return _HoverScale(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? _primary : _surfaceContainer,
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? null : Border.all(color: _outlineVariant.withOpacity(0.2)),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? _onPrimary : _onSurfaceVariant,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
            fontFamily: 'Lexend',
          ),
        ),
      ),
    );
  }

  Widget _buildMatchCards() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: UniversityService().getUniversities(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Padding(padding: EdgeInsets.all(32.0), child: CircularProgressIndicator()));
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Padding(padding: EdgeInsets.all(32.0), child: Text('No matches found.')));
        }
        final unis = snapshot.data!;
        final u0 = unis.isNotEmpty ? unis[0] : <String, dynamic>{};
        final u1 = unis.length > 1 ? unis[1] : <String, dynamic>{};
        final u2 = unis.length > 2 ? unis[2] : <String, dynamic>{};

        return Column(
          children: [
            _buildLargeMatchCard(
              name: u0['name'] ?? 'University 1',
              location: '${u0['city'] ?? ''}, ${u0['country'] ?? ''} • ${u0['type'] ?? 'Private'}'.trim().replaceAll(RegExp(r'^, |,$'), ''),
              matchScore: '98%',
              pillText: 'Best Match',
              pillBg: _primary.withOpacity(0.9),
              pillColor: _onPrimary,
              imageUrl: getUniversityCoverImage(u0),
              tags: [
                _TagInfo('Top Ranked', _secondaryContainer.withOpacity(0.3), _secondary, _secondary.withOpacity(0.1)),
                _TagInfo('Research Focus', _tertiaryFixed, _onTertiaryFixedVariant, _tertiary.withOpacity(0.1)),
                _TagInfo('Financial Aid Available', _surfaceContainerHigh, _onSurfaceVariant, Colors.transparent),
              ],
              actionText: 'View Match Insight',
              actionIcon: Icons.trending_up,
              actionBg: _primaryContainer,
              actionColor: Colors.white,
            ),
            if (u1.isNotEmpty) const SizedBox(height: 16),
            if (u1.isNotEmpty)
              _buildLargeMatchCard(
                name: u1['name'] ?? 'University 2',
                location: '${u1['city'] ?? ''}, ${u1['country'] ?? ''} • ${u1['type'] ?? 'Private'}'.trim().replaceAll(RegExp(r'^, |,$'), ''),
                matchScore: '95%',
                pillText: 'Research Focus',
                pillBg: _tertiary.withOpacity(0.9),
                pillColor: _onTertiary,
                imageUrl: getUniversityCoverImage(u1),
                tags: [
                  _TagInfo('Innovation Hub', _secondaryContainer.withOpacity(0.3), _secondary, _secondary.withOpacity(0.1)),
                  _TagInfo('Global Network', _tertiaryFixed, _onTertiaryFixedVariant, _tertiary.withOpacity(0.1)),
                  _TagInfo('Fully Funded', _surfaceContainerHigh, _onSurfaceVariant, Colors.transparent),
                ],
                actionText: 'Compare Program',
                actionIcon: Icons.compare_arrows,
                actionBg: _surfaceContainer,
                actionColor: _onSurface,
                actionBorder: _outlineVariant.withOpacity(0.3),
              ),
            if (u2.isNotEmpty) const SizedBox(height: 16),
            if (u2.isNotEmpty)
              _buildSimpleMatchCard(
                name: u2['name'] ?? 'University 3',
                location: '${u2['city'] ?? ''}, ${u2['country'] ?? ''} • Leading Research'.trim().replaceAll(RegExp(r'^, |,$'), ''),
                matchScore: '92%',
                imageUrl: getUniversityCoverImage(u2),
              ),
          ],
        );
      },
    );
  }

  Widget _buildLargeMatchCard({
    required String name,
    required String location,
    required String matchScore,
    required String pillText,
    required Color pillBg,
    required Color pillColor,
    required String imageUrl,
    required List<_TagInfo> tags,
    required String actionText,
    required IconData actionIcon,
    required Color actionBg,
    required Color actionColor,
    Color? actionBorder,
  }) {
    return _HoverCard(
      child: Container(
        decoration: BoxDecoration(
          color: _surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _outlineVariant.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            SizedBox(
              height: 192,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.6),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: pillBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        pillText.toUpperCase(),
                        style: TextStyle(
                          color: pillColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                          fontFamily: 'Lexend',
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                          )
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            matchScore,
                            style: const TextStyle(
                              color: _primary,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              fontFamily: 'Lexend',
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'AI MATCH',
                            style: TextStyle(
                              color: _onSurfaceVariant,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                              fontFamily: 'Lexend',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              color: _onSurface,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Lexend',
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.location_on, color: _onSurfaceVariant, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                location,
                                style: const TextStyle(
                                  color: _onSurfaceVariant,
                                  fontSize: 12,
                                  fontFamily: 'Lexend',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      _HoverScale(
                        child: IconButton(
                          icon: const Icon(Icons.bookmark_border, color: _primaryContainer),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: tags.map((t) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: t.bg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: t.border),
                          ),
                          child: Text(
                            t.text,
                            style: TextStyle(
                              color: t.color,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                              fontFamily: 'Lexend',
                            ),
                          ),
                        )).toList(),
                  ),
                  const SizedBox(height: 16),
                  _HoverScale(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: actionBg,
                        borderRadius: BorderRadius.circular(12),
                        border: actionBorder != null ? Border.all(color: actionBorder) : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            actionText,
                            style: TextStyle(
                              color: actionColor,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Lexend',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(actionIcon, color: actionColor, size: 18),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleMatchCard({
    required String name,
    required String location,
    required String matchScore,
    required String imageUrl,
  }) {
    return _HoverCard(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _outlineVariant.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          color: _onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Lexend',
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _primaryContainer.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          matchScore,
                          style: const TextStyle(
                            color: _primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Lexend',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                     location,
                    style: const TextStyle(
                      color: _onSurfaceVariant,
                      fontSize: 12,
                      fontFamily: 'Lexend',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: _primary),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingInfoCard() {
    return _HoverScale(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _primaryContainer,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _primary.withOpacity(0.2),
              blurRadius: 16,
              offset: const Offset(0, 4),
            )
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              bottom: -30,
              right: -30,
              child: Opacity(
                opacity: 0.1,
                child: Icon(
                  Icons.query_stats,
                  size: 160,
                  color: Colors.white,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.info_outline, color: _onPrimaryContainer, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'Why these matches?',
                      style: TextStyle(
                        color: _onPrimaryContainer,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Lexend',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Our AI analyzed 24 data points from your recent GPA, SAT scores, and 4 extracurricular activities to determine these high-compatibility institutions.',
                  style: TextStyle(
                    color: _onPrimaryContainer.withOpacity(0.8),
                    fontSize: 12,
                    fontFamily: 'Lexend',
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    SizedBox(
                      width: 56, // 3 overlapping circles
                      height: 24,
                      child: Stack(
                        children: [
                          Positioned(
                            left: 0,
                            child: _buildOverlapCircle(_surfaceDim),
                          ),
                          Positioned(
                            left: 16,
                            child: _buildOverlapCircle(_surfaceVariant),
                          ),
                          Positioned(
                            left: 32,
                            child: _buildOverlapCircle(_surfaceContainerHigh),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'BASED ON 12.4K SIMILAR PROFILES',
                      style: TextStyle(
                        color: _onPrimaryContainer,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                        fontFamily: 'Lexend',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverlapCircle(Color color) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: _primaryContainer, width: 2),
      ),
    );
  }

}

class _TagInfo {
  final String text;
  final Color bg;
  final Color color;
  final Color border;
  _TagInfo(this.text, this.bg, this.color, this.border);
}

// Reusable Hover Widgets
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
        scale: _isHovered ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class _HoverCard extends StatefulWidget {
  final Widget child;
  const _HoverCard({required this.child});

  @override
  State<_HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<_HoverCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _isHovered ? -4 : 0, 0),
        child: AnimatedScale(
           scale: _isHovered ? 1.01 : 1.0,
           duration: const Duration(milliseconds: 300),
           child: widget.child,
        ),
      ),
    );
  }
}

class _PulseIcon extends StatefulWidget {
  const _PulseIcon();

  @override
  State<_PulseIcon> createState() => _PulseIconState();
}

class _PulseIconState extends State<_PulseIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFF1e3b8a).withOpacity(0.2), // _primaryContainer/20
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.scale(
                scale: 0.8 + (_controller.value * 0.5),
                child: Opacity(
                  opacity: 1.0 - _controller.value,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF00246f), // _primary
                        width: 2,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const Icon(
            Icons.auto_awesome,
            color: Color(0xFF00246f), // _primary
          ),
        ],
      ),
    );
  }
}
