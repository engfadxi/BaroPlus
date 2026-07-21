import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/services/university_service.dart';

// Tailwind Colors for Faculties Screen
const Color _primary = Color(0xFF00246f);
const Color _primaryContainer = Color(0xFF1e3b8a);
const Color _onPrimaryContainer = Color(0xFF90a9ff);
const Color _secondaryContainer = Color(0xFFb0eaf1);
const Color _onSecondaryContainer = Color(0xFF316b71);
const Color _tertiaryFixed = Color(0xFFd0bcff); 
const Color _onTertiaryFixed = Color(0xFF23005c);
const Color _errorContainer = Color(0xFFffdad6);
const Color _onErrorContainer = Color(0xFF93000a);
const Color _surface = Color(0xFFfaf8ff);
const Color _surfaceContainer = Color(0xFFeeedf4);
const Color _surfaceContainerHighest = Color(0xFFe3e1e9);
const Color _onSurface = Color(0xFF1a1b21);
const Color _onSurfaceVariant = Color(0xFF444651);
const Color _outline = Color(0xFF757682);
const Color _outlineVariant = Color(0xFFc5c6d3);

class FacultiesProgramsScreen extends StatefulWidget {
  const FacultiesProgramsScreen({super.key});

  @override
  State<FacultiesProgramsScreen> createState() => _FacultiesProgramsScreenState();
}

class _FacultiesProgramsScreenState extends State<FacultiesProgramsScreen> {
  final UniversityService _service = UniversityService();
  late Future<List<Map<String, dynamic>>> _programsFuture;

