import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/services/university_service.dart';

const Color _pdPrimary = Color(0xFF00246f);
const Color _pdPrimaryContainer = Color(0xFF1e3b8a);
const Color _pdOnPrimaryContainer = Color(0xFF90a9ff);
const Color _pdSecondaryContainer = Color(0xFFb0eaf1);
const Color _pdOnSecondaryContainer = Color(0xFF316b71);
const Color _pdTertiary = Color(0xFF350083);
const Color _pdTertiaryFixed = Color(0xFFe9ddff);
const Color _pdOnTertiary = Color(0xFFffffff);
const Color _pdTertiaryContainer = Color(0xFF4f05b8);
const Color _pdSurface = Color(0xFFfaf8ff);
const Color _pdSurfaceContainer = Color(0xFFeeedf4);
const Color _pdSurfaceContainerHigh = Color(0xFFe9e7ef);
const Color _pdSurfaceContainerHighest = Color(0xFFe3e1e9);
const Color _pdSurfaceContainerLowest = Color(0xFFffffff);
const Color _pdOnSurface = Color(0xFF1a1b21);
const Color _pdOnSurfaceVariant = Color(0xFF444651);
const Color _pdOutlineVariant = Color(0xFFc5c6d3);

class ProgramDetailScreen extends StatefulWidget {
  final int programId;
  const ProgramDetailScreen({super.key, required this.programId});

  @override
  State<ProgramDetailScreen> createState() => _ProgramDetailScreenState();
}

class _ProgramDetailScreenState extends State<ProgramDetailScreen> {
  final UniversityService _service = UniversityService();
  late Future<Map<String, dynamic>> _programFuture;
  bool _selected = true;

