import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/services/university_service.dart';

// ─── Design Tokens ──────────────────────────────────────────────────────────
const Color _cmPrimary = Color(0xFF00246f);
const Color _cmPrimaryContainer = Color(0xFF1e3b8a);
const Color _cmOnPrimaryContainer = Color(0xFF90a9ff);
const Color _cmSecondary = Color(0xFF316b71);
const Color _cmSecondaryContainer = Color(0xFFb0eaf1);
const Color _cmOnSecondaryFixedVariant = Color(0xFF0c4e55);
const Color _cmTertiary = Color(0xFF350083);
const Color _cmTertiaryContainer = Color(0xFF4f05b8);
const Color _cmOnTertiaryFixedVariant = Color(0xFF5516be);
const Color _cmError = Color(0xFFba1a1a);
const Color _cmErrorContainer = Color(0xFFffdad6);
const Color _cmOnErrorContainer = Color(0xFF93000a);
const Color _cmSurface = Color(0xFFfaf8ff);
const Color _cmSurfaceContainer = Color(0xFFeeedf4);
const Color _cmSurfaceContainerLow = Color(0xFFf4f3fa);
const Color _cmSurfaceContainerHigh = Color(0xFFe9e7ef);
const Color _cmOnSurface = Color(0xFF1a1b21);
const Color _cmOnSurfaceVariant = Color(0xFF444651);
const Color _cmOutline = Color(0xFF757682);
const Color _cmOutlineVariant = Color(0xFFc5c6d3);

// Deterministic cutoff scores based on university/program indices
// since backend doesn't have explicit cutoff_mark fields.
double _seedScore(int uniId, int progIndex) {
  final seeds = [88.5, 82.0, 76.8, 74.2, 91.0, 89.4, 78.5, 71.0, 85.2, 80.0];
  final base = seeds[(uniId + progIndex) % seeds.length];
  return base;
}

String _trendForUni(int uniId) {
  switch (uniId % 3) {
    case 0:
      return 'HIGH';
    case 1:
      return 'STABLE';
    default:
      return 'DROP';
  }
}

class CutoffMarksScreen extends StatefulWidget {
  const CutoffMarksScreen({super.key});

  @override
  State<CutoffMarksScreen> createState() => _CutoffMarksScreenState();
}

