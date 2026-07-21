import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/services/scholarship_service.dart';

// ─── colour tokens ──────────────────────────────────────────────────────────
const _primary      = Color(0xFF00246f);
const _surface      = Color(0xFFfaf8ff);
const _border       = Color(0xFFc5c6d3);
const _textMain     = Color(0xFF1a1b21);
const _textSub      = Color(0xFF444651);
const _textMuted    = Color(0xFF757682);

// Card colours cycling for featured cards
const _cardColors = [
  Color(0xFF1e3b8a),
  Color(0xFF4f46e5),
  Color(0xFF065f46),
  Color(0xFF7c2d12),
  Color(0xFF1e40af),
];

// ─── Root widget ─────────────────────────────────────────────────────────────
class ScholarshipMarketplace extends StatefulWidget {
  const ScholarshipMarketplace({super.key});

  @override
  State<ScholarshipMarketplace> createState() => _ScholarshipMarketplaceState();
}

class _ScholarshipMarketplaceState extends State<ScholarshipMarketplace> {
  final _service = ScholarshipService();
  final _searchController = TextEditingController();

  String _selectedCategory = 'All';
  String _searchQuery = '';

  // Mapped type values for API
  final _categories = {
    'All':   '',
    'STEM':  'research',
    'Arts':  'arts',
    'Merit': 'merit',
    'Need':  'need',
    'Women': 'women',
    'Intl':  'international',
  };

  late Future<List<Map<String, dynamic>>> _featuredFuture;
  late Future<List<Map<String, dynamic>>> _recommendedFuture;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    final typeFilter = _categories[_selectedCategory] ?? '';
    setState(() {
      _featuredFuture = _service.getScholarships(
        type: typeFilter,
        query: _searchQuery.isEmpty ? null : _searchQuery,
        featuredOnly: true,
      );
      _recommendedFuture = _service.getScholarships(
        type: typeFilter,
        query: _searchQuery.isEmpty ? null : _searchQuery,
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchQuery = value;
      _reload();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Search & Categories ──────────────────────────────────────────────
        _SearchBar(
          controller: _searchController,
          onChanged: _onSearchChanged,
          onSubmitted: (q) {
            if (_debounce?.isActive ?? false) _debounce!.cancel();
            _searchQuery = q;
            _reload();
          },
        ),
        const SizedBox(height: 16),
        _CategoryChips(
          categories: _categories.keys.toList(),
          selected: _selectedCategory,
          onTap: (cat) {
            _selectedCategory = cat;
            _reload();
          },
        ),

        const SizedBox(height: 28),

        // ── Featured Programs ────────────────────────────────────────────────
        _SectionHeader(
          title: 'Featured Programs',
          onViewAll: () {},
        ),
        const SizedBox(height: 12),
        _FeaturedList(future: _featuredFuture),

        const SizedBox(height: 28),

        // ── Recommended for You ──────────────────────────────────────────────
        _SectionHeader(
          title: 'Recommended for You',
          onViewAll: () {},
        ),
        const SizedBox(height: 12),
        _RecommendedList(future: _recommendedFuture),
      ],
    );
  }
}

// ─── Search bar ──────────────────────────────────────────────────────────────
class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller, required this.onSubmitted, required this.onChanged});
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _border.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Icon(Icons.search, color: _textMuted, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onSubmitted: onSubmitted,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search scholarships...',
                hintStyle: TextStyle(
                  color: _textMuted,
                  fontSize: 13,
                  fontFamily: 'Lexend',
                ),
                border: InputBorder.none,
                isDense: true,
              ),
              style: const TextStyle(
                color: _textMain,
                fontSize: 13,
                fontFamily: 'Lexend',
              ),
            ),
          ),
          GestureDetector(
            onTap: () => onSubmitted(controller.text),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: _primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Search',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Lexend',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Category chips ──────────────────────────────────────────────────────────
class _CategoryChips extends StatelessWidget {
  const _CategoryChips({
    required this.categories,
    required this.selected,
    required this.onTap,
  });
  final List<String> categories;
  final String selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final cat = categories[i];
          final isSelected = cat == selected;
          return GestureDetector(
            onTap: () => onTap(cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? _primary : _surface,
                border: isSelected
                    ? null
                    : Border.all(color: _border.withValues(alpha: 0.5)),
                borderRadius: BorderRadius.circular(22),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: _primary.withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : null,
              ),
              child: Text(
                cat,
                style: TextStyle(
                  color: isSelected ? Colors.white : _textSub,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Lexend',
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Section header ───────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.onViewAll});
  final String title;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: _textMain,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Lexend',
            ),
          ),
        ),
        TextButton(
          onPressed: onViewAll,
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
    );
  }
}

