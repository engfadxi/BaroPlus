import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/services/scholarship_service.dart';

class ScholarshipDetailScreen extends StatefulWidget {
  final Map<String, dynamic> scholarship;

  const ScholarshipDetailScreen({super.key, required this.scholarship});

  @override
  State<ScholarshipDetailScreen> createState() => _ScholarshipDetailScreenState();
}

class _ScholarshipDetailScreenState extends State<ScholarshipDetailScreen> {
  // ── Design tokens ──────────────────────────────────────────────────────────
  static const Color _surface         = Color(0xFFfaf8ff);
  static const Color _onSurface       = Color(0xFF1a1b21);
  static const Color _primary         = Color(0xFF00246f);
  static const Color _primaryContainer= Color(0xFF1e3b8a);
  static const Color _onPrimaryC      = Color(0xFF90a9ff);
  static const Color _outline         = Color(0xFF757682);
  static const Color _outlineVariant  = Color(0xFFc5c6d3);
  static const Color _surfaceContainer= Color(0xFFf4f3fa);
  static const Color _surfCHigh       = Color(0xFFe9e7ef);
  static const Color _onSurfaceVar    = Color(0xFF444651);
  static const Color _tertiaryC       = Color(0xFF6f2d00);
  static const Color _white           = Colors.white;

  Map<String, dynamic>? _detail;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    final id = widget.scholarship['id'];
    if (id != null) {
      try {
        final detail = await ScholarshipService().getScholarshipDetails(id as int);
        if (mounted) setState(() { _detail = detail; _loading = false; });
        return;
      } catch (_) {}
    }
    if (mounted) setState(() { _detail = widget.scholarship; _loading = false; });
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────
  Map<String, dynamic> get _data => _detail ?? widget.scholarship;

  // Provider: API returns provider as nested object OR string
  String get _title => _data['title']?.toString() ?? 'Scholarship';
  String get _provider {
    final p = _data['provider'];
    if (p is Map) return p['name']?.toString() ?? 'Unknown Provider';
    return _data['provider_name']?.toString() ?? p?.toString() ?? 'Foundation';
  }
  bool   get _isVerifiedProvider {
    final p = _data['provider'];
    if (p is Map) return p['is_verified'] == true;
    return false;
  }
  String get _providerType {
    final p = _data['provider'];
    if (p is Map) return p['type']?.toString() ?? '';
    return '';
  }
  String get _providerWebsite {
    final p = _data['provider'];
    if (p is Map) return p['website']?.toString() ?? '';
    return '';
  }

  // Amount
  String get _amount {
    final raw = _data['amount']?.toString() ?? '0';
    final d = double.tryParse(raw);
    if (d == null || d == 0) return 'Varies';
    return '\$${d.toStringAsFixed(0)}';
  }
  String get _amountType => _data['amount_type']?.toString() ?? 'varies';
  String get _currency   => _data['currency']?.toString() ?? 'USD';

  // Coverage from benefits field
  String get _benefits   => _data['benefits']?.toString() ?? 'Full coverage details not specified.';
  String get _requirements => _data['requirements']?.toString() ?? '';
  String get _description  => _data['description']?.toString() ?? '';

  // Dates
  String get _deadline   => _data['application_deadline']?.toString() ?? 'TBD';
  String get _openDate   => _data['application_start']?.toString() ?? 'Open';
  String get _announced  => _data['announcement_date']?.toString() ?? '—';

  // Stats
  String get _applicants => _data['applications_count']?.toString() ?? '0';
  String get _daysLeft   => _data['days_remaining']?.toString() ?? '0';
  int    get _awards     => (_data['number_of_awards'] as int?) ?? 1;
  String get _minGpa     => _data['min_gpa']?.toString() ?? '';
  bool   get _isOpen     => _data['is_open'] == true;
  bool   get _isFeatured => _data['is_featured'] == true;
  bool   get _requiresEssay     => _data['requires_essay'] == true;
  bool   get _requiresInterview => _data['requires_interview'] == true;

  // Type tag
  String get _typeLabel {
    const map = {
      'merit': 'Merit-based', 'need': 'Need-based', 'arts': 'Arts',
      'research': 'Research', 'international': 'International',
      'women': 'Women in STEM', 'sports': 'Sports',
      'minority': 'Minority', 'community': 'Community', 'disability': 'Disability',
    };
    return map[_data['type']?.toString()] ?? (_data['type']?.toString() ?? 'General');
  }