  @override
  void initState() {
    super.initState();
    _programsFuture = _service.getAllPrograms();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      body: Stack(
        children: [
          // Main Content
          CustomScrollView(
            slivers: [
              _buildAppBar(context),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWelcomeHero(),
                      const SizedBox(height: 32),
                      _buildFacultiesGrid(),
                      const SizedBox(height: 32),
                      _buildPopularPrograms(),
                      const SizedBox(height: 32),
                      _buildRecommendedForYou(),
                      const SizedBox(height: 32), // Padding for FAB
                    ],
                  ),
                ),
              ),
            ],
          ),
          
          // FAB
          Positioned(
            right: 16,
            bottom: 24,
            child: _HoverCard(
              onTap: () {},
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _primary.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: const Icon(Icons.compare_arrows, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: _surface.withOpacity(0.9),
      elevation: 0,
      scrolledUnderElevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: _onSurfaceVariant),
        onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.school, color: _primary, size: 24),
          const SizedBox(width: 8),
          const Text(
            'BaroPlus',
            style: TextStyle(
              color: _primary,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              fontFamily: 'Lexend',
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: _onSurfaceVariant),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildWelcomeHero() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ACADEMIC DIRECTORY',
          style: TextStyle(
            color: _primary,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Discover your future path.',
          style: TextStyle(
            color: _onSurface,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            fontFamily: 'Lexend',
            height: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _outlineVariant),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const TextField(
            decoration: InputDecoration(
              hintText: 'Search programs or faculties...',
              hintStyle: TextStyle(color: _outline),
              prefixIcon: Icon(Icons.manage_search, color: _outline),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFacultiesGrid() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              'Faculties',
              style: TextStyle(
                color: _onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Lexend',
              ),
            ),
            TextButton(
              onPressed: () => context.push('/discover-universities'),
              style: TextButton.styleFrom(
                minimumSize: Size.zero,
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'VIEW ALL',
                style: TextStyle(
                  color: _primary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.0,
          children: [
            _buildFacultyCard(
              title: 'Medicine & Health',
              subtitle: '12 Programs • 3,200 Students',
              icon: Icons.health_and_safety,
              iconBgColor: _errorContainer,
              iconColor: _onErrorContainer,
              fieldOfStudy: 'Biological Sciences',
            ),
            _buildFacultyCard(
              title: 'Engineering',
              subtitle: '8 Programs',
              icon: Icons.architecture,
              iconBgColor: _primaryContainer,
              iconColor: _onPrimaryContainer,
              fieldOfStudy: 'Computer Science & Engineering',
            ),
            _buildFacultyCard(
              title: 'Business',
              subtitle: '15 Programs',
              icon: Icons.payments,
              iconBgColor: _secondaryContainer,
              iconColor: _onSecondaryContainer,
              fieldOfStudy: 'Business Administration',
            ),
            _buildFacultyCard(
              title: 'Arts & Design',
              subtitle: '10 Programs',
              icon: Icons.palette,
              iconBgColor: _tertiaryFixed,
              iconColor: _onTertiaryFixed,
              fieldOfStudy: 'Arts & Humanities',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFacultyCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    String? fieldOfStudy,
  }) {
    return _HoverCard(
      onTap: () => context.push(
        '/discover-universities',
        extra: {'fieldOfStudy': fieldOfStudy ?? title},
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _surfaceContainer),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(
                color: _onSurface,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: 'Lexend',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: _onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularPrograms() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              'Popular Programs',
              style: TextStyle(
                color: _onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Lexend',
              ),
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _outlineVariant),
              ),
              child: const Icon(Icons.tune, color: _outline, size: 16),
            ),
          ],
        ),
        const SizedBox(height: 16),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _programsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
              return Column(
                children: [
                  _buildProgramCard(1, 'Computer Science', '4 Years', 'Bachelor', true),
                  const SizedBox(height: 12),
                  _buildProgramCard(2, 'Clinical Medicine', '6 Years', 'Master', true),
                  const SizedBox(height: 12),
                  _buildProgramCard(3, 'Architecture & UX', '5 Years', 'Bachelor', false),
                ],
              );
            }

            final programs = snapshot.data!.take(3).toList();
            return Column(
              children: programs.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: _buildProgramCard(
                  p['id'] ?? 1,
                  p['name'] ?? 'Unknown Program',
                  '${p['duration_years'] ?? '?'} Years',
                  p['degree_type']?.toString().toUpperCase() ?? 'DEGREE',
                  true,
                ),
              )).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildProgramCard(int id, String title, String duration, String level, bool verified) {
    return _HoverCard(
      onTap: () => context.push('/program-detail/$id'),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _surfaceContainer),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: _surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.science, color: _outlineVariant),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: _onSurface,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Lexend',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        verified ? Icons.verified : Icons.info_outline,
                        color: verified ? _primary : _outline,
                        size: 16,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.schedule, color: _onSurfaceVariant, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        duration,
                        style: const TextStyle(color: _onSurfaceVariant, fontSize: 12),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.school, color: _onSurfaceVariant, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        level,
                        style: const TextStyle(color: _onSurfaceVariant, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Align(
              alignment: Alignment.topRight,
              child: Icon(Icons.bookmark_border, color: _outline),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendedForYou() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recommended for You',
          style: TextStyle(
            color: _onSurface,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Lexend',
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 180,
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _programsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                 return const Center(child: CircularProgressIndicator());
              }
              var list = <Widget>[];
              if (snapshot.hasData && snapshot.data!.length >= 2) {
                final recs = snapshot.data!.skip(3).take(2).toList();
                if (recs.isNotEmpty) {
                  list.add(_buildRecommendedCard(
                    id: recs[0]['id'] ?? 4,
                    title: recs[0]['name'] ?? 'Behavioral Economics',
                    badge: 'BASED ON YOUR PROFILE',
                    bgColor: _primary,
                    onBgColor: Colors.white,
                    btnColor: const Color(0xFF00164d),
                  ));
                }
                if (recs.length > 1) {
                  list.add(const SizedBox(width: 12));
                  list.add(_buildRecommendedCard(
                    id: recs[1]['id'] ?? 5,
                    title: recs[1]['name'] ?? 'Bio-Engineering',
                    badge: 'TRENDING IN SCIENCE',
                    bgColor: const Color(0xFFb0eaf1), // secondary
                    onBgColor: const Color(0xFF002023), // on-secondary
                    btnColor: const Color(0xFF97d0d7), // secondary-fixed-dim
                  ));
                }
              }

              if (list.isEmpty) {
                list = [
                  _buildRecommendedCard(
                    id: 4,
                    title: 'Behavioral Economics',
                    badge: 'BASED ON YOUR PROFILE',
                    bgColor: _primary,
                    onBgColor: Colors.white,
                    btnColor: const Color(0xFF00164d),
                  ),
                  const SizedBox(width: 12),
                  _buildRecommendedCard(
                    id: 5,
                    title: 'Bio-Engineering',
                    badge: 'TRENDING IN SCIENCE',
                    bgColor: const Color(0xFFb0eaf1), 
                    onBgColor: const Color(0xFF002023), 
                    btnColor: const Color(0xFF97d0d7), 
                  ),
                ];
              }

              return ListView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                children: list,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendedCard({
    required int id,
    required String title,
    required String badge,
    required Color bgColor,
    required Color onBgColor,
    required Color btnColor,
  }) {
    return _HoverCard(
      onTap: () => context.push('/program-detail/$id'),
      child: Container(
        width: 240,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: bgColor.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              badge,
              style: TextStyle(
                color: onBgColor.withOpacity(0.8),
                fontSize: 9,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: onBgColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Lexend',
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: btnColor,
                foregroundColor: onBgColor,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              child: const Text(
                'EXPLORE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: _surface.withOpacity(0.9),
        border: Border(top: BorderSide(color: _outlineVariant.withOpacity(0.3))),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        boxShadow: [
          BoxShadow(
            color: _primary.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavTab(Icons.explore, 'Explore', true, onTap: () => context.push('/discover-universities')),
              _buildNavTab(Icons.auto_awesome, 'Matches', false, onTap: () => context.push('/top-matches')),
              _buildNavTab(Icons.bookmark, 'Saved', false, onTap: () => context.push('/saved-universities')),
              _buildNavTab(Icons.person, 'Profile', false, onTap: () => context.push('/profile')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavTab(IconData icon, String label, bool isActive, {VoidCallback? onTap}) {
    return _HoverCard(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? _secondaryContainer.withOpacity(0.5) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isActive ? _primary : _onSurfaceVariant, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? _primary : _onSurfaceVariant,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HoverCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _HoverCard({required this.child, this.onTap});

  @override
  State<_HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<_HoverCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          transform: Matrix4.identity()..scale(_isPressed ? 0.96 : (_isHovered ? 1.02 : 1.0)),
          transformAlignment: Alignment.center,
          child: widget.child,
        ),
      ),
    );
  }
}