// ─── Loading skeleton ─────────────────────────────────────────────────────────
class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.width});
  final double width;
  final double height = 16;
  final double borderRadius = 8;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

// ─── Featured horizontal list ─────────────────────────────────────────────────
class _FeaturedList extends StatelessWidget {
  const _FeaturedList({required this.future});
  final Future<List<Map<String, dynamic>>> future;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: future,
      builder: (context, snap) {
        // Loading
        if (snap.connectionState == ConnectionState.waiting) {
          return SizedBox(
            height: 240,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 2,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (_, __) => Container(
                width: 300,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(32),
                ),
              ),
            ),
          );
        }

        // Error / empty — show placeholder cards
        final items = snap.data ?? [];
        if (items.isEmpty) {
          return SizedBox(
            height: 240,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 2,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (_, i) => _FeaturedCard(
                scholarship: {
                  'id': null,
                  'title': i == 0 ? 'Global Tech Leaders 2024' : 'Creative Minds Arts Grant',
                  'description': i == 0
                      ? 'Full tuition for undergraduate computer science majors worldwide.'
                      : 'Supporting the next generation of visual storytellers.',
                  'amount': i == 0 ? '45000' : '12500',
                  'currency': 'USD',
                  'is_featured': true,
                  'type': i == 0 ? 'research' : 'arts',
                },
                colorIndex: i,
              ),
            ),
          );
        }

        return SizedBox(
          height: 240,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (_, i) => _FeaturedCard(
              scholarship: items[i],
              colorIndex: i,
            ),
          ),
        );
      },
    );
  }
}

// ─── Single featured card ─────────────────────────────────────────────────────
class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.scholarship, required this.colorIndex});
  final Map<String, dynamic> scholarship;
  final int colorIndex;

  String _fmt(dynamic v) => v?.toString() ?? '';

  String get _amountDisplay {
    final raw = _fmt(scholarship['amount']);
    if (raw.isEmpty || raw == '0' || raw == 'null') return 'Varies';
    // Strip trailing .00
    final d = double.tryParse(raw);
    if (d == null) return raw;
    return d == d.truncate() ? d.truncate().toString() : d.toStringAsFixed(0);
  }

  String get _tag {
    if (scholarship['is_featured'] == true) return 'Featured';
    final type = _fmt(scholarship['type']);
    if (type.isNotEmpty) {
      return type[0].toUpperCase() + type.substring(1);
    }
    return 'Scholarship';
  }

  @override
  Widget build(BuildContext context) {
    final color = _cardColors[colorIndex % _cardColors.length];

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(
          '/scholarship-detail',
          extra: Map<String, dynamic>.from(scholarship),
        ),
        borderRadius: BorderRadius.circular(32),
        child: Container(
          width: 300,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // Decorative circle
              Positioned(
                right: -40,
                top: -40,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top: tag + bookmark
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2)),
                          ),
                          child: Text(
                            _tag.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2)),
                          ),
                          child: const Icon(Icons.bookmark_outline,
                              color: Colors.white, size: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Title + description
                    Text(
                      _fmt(scholarship['title']),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Lexend',
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _fmt(scholarship['description']),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 12,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const Spacer(),

                    // Bottom: amount + apply button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AWARD AMOUNT',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '\$$_amountDisplay',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Lexend',
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton(
                          onPressed: () => context.push(
                            '/scholarship-detail',
                            extra: Map<String, dynamic>.from(scholarship),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: color,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 0),
                            minimumSize: const Size(0, 36),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: 4,
                          ),
                          child: const Text(
                            'Apply Now',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Lexend',
                            ),
                          ),
                        ),
                      ],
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
}