  // Required documents — from API or defaults
  List<Map<String, dynamic>> get _docsList {
    final raw = _data['required_documents'];
    if (raw is List && raw.isNotEmpty) {
      const iconMap = <String, IconData>{
        'transcript': Icons.description, 'essay': Icons.edit_square,
        'recommendation_letter': Icons.recommend, 'id_proof': Icons.badge,
        'portfolio': Icons.photo_library, 'financial_statement': Icons.account_balance,
        'cv': Icons.work, 'letter_of_motivation': Icons.mail,
      };
      return raw.map((d) {
        final key = d.toString();
        return {
          'label': key.replaceAll('_', ' ').split(' ').map((w) =>
              w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : w).join(' '),
          'sub': 'Required document',
          'icon': iconMap[key] ?? Icons.attach_file,
        };
      }).toList();
    }
    // defaults
    return [
      {'label': 'Official Academic Transcripts', 'sub': 'Verified PDF • Max 5MB', 'icon': Icons.description},
      if (_requiresEssay)
        {'label': 'Personal Statement Essay', 'sub': '800 – 1,000 words', 'icon': Icons.edit_square},
      {'label': 'Letters of Recommendation', 'sub': '2 Academic or Professional', 'icon': Icons.recommend},
    ];
  }

  // Eligibility bullets — built from real API fields
  List<String> get _eligibilityList {
    final bullets = <String>[];
    if (_minGpa.isNotEmpty && _minGpa != 'null') bullets.add('Minimum GPA of $_minGpa or equivalent');
    final criteria = _data['eligibility_criteria'];
    if (criteria is Map) {
      if (criteria['min_gpa'] != null) bullets.add('Min GPA: ${criteria['min_gpa']}');
      if (criteria['grade_levels'] is List) bullets.add('Grade levels: ${(criteria['grade_levels'] as List).join(', ')}');
      if (criteria['international'] == true) bullets.add('Open to international students');
    }
    final gender = _data['target_gender']?.toString();
    if (gender != null && gender.isNotEmpty && gender != 'null') bullets.add('Gender: $gender');
    final programs = _data['target_programs'];
    if (programs is List && programs.isNotEmpty) bullets.add('Target programs: ${programs.join(', ')}');
    if (_requiresEssay) bullets.add('Personal statement / essay required');
    if (_requiresInterview) bullets.add('Interview required');
    if (bullets.isEmpty) {
      bullets.add('Full-time enrollment in an accredited program');
      bullets.add('Demonstrated academic excellence');
    }
    return bullets;
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      extendBodyBehindAppBar: true,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _primary))
          : Stack(
              children: [
                CustomScrollView(
                  slivers: [
                    // ── Glass AppBar ─────────────────────────────────────────
                    SliverAppBar(
                      pinned: true,
                      backgroundColor: _surface.withValues(alpha: 0.88),
                      surfaceTintColor: Colors.transparent,
                      elevation: 0,
                      scrolledUnderElevation: 1,
                      shadowColor: _outlineVariant.withValues(alpha: 0.3),
                      centerTitle: true,
                      leading: IconButton(
                        icon: const Icon(Icons.arrow_back, color: _onSurface),
                        onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
                      ),
                      title: const Text(
                        'DETAILS',
                        style: TextStyle(
                          color: _onSurface,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Lexend',
                          letterSpacing: 3.0,
                        ),
                      ),
                      actions: [
                        IconButton(
                          icon: const Icon(Icons.share_outlined, color: _onSurface, size: 22),
                          onPressed: () {},
                        ),
                      ],
                    ),

                    // ── Hero Section ─────────────────────────────────────────
                    SliverToBoxAdapter(child: _buildHero()),

                    // ── Award Card ───────────────────────────────────────────
                    SliverToBoxAdapter(child: _buildAwardCard()),

                    // ── Main Content ─────────────────────────────────────────
                    SliverToBoxAdapter(child: _buildMainContent()),

                    // Bottom padding for fixed bar
                    const SliverToBoxAdapter(child: SizedBox(height: 140)),
                  ],
                ),

                // ── Fixed Bottom Bar ─────────────────────────────────────────
                Positioned(
                  bottom: 0, left: 0, right: 0,
                  child: _buildBottomBar(),
                ),
              ],
            ),
    );
  }

  // ── Hero ──────────────────────────────────────────────────────────────────
  Widget _buildHero() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      decoration: BoxDecoration(
        color: _surface,
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 1.2,
          colors: [_primary.withValues(alpha: 0.08), _surface.withValues(alpha: 0.0)],
        ),
      ),
      child: Column(
        children: [
          // Logo
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  color: _primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 88, height: 88,
                decoration: BoxDecoration(
                  color: _surfCHigh,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _white, width: 2),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: const Icon(Icons.school, color: _primary, size: 40),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Title
          Text(
            _title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _onSurface,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              fontFamily: 'Lexend',
              height: 1.1,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),

          // Provider name + verified badge
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _provider,
                style: const TextStyle(color: _onSurfaceVar, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              if (_isVerifiedProvider) ...[
                const SizedBox(width: 4),
                const Icon(Icons.verified, color: Color(0xFF1d4ed8), size: 15),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // Tags: type + open/closed + featured
          Wrap(
            spacing: 8, runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _chip(_typeLabel.toUpperCase()),
              _chip(_isOpen ? 'OPEN' : 'CLOSED',
                  bg: _isOpen ? const Color(0xFFdcfce7) : const Color(0xFFfee2e2),
                  fg: _isOpen ? const Color(0xFF166534) : const Color(0xFF991b1b)),
              if (_isFeatured) _chip('FEATURED',
                  bg: const Color(0xFFfef3c7), fg: const Color(0xFF92400e)),
              if (_providerType.isNotEmpty) _chip(_providerType.toUpperCase()),
            ],
          ),
        ],
      ),
    );
  }

  // ── Award Card ────────────────────────────────────────────────────────────
  Widget _buildAwardCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            color: _primaryContainer,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 8))],
          ),
          child: Stack(
            children: [
              // Background decoration
              Positioned(
                top: -30, right: -30,
                child: Opacity(
                  opacity: 0.1,
                  child: const Icon(Icons.stars, color: _white, size: 160),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    // Label
                    Text(
                      'TOTAL SCHOLARSHIP VALUE',
                      style: TextStyle(color: _white.withValues(alpha: 0.7), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 2.0),
                    ),
                    const SizedBox(height: 12),
                    // Amount
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _amount,
                          style: TextStyle(color: _white, fontSize: 48, fontWeight: FontWeight.w800, fontFamily: 'Lexend', height: 1.0, letterSpacing: -2),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$_awards Award${_awards > 1 ? 's' : ''} Available',
                      style: TextStyle(color: _white.withValues(alpha: 0.7), fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 24),
                    // Divider
                    Divider(color: _white.withValues(alpha: 0.2)),
                    const SizedBox(height: 16),
                    Text(_benefits,
                      style: const TextStyle(color: _white, fontSize: 14, fontWeight: FontWeight.w600, fontFamily: 'Lexend'),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Main Content ──────────────────────────────────────────────────────────
  Widget _buildMainContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          _buildEligibilitySection(),
          const SizedBox(height: 36),
          _buildDocumentsSection(),
          const SizedBox(height: 36),
          _buildTimelineSection(),
        ],
      ),
    );
  }

  // ── Eligibility ───────────────────────────────────────────────────────────
  Widget _buildEligibilitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(Icons.task_alt, 'Eligibility Criteria'),
        const SizedBox(height: 16),
        ..._eligibilityList.map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _EligibilityRow(text: e),
        )),
      ],
    );
  }

  // ── Documents ─────────────────────────────────────────────────────────────
  Widget _buildDocumentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(Icons.file_present, 'Required Documents'),
        const SizedBox(height: 16),
        ..._docsList.map((d) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _DocumentRow(
              label: d['label'].toString(),
              sub: d['sub'].toString(),
              icon: d['icon'] as IconData? ?? Icons.description,
            ),
          );
        }),
      ],
    );
  }

  // ── Timeline ──────────────────────────────────────────────────────────────
  Widget _buildTimelineSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(Icons.calendar_today, 'Key Dates'),
        const SizedBox(height: 24),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Vertical line + dots
              SizedBox(
                width: 32,
                child: Column(
                  children: [
                    _TimelineDot(color: _primary, active: true),
                    Expanded(child: Container(width: 2, color: _surfCHigh)),
                    _TimelineDot(color: _tertiaryC, active: false),
                    Expanded(child: Container(width: 2, color: _surfCHigh)),
                    _TimelineDot(color: _outline, active: false, faded: true),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TimelineItem(
                      overline: 'ACTIVE NOW',
                      title: 'Applications Open',
                      date: _openDate,
                      overlineColor: _primary,
                    ),
                    const SizedBox(height: 40),
                    _TimelineItem(
                      title: 'Submission Deadline',
                      date: _deadline,
                    ),
                    const SizedBox(height: 40),
                    Opacity(
                      opacity: 0.5,
                      child: _TimelineItem(
                        title: 'Award Announcement',
                        date: _announced,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Bottom Action Bar ─────────────────────────────────────────────────────
  Widget _buildBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: _surface.withValues(alpha: 0.88),
        border: Border(top: BorderSide(color: _outlineVariant.withValues(alpha: 0.3))),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 20, offset: const Offset(0, -4))],
      ),
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Apply button — only active when open
          Material(
            color: _isOpen ? _primary : const Color(0xFF9CA3AF),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _isOpen ? _handleApply : null,
              child: Container(
                height: 60,
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _isOpen ? 'Apply for Scholarship' : 'Applications Closed',
                      style: const TextStyle(color: _white, fontSize: 16, fontWeight: FontWeight.w800, fontFamily: 'Lexend'),
                    ),
                    if (_isOpen) ...[
                      const SizedBox(width: 10),
                      const Icon(Icons.arrow_forward, color: _white, size: 20),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Status pill
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 7, height: 7,
                decoration: BoxDecoration(
                  color: _isOpen ? const Color(0xFF16a34a) : const Color(0xFFdc2626),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$_daysLeft DAYS REMAINING  •  $_applicants APPLICANTS',
                style: const TextStyle(color: _onSurfaceVar, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.0),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Shared section title ──────────────────────────────────────────────────
  Widget _sectionTitle(IconData icon, String label) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: _primary, size: 20),
        ),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(color: _onSurface, fontSize: 17, fontWeight: FontWeight.w800, fontFamily: 'Lexend', letterSpacing: -0.3)),
      ],
    );
  }

  Widget _chip(String label, {Color? bg, Color? fg}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg ?? _surfCHigh,
        border: Border.all(color: _outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg ?? _onSurfaceVar, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.2),
      ),
    );
  }

  void _handleApply() async {
    final id = widget.scholarship['id'];
    if (id == null) return;
    
    // Show loading
    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));
    
    final success = await ScholarshipService().applyForScholarship(id as int);
    
    if (!mounted) return;
    if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); } // close dialog
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'Application submitted successfully!' : 'Failed to submit application. Please try again.'),
        backgroundColor: success ? Colors.green : Colors.red,
      )
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _EligibilityRow extends StatelessWidget {
  final String text;
  const _EligibilityRow({required this.text});

  static const Color _primary        = Color(0xFF00246f);
  static const Color _onSurfaceVar   = Color(0xFF444651);
  static const Color _outlineVariant = Color(0xFFc5c6d3);
  static const Color _white          = Colors.white;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _white,
        border: Border.all(color: _outlineVariant.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: _primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: const TextStyle(color: _onSurfaceVar, fontSize: 13, fontWeight: FontWeight.w500, height: 1.5)),
          ),
        ],
      ),
    );
  }
}