  @override
  void initState() {
    super.initState();
    _programFuture = _service.getProgramDetails(widget.programId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pdSurface,
      body: FutureBuilder<Map<String, dynamic>>(
        future: _programFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _pdPrimary));
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: _pdPrimary, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      'Could not load program details.\n${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: _pdOnSurfaceVariant),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => setState(() {
                        _programFuture = _service.getProgramDetails(widget.programId);
                      }),
                      style: ElevatedButton.styleFrom(backgroundColor: _pdPrimary, foregroundColor: Colors.white),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final program = snapshot.data!;
          return Scaffold(
            backgroundColor: _pdSurface,
            // Use Scaffold's built-in bottom bar so scrolling is never blocked
            bottomNavigationBar: _buildStickyFooter(program),
            body: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                _buildSliverAppBar(program),
              ],
              body: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatsBar(program),
                    const SizedBox(height: 8),
                    _buildOverview(program),
                    _buildCurriculum(program),
                    _buildCareerPathways(),
                    _buildAdmissionRules(program),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ─── App Bar with Hero Image ───────────────────────────────────────────────

  Widget _buildSliverAppBar(Map<String, dynamic> program) {
    return SliverAppBar(
      expandedHeight: 240,
      pinned: true,
      stretch: true,
      backgroundColor: _pdPrimary,
      scrolledUnderElevation: 0,
      leading: _HoverCard(
        onTap: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      actions: [
        _HoverCard(
          onTap: () {},
          child: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.share, color: Colors.white),
          ),
        ),
      ],
      title: Text(
        program['name'] ?? 'Program Details',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          fontFamily: 'Lexend',
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Background image
            Image.network(
              'https://images.unsplash.com/photo-1541339907198-e08756dedf3f?auto=format&fit=crop&q=80&w=800',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: _pdPrimary),
            ),
            // Gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    _pdPrimary.withOpacity(0.85),
                  ],
                ),
              ),
            ),
            // Hero text
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _pdSecondaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'ACADEMIC EXCELLENCE',
                      style: TextStyle(
                        color: _pdOnSecondaryContainer,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    program['name'] ?? 'Program',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Lexend',
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${program['field_of_study'] ?? 'Field of Study'} • ${program['university_name'] ?? ''}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Stats Bar ─────────────────────────────────────────────────────────────

  Widget _buildStatsBar(Map<String, dynamic> program) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: _pdSurfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _pdSurfaceContainerHighest),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildStatItem(
              icon: Icons.schedule,
              label: 'DURATION',
              value: '${program['duration_years'] ?? '?'} Yrs',
            ),
            Container(width: 1, height: 40, color: _pdSurfaceContainerHighest),
            _buildStatItem(
              icon: Icons.school,
              label: 'DEGREE',
              value: _capitalize(program['degree_type'] ?? 'Bachelor'),
            ),
            Container(width: 1, height: 40, color: _pdSurfaceContainerHighest),
            _buildStatItem(
              icon: Icons.stars,
              label: 'CREDITS',
              value: '${program['total_credits'] ?? '180'} ECTS',
            ),
            Container(width: 1, height: 40, color: _pdSurfaceContainerHighest),
            _buildStatItem(
              icon: Icons.language,
              label: 'LANGUAGE',
              value: program['language'] ?? 'English',
            ),
          ],
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  Widget _buildStatItem({required IconData icon, required String label, required String value}) {
    return Column(
      children: [
        Icon(icon, color: _pdPrimary, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: _pdOnSurfaceVariant,
            fontSize: 9,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: _pdPrimary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            fontFamily: 'Lexend',
          ),
        ),
      ],
    );
  }

  // ─── Overview ──────────────────────────────────────────────────────────────

  Widget _buildOverview(Map<String, dynamic> program) {
    final desc = (program['description'] as String?)?.isNotEmpty == true
        ? program['description']
        : 'Dive into the fascinating intersection of psychology and economics. This program explores why humans often make irrational financial decisions and how behavioral insights can be used to design better policies, products, and experiences.';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 24,
                decoration: BoxDecoration(
                  color: _pdPrimary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Program Overview',
                style: TextStyle(
                  color: _pdPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Lexend',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _pdSurfaceContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _pdSurfaceContainerHighest),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  desc,
                  style: const TextStyle(
                    color: _pdOnSurfaceVariant,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildTag('#Strategy'),
                    _buildTag('#DecisionMaking'),
                    _buildTag('#DataAnalytics'),
                    if (program['language'] != null)
                      _buildTag('#${program['language']}'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: _pdPrimary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _pdPrimary.withOpacity(0.2)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: _pdPrimary,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ─── Curriculum ────────────────────────────────────────────────────────────

  Widget _buildCurriculum(Map<String, dynamic> program) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Core Curriculum',
                style: TextStyle(
                  color: _pdPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Lexend',
                ),
              ),
              const Text(
                '24 MODULES TOTAL',
                style: TextStyle(
                  color: _pdOnSurfaceVariant,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildAccordionItem(
            index: '01',
            title: 'Microeconomics',
            subtitle: 'Foundations of Choice',
            isExpanded: false,
          ),
          const SizedBox(height: 10),
          _buildAccordionItem(
            index: '02',
            title: 'Data Analysis',
            subtitle: 'Statistical Modeling',
            isExpanded: true,
            bullets: [
              'Probability Theory',
              'Regression Models',
              'R & Python for Economists',
            ],
          ),
          const SizedBox(height: 10),
          _buildAccordionItem(
            index: '03',
            title: 'Psychology of Choice',
            subtitle: 'Cognitive Biases',
            isExpanded: false,
          ),
        ],
      ),
    );
  }

  Widget _buildAccordionItem({
    required String index,
    required String title,
    required String subtitle,
    required bool isExpanded,
    List<String>? bullets,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isExpanded ? _pdSurfaceContainerHighest : _pdSurfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isExpanded ? _pdPrimary.withOpacity(0.25) : _pdSurfaceContainerHighest,
        ),
        boxShadow: isExpanded
            ? [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 2))]
            : null,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: isExpanded,
          iconColor: _pdPrimary,
          collapsedIconColor: _pdPrimary,
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(72, 0, 16, 16),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isExpanded ? _pdPrimary : _pdPrimaryContainer,
              borderRadius: BorderRadius.circular(8),
              boxShadow: isExpanded
                  ? [BoxShadow(color: _pdPrimary.withOpacity(0.3), blurRadius: 8)]
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              index,
              style: TextStyle(
                color: isExpanded ? Colors.white : _pdOnPrimaryContainer,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          title: Text(
            title,
            style: const TextStyle(
              color: _pdPrimary,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              fontFamily: 'Lexend',
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(color: _pdOnSurfaceVariant, fontSize: 12),
          ),
          children: bullets != null
              ? bullets.map((b) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(color: _pdPrimary, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 10),
                        Text(b, style: const TextStyle(color: _pdOnSurfaceVariant, fontSize: 14)),
                      ],
                    ),
                  )).toList()
              : [],
        ),
      ),
    );
  }

  // ─── Career Pathways (horizontal scroll) ──────────────────────────────────

  Widget _buildCareerPathways() {
    final careers = [
      {'title': 'Policy Analyst', 'subtitle': 'Government & NGOs', 'icon': Icons.insights, 'bg': _pdPrimary, 'fg': Colors.white, 'iconBg': Colors.white24},
      {'title': 'Data Scientist', 'subtitle': 'Tech & Finance', 'icon': Icons.query_stats, 'bg': _pdSecondaryContainer, 'fg': _pdOnSecondaryContainer, 'iconBg': _pdOnSecondaryContainer.withOpacity(0.1)},
      {'title': 'UX Researcher', 'subtitle': 'Product Design', 'icon': Icons.person_search, 'bg': _pdSurfaceContainerHigh, 'fg': _pdOnSurface, 'iconBg': _pdPrimary.withOpacity(0.1)},
      {'title': 'Consultant', 'subtitle': 'Strategy & Mgmt', 'icon': Icons.business_center, 'bg': const Color(0xFFe9ddff), 'fg': const Color(0xFF23005c), 'iconBg': const Color(0xFF23005c).withOpacity(0.1)},
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Career Pathways',
              style: TextStyle(
                color: _pdPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Lexend',
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              clipBehavior: Clip.none,
              itemCount: careers.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final c = careers[i];
                final bg = c['bg'] as Color;
                final fg = c['fg'] as Color;
                final iconBg = c['iconBg'] as Color;
                return _HoverCard(
                  onTap: () {},
                  child: Container(
                    width: 155,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(16),
                      border: bg == _pdSurfaceContainerHigh
                          ? Border.all(color: _pdSurfaceContainerHighest)
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: bg.withOpacity(0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                          child: Icon(c['icon'] as IconData, color: fg, size: 22),
                        ),
                        const Spacer(),
                        Text(
                          c['title'] as String,
                          style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.bold, fontFamily: 'Lexend'),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          c['subtitle'] as String,
                          style: TextStyle(color: fg.withOpacity(0.75), fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ─── Admission Rules ───────────────────────────────────────────────────────

  Widget _buildAdmissionRules(Map<String, dynamic> program) {
    final List requirements = program['requirements'] ?? [];

    final defaultRules = [
      'High School Diploma with emphasis in Mathematics.',
      'English Proficiency (TOEFL iBT 90 or IELTS 6.5).',
      'Personal statement (max 500 words).',
      'Digital Entrance Interview.',
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
      child: _HoverCard(
        onTap: () {
          context.push('/admission-requirements/${program['id'] ?? 1}');
        },
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _pdTertiaryContainer.withOpacity(0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _pdTertiaryFixed),
          ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(color: _pdTertiary, shape: BoxShape.circle),
                  child: const Icon(Icons.assignment_turned_in, color: _pdOnTertiary, size: 20),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Admission Rules',
                  style: TextStyle(
                    color: _pdTertiary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Lexend',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...( requirements.isEmpty ? defaultRules : requirements.map<String>((req) {
              if (req['requirement_type'] == 'subject_score') {
                return '${req['subject_name']}: min ${req['minimum_score']}%';
              } else if (req['requirement_type'] == 'test_score') {
                return '${req['test_name']} score: ${req['test_minimum']}';
              }
              return req['requirement_text'] ?? 'Required';
            }).toList()).map((rule) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(Icons.check_circle, color: _pdTertiary, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(rule, style: const TextStyle(color: _pdOnSurfaceVariant, fontSize: 14, height: 1.4)),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
      ),
    );
  }

  // ─── Sticky Footer ─────────────────────────────────────────────────────────

  Widget _buildStickyFooter(Map<String, dynamic> program) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: _pdSurface,
        border: Border(top: BorderSide(color: _pdOutlineVariant.withOpacity(0.4))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Toggle
            Row(
              children: [
                Switch(
                  value: _selected,
                  onChanged: (val) => setState(() => _selected = val),
                  activeColor: Colors.white,
                  activeTrackColor: _pdPrimary,
                  inactiveTrackColor: _pdSurfaceContainerHighest,
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'SELECT PROGRAM',
                      style: TextStyle(
                        color: _pdOnSurfaceVariant,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                    Text(
                      'Add to Application',
                      style: TextStyle(
                        color: _selected ? _pdPrimary : _pdOnSurfaceVariant,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Spacer(),
            // Apply button
            _HoverCard(
              onTap: () => context.push(
                '/university-application',
                extra: <String, dynamic>{
                  'id': program['id'] ?? 1,
                  'name': program['university_name'] ?? 'University',
                  'program_id': program['id'] ?? 1,
                  'program_name': program['name'] ?? '',
                  'field_of_study': program['field_of_study'] ?? 'Computer Science & Engineering',
                },
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: _pdPrimary,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: _pdPrimary.withOpacity(0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Proceed to Apply',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Hover Card ────────────────────────────────────────────────────────────────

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
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          transform: Matrix4.identity()
            ..scale(_isPressed ? 0.96 : (_isHovered ? 1.02 : 1.0)),
          transformAlignment: Alignment.center,
          child: widget.child,
        ),
      ),
    );
  }
}