// ─── Recommended list ─────────────────────────────────────────────────────────
class _RecommendedList extends StatelessWidget {
  const _RecommendedList({required this.future});
  final Future<List<Map<String, dynamic>>> future;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return Column(
            children: List.generate(
              3,
              (_) => const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: _SkeletonCard(),
              ),
            ),
          );
        }

        final items = snap.data ?? [];
        if (items.isEmpty) {
          return _emptyState();
        }

        return Column(
          children: items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _RecommendedCard(scholarship: item),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      alignment: Alignment.center,
      child: const Column(
        children: [
          Icon(Icons.school_outlined, size: 48, color: _border),
          SizedBox(height: 12),
          Text(
            'No scholarships found',
            style: TextStyle(
              color: _textMuted,
              fontSize: 14,
              fontFamily: 'Lexend',
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Try adjusting your search or category filters',
            style: TextStyle(color: _textMuted, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─── Skeleton loading card ────────────────────────────────────────────────────
class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _border.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Skeleton(width: 200),
                SizedBox(height: 8),
                _Skeleton(width: 140),
                SizedBox(height: 10),
                _Skeleton(width: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Single recommended card ──────────────────────────────────────────────────
class _RecommendedCard extends StatelessWidget {
  const _RecommendedCard({required this.scholarship});
  final Map<String, dynamic> scholarship;

  static const _typeIcons = <String, IconData>{
    'merit':         Icons.stars,
    'need':          Icons.volunteer_activism,
    'arts':          Icons.palette,
    'research':      Icons.science,
    'international': Icons.language,
    'women':         Icons.engineering,
    'sports':        Icons.sports_soccer,
    'minority':      Icons.diversity_3,
    'community':     Icons.people,
    'disability':    Icons.accessibility_new,
  };

  static const _typeColors = <String, Color>{
    'merit':         Color(0xFF00246f),
    'need':          Color(0xFF059669),
    'arts':          Color(0xFFd97706),
    'research':      Color(0xFF4f46e5),
    'international': Color(0xFF2563eb),
    'women':         Color(0xFFdb2777),
    'sports':        Color(0xFF16a34a),
    'minority':      Color(0xFF7c3aed),
    'community':     Color(0xFF0891b2),
    'disability':    Color(0xFFea580c),
  };

  String _fmt(dynamic v) => v?.toString() ?? '';

  String get _title       => _fmt(scholarship['title']);
  String get _type        => _fmt(scholarship['type']);
  String get _providerName=> _fmt(scholarship['provider_name'] ?? scholarship['provider']?['name'] ?? '');
  String get _deadline    => _fmt(scholarship['application_deadline']);
  String get _daysLeft    {
    final d = scholarship['days_remaining'];
    if (d == null) return '';
    return '$d days left';
  }
  String get _amountDisplay {
    final raw = _fmt(scholarship['amount']);
    if (raw.isEmpty || raw == '0' || raw == 'null') return 'Varies';
    final d = double.tryParse(raw);
    if (d == null) return raw;
    return '\$${d.toStringAsFixed(0)}';
  }

  IconData get _icon => _typeIcons[_type] ?? Icons.school;
  Color   get _iconColor => _typeColors[_type] ?? _primary;

  @override
  Widget build(BuildContext context) {
    final isOpen = scholarship['is_open'] == true;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(
          '/scholarship-detail',
          extra: Map<String, dynamic>.from(scholarship),
        ),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _surface,
            border: Border.all(color: _border.withValues(alpha: 0.3)),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon box
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: _iconColor.withValues(alpha: 0.2)),
                ),
                child: Icon(_icon, color: _iconColor, size: 26),
              ),
              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title row
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _title,
                            style: const TextStyle(
                              color: _textMain,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Lexend',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Open/closed badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isOpen
                                ? Colors.green.withValues(alpha: 0.1)
                                : Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isOpen
                                    ? Icons.check_circle
                                    : Icons.cancel,
                                color: isOpen
                                    ? Colors.green
                                    : Colors.red,
                                size: 10,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                isOpen ? 'Open' : 'Closed',
                                style: TextStyle(
                                  color: isOpen
                                      ? Colors.green
                                      : Colors.red,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    if (_providerName.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        _providerName,
                        style: const TextStyle(
                          color: _textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    const SizedBox(height: 8),

                    // Amount + Deadline
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        const Icon(Icons.payments_outlined,
                            color: _primary, size: 14),
                        Text(
                          _amountDisplay,
                          style: const TextStyle(
                            color: _textSub,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (_deadline.isNotEmpty) ...[
                          const Icon(Icons.event_outlined,
                              color: _textMuted, size: 14),
                          Text(
                            _deadline,
                            style: const TextStyle(
                              color: _textSub,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        if (_daysLeft.isNotEmpty) ...[
                          const SizedBox(width: 4),
                          Text(
                            '· $_daysLeft',
                            style: const TextStyle(
                              color: Color(0xFFd97706),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_ios,
                  color: _border, size: 14),
            ],
          ),
        ),
      ),
    );
  }
}