class _DocumentRow extends StatefulWidget {
  final String label, sub;
  final IconData icon;
  const _DocumentRow({required this.label, required this.sub, required this.icon});

  @override
  State<_DocumentRow> createState() => _DocumentRowState();
}

class _DocumentRowState extends State<_DocumentRow> {
  bool _hovered = false;

  static const Color _primary        = Color(0xFF00246f);
  static const Color _onSurface      = Color(0xFF1a1b21);
  static const Color _onSurfaceVar   = Color(0xFF444651);
  static const Color _surfaceContainer= Color(0xFFf4f3fa);
  static const Color _outlineVariant = Color(0xFFc5c6d3);
  static const Color _outline        = Color(0xFF757682);
  static const Color _white          = Colors.white;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _white,
          border: Border.all(color: _hovered ? _primary.withValues(alpha: 0.4) : _outlineVariant.withValues(alpha: 0.5)),
          borderRadius: BorderRadius.circular(14),
          boxShadow: _hovered ? [BoxShadow(color: _primary.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))] : [],
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: _hovered ? _primary : _surfaceContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(widget.icon, color: _hovered ? _white : _onSurfaceVar, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.label, style: const TextStyle(color: _onSurface, fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'Lexend')),
                  const SizedBox(height: 2),
                  Text(widget.sub, style: TextStyle(color: _onSurfaceVar.withValues(alpha: 0.7), fontSize: 11, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: _outline, size: 20),
          ],
        ),
      ),
    );
  }
}

class _TimelineDot extends StatelessWidget {
  final Color color;
  final bool active, faded;
  const _TimelineDot({required this.color, required this.active, this.faded = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16, height: 16,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: active ? [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 8, spreadRadius: 2)] : [],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final String title, date;
  final String? overline;
  final Color overlineColor;
  const _TimelineItem({required this.title, required this.date, this.overline, this.overlineColor = const Color(0xFF00246f)});

  static const Color _onSurface    = Color(0xFF1a1b21);
  static const Color _onSurfaceVar = Color(0xFF444651);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (overline != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(overline!, style: TextStyle(color: overlineColor, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 2.0)),
          ),
        Text(title, style: const TextStyle(color: _onSurface, fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Lexend')),
        const SizedBox(height: 2),
        Text(date, style: const TextStyle(color: _onSurfaceVar, fontSize: 13)),
      ],
    );
  }
}