class _CutoffMarksScreenState extends State<CutoffMarksScreen> {
  final UniversityService _service = UniversityService();
  late Future<_CutoffData> _dataFuture;
  final TextEditingController _searchController = TextEditingController();
  String _searchTerm = '';

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
    _searchController.addListener(() {
      setState(() => _searchTerm = _searchController.text.toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<_CutoffData> _loadData() async {
    final unis = await _service.getUniversities();
    final programs = await _service.getAllPrograms();
    return _CutoffData(universities: unis, programs: programs);
  }

  // Group programs by university name
  Map<String, List<Map<String, dynamic>>> _groupByUniversity(
      List<Map<String, dynamic>> programs) {
    final Map<String, List<Map<String, dynamic>>> grouped = {};
    for (final prog in programs) {
      final uniName = prog['university_name'] as String? ?? 'Unknown';
      grouped.putIfAbsent(uniName, () => []).add(prog);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cmSurface,
      body: FutureBuilder<_CutoffData>(
        future: _dataFuture,
        builder: (context, snapshot) {
          return CustomScrollView(
            slivers: [
              _buildSliverAppBar(),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      _buildHeroSection(),
                      const SizedBox(height: 20),
                      _buildSearchBar(),
                      const SizedBox(height: 20),
                      _buildStatsBento(snapshot),
                      const SizedBox(height: 28),
                      _buildListSection(snapshot),
                      const SizedBox(height: 24),
                      _buildAchievementBanner(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: _buildFab(),
    );
  }

  // ─── App Bar ────────────────────────────────────────────────────────────
  Widget _buildSliverAppBar() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: _cmSurface.withOpacity(0.9),
      elevation: 0,
      scrolledUnderElevation: 2,
      shadowColor: Colors.black.withOpacity(0.08),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: _cmPrimary),
        onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.school, color: _cmPrimary),
          SizedBox(width: 8),
          Text(
            'BaroPlus',
            style: TextStyle(
              color: _cmPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              fontFamily: 'Lexend',
            ),
          ),
        ],
      ),
      centerTitle: true,
      actions: [
        _HoverIcon(
          icon: Icons.search,
          color: _cmOnSurfaceVariant,
          onTap: () {},
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  // ─── Hero ────────────────────────────────────────────────────────────────
  Widget _buildHeroSection() {
    return _HoverCard(
      onTap: null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _cmPrimaryContainer,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _cmPrimary.withOpacity(0.18),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Cut-off Thresholds',
                  style: TextStyle(
                    color: Color(0xFF90a9ff),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Lexend',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Stay ahead of the competition. Tracking programs across universities.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            Positioned(
              right: -12,
              bottom: -20,
              child: Icon(
                Icons.trending_up,
                size: 110,
                color: Colors.white.withOpacity(0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Search Bar ──────────────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _cmOutlineVariant.withOpacity(0.4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          const Icon(Icons.filter_list, color: _cmOutline, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              style: const TextStyle(
                fontFamily: 'Lexend',
                fontSize: 14,
                color: _cmOnSurface,
              ),
              decoration: const InputDecoration(
                hintText: 'Search university or program...',
                hintStyle: TextStyle(color: _cmOutline, fontSize: 13),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          _HoverCard(
            onTap: () {},
            child: Container(
              margin: const EdgeInsets.all(6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _cmPrimary,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: _cmPrimary.withOpacity(0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.tune, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Stats Bento ─────────────────────────────────────────────────────────
  Widget _buildStatsBento(AsyncSnapshot<_CutoffData> snap) {
    int totalPrograms = 0;
    double topScore = 91.0;
    if (snap.hasData) {
      totalPrograms = snap.data!.programs.length;
    }

    return Row(
      children: [
        Expanded(
          child: _HoverCard(
            onTap: null,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _cmOutlineVariant.withOpacity(0.4)),
              ),
              child: Column(
                children: [
                  const Text(
                    'AVG. INCREASE',
                    style: TextStyle(
                      color: _cmOnSurfaceVariant,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        '+4.2%',
                        style: TextStyle(
                          color: _cmPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Lexend',
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.north_east, color: _cmError, size: 18),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _HoverCard(
            onTap: null,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _cmOutlineVariant.withOpacity(0.4)),
              ),
              child: Column(
                children: [
                  const Text(
                    'TOP ADMISSION',
                    style: TextStyle(
                      color: _cmOnSurfaceVariant,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        topScore.toStringAsFixed(1),
                        style: const TextStyle(
                          color: _cmPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Lexend',
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.verified, color: _cmSecondary, size: 18),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── List Section ────────────────────────────────────────────────────────
  Widget _buildListSection(AsyncSnapshot<_CutoffData> snap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Top Universities',
              style: TextStyle(
                color: _cmOnSurface,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'Lexend',
              ),
            ),
            _HoverCard(
              onTap: () {},
              child: const Text(
                'View History',
                style: TextStyle(
                  color: _cmPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (snap.connectionState == ConnectionState.waiting)
          _buildLoadingCards()
        else if (snap.hasError)
          _buildErrorCard(snap.error.toString())
        else if (snap.hasData)
          _buildUniversityCards(snap.data!),
      ],
    );
  }

  Widget _buildLoadingCards() {
    return Column(
      children: List.generate(
        3,
        (_) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 140,
          decoration: BoxDecoration(
            color: _cmSurfaceContainerHigh,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: _cmPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorCard(String error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cmErrorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: _cmError),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Failed to load data. $error',
              style: const TextStyle(color: _cmOnErrorContainer, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUniversityCards(_CutoffData data) {
    // Group all programs by university_name
    final grouped = _groupByUniversity(data.programs);

    // Apply search filter
    final filteredEntries = grouped.entries.where((entry) {
      if (_searchTerm.isEmpty) return true;
      final uniMatch = entry.key.toLowerCase().contains(_searchTerm);
      final progMatch = entry.value.any((p) =>
          (p['field_of_study'] as String? ?? '').toLowerCase().contains(_searchTerm) ||
          (p['name'] as String? ?? '').toLowerCase().contains(_searchTerm));
      return uniMatch || progMatch;
    }).toList();

    if (filteredEntries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: const [
              Icon(Icons.search_off, color: _cmOutline, size: 48),
              SizedBox(height: 12),
              Text('No universities match your search.',
                  style: TextStyle(color: _cmOnSurfaceVariant, fontSize: 13)),
            ],
          ),
        ),
      );
    }

    return Column(
      children: filteredEntries.asMap().entries.map((mapEntry) {
        final idx = mapEntry.key;
        final entry = mapEntry.value;
        final uniName = entry.key;
        final programs = entry.value;

        // Find the university record
        final uniRecord = data.universities.firstWhere(
          (u) => u['name'] == uniName,
          orElse: () => <String, dynamic>{'id': idx + 1, 'name': uniName, 'type': 'public', 'city': ''},
        );

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildUniversityCard(uniRecord, programs, idx),
        );
      }).toList(),
    );
  }

  Widget _buildUniversityCard(
      Map<String, dynamic> uni, List<Map<String, dynamic>> programs, int cardIdx) {
    final uniId = uni['id'] as int? ?? cardIdx + 1;
    final uniName = uni['name'] as String? ?? 'University';
    final uniType = uni['type'] as String? ?? 'public';
    final uniCity = uni['city'] as String? ?? '';
    final trend = _trendForUni(uniId);

    // Take up to 2 programs for the grid display
    final displayPrograms = programs.take(2).toList();

    return _HoverCard(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.82),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _cmOutlineVariant.withOpacity(0.35)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildUniversityAvatar(uniName, uniId),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              uniName,
                              style: const TextStyle(
                                color: _cmOnSurface,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Lexend',
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              uniCity.isNotEmpty ? '$uniCity · ${uniType.toUpperCase()}' : uniType.toUpperCase(),
                              style: const TextStyle(
                                color: _cmOnSurfaceVariant,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildTrendBadge(trend),
              ],
            ),
            const SizedBox(height: 16),
            // Programs Grid
            if (displayPrograms.isEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _cmSurfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'No programs available',
                  style: TextStyle(color: _cmOutline, fontSize: 12),
                ),
              )
            else
              Row(
                children: displayPrograms.asMap().entries.map((entry) {
                  final progIdx = entry.key;
                  final prog = entry.value;
                  final score = _seedScore(uniId, progIdx);
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: progIdx == 0 ? 12 : 0),
                      child: _buildProgramScore(prog, score),
                    ),
                  );
                }).toList(),
              ),
            // Show more programs count
            if (programs.length > 2) ...[
              const SizedBox(height: 10),
              Center(
                child: Text(
                  '+ ${programs.length - 2} more programs',
                  style: const TextStyle(
                    color: _cmPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUniversityAvatar(String uniName, int uniId) {
    // Use colored initials since no logo URL is set
    final colors = [
      _cmPrimaryContainer,
      _cmSecondaryContainer,
      const Color(0xFFd0bcff),
      const Color(0xFFffdad6),
      _cmSurfaceContainerHigh,
    ];
    final bgColor = colors[uniId % colors.length];
    final initials = uniName
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join('');

    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _cmOutlineVariant.withOpacity(0.3)),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: _cmPrimary.withOpacity(0.8),
          fontSize: 15,
          fontWeight: FontWeight.w900,
          fontFamily: 'Lexend',
        ),
      ),
    );
  }

  Widget _buildTrendBadge(String trend) {
    Color bgColor;
    Color textColor;
    Color iconColor;
    IconData icon;
    String label;

    switch (trend) {
      case 'HIGH':
        bgColor = _cmSecondaryContainer.withOpacity(0.4);
        textColor = _cmOnSecondaryFixedVariant;
        iconColor = _cmSecondary;
        icon = Icons.trending_up;
        label = 'HIGH';
        break;
      case 'DROP':
        bgColor = _cmErrorContainer.withOpacity(0.4);
        textColor = _cmOnErrorContainer;
        iconColor = _cmError;
        icon = Icons.trending_down;
        label = 'DROP';
        break;
      default:
        bgColor = _cmSurfaceContainerHigh.withOpacity(0.6);
        textColor = _cmOnSurfaceVariant;
        iconColor = _cmOutline;
        icon = Icons.horizontal_rule;
        label = 'STABLE';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 14),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgramScore(Map<String, dynamic> program, double score) {
    final field = program['field_of_study'] as String? ?? 'Program';
    final shortField = field.length > 18 ? '${field.substring(0, 16)}…' : field;
    final barWidth = score / 100.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          shortField.toUpperCase(),
          style: const TextStyle(
            color: _cmOutline,
            fontSize: 9,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.8,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text(
              score.toStringAsFixed(1),
              style: const TextStyle(
                color: _cmPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                fontFamily: 'Lexend',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                height: 10,
                decoration: BoxDecoration(
                  color: _cmPrimary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: barWidth.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _cmPrimary,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ─── Achievement Banner ──────────────────────────────────────────────────
  Widget _buildAchievementBanner() {
    return _HoverCard(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _cmPrimary.withOpacity(0.2),
            style: BorderStyle.solid,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _cmSurfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.emoji_events,
                color: _cmOnTertiaryFixedVariant,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Target Score Achievement',
                    style: TextStyle(
                      color: _cmOnSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Lexend',
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Your current score is 8% above the highest cut-off threshold.',
                    style: TextStyle(
                      color: _cmOnSurfaceVariant,
                      fontSize: 12,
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

  // ─── FAB ────────────────────────────────────────────────────────────────
  Widget _buildFab() {
    return _HoverCard(
      onTap: () {},
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: _cmPrimary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: _cmPrimary.withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(color: _cmSurface, width: 3),
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}

// ─── Data Model ─────────────────────────────────────────────────────────────
class _CutoffData {
  final List<Map<String, dynamic>> universities;
  final List<Map<String, dynamic>> programs;
  const _CutoffData({required this.universities, required this.programs});
}

// ─── Hover Icon ─────────────────────────────────────────────────────────────
class _HoverIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  const _HoverIcon({required this.icon, required this.color, this.onTap});

  @override
  State<_HoverIcon> createState() => _HoverIconState();
}

class _HoverIconState extends State<_HoverIcon> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _isHovered ? _cmPrimary.withOpacity(0.06) : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Icon(widget.icon, color: widget.color),
        ),
      ),
    );
  }
}

// ─── Hover Card ─────────────────────────────────────────────────────────────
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
        child: AnimatedScale(
          scale: _isPressed ? 0.97 : (_isHovered ? 1.015 : 1.0),
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}
