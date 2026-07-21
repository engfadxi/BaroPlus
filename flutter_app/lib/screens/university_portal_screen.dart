import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/shared_bottom_nav_bar.dart';
import '../core/services/university_service.dart';
import '../core/utils/university_image_helper.dart';



class UniversityPortalScreen extends StatelessWidget {
  const UniversityPortalScreen({super.key});

  // Colors based on Tailwind config
  static const Color _surface = Color(0xFFfaf8ff);
  static const Color _onSurface = Color(0xFF1a1b21);
  static const Color _primary = Color(0xFF00246f);
  static const Color _primaryContainer = Color(0xFF1e3b8a);
  static const Color _onPrimaryContainer = Color(0xFF90a9ff);
  static const Color _onPrimary = Color(0xFFffffff);
  static const Color _outline = Color(0xFF757682);
  static const Color _outlineVariant = Color(0xFFc5c6d3);
  static const Color _surfaceContainer = Color(0xFFeeedf4);
  static const Color _surfaceContainerHigh = Color(0xFFe9e7ef);
  static const Color _surfaceContainerLow = Color(0xFFf4f3fa);
  static const Color _onSurfaceVariant = Color(0xFF444651);
  static const Color _tertiary = Color(0xFF350083);
  static const Color _onTertiary = Color(0xFFffffff);
  static const Color _tertiaryContainer = Color(0xFF4f05b8);
  static const Color _secondary = Color(0xFF2d676d);
  static const Color _secondaryContainer = Color(0xFFb0eaf1);
  static const Color _onSecondaryContainer = Color(0xFF316b71);
  static const Color _error = Color(0xFFba1a1a);
  static const Color _onError = Color(0xFFffffff);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      appBar: AppBar(
        backgroundColor: _surface.withOpacity(0.9),
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _primary),
          onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
        ),
        title: const Text(
          'University Portal',
          style: TextStyle(
            color: _primary,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            fontFamily: 'Lexend',
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: _primary),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroCard(context),
            const SizedBox(height: 24),
            _buildSearchBar(),
            const SizedBox(height: 16),
            _buildQuickFilters(),
            const SizedBox(height: 24),
            _buildAiRecommendation(),
            const SizedBox(height: 24),
            _buildStatisticsGrid(),
            const SizedBox(height: 24),
            _buildFeaturesGrid(context),
            const SizedBox(height: 24),
            _buildFeaturedUniversities(context),
            const SizedBox(height: 24),

            _buildSectionTitle('Latest News'),
            const SizedBox(height: 12),
            _buildNewsList(),
            const SizedBox(height: 24),
            _buildSectionTitle('Recently Viewed'),
            const SizedBox(height: 12),
            _buildRecentlyViewedList(),
            const SizedBox(height: 48), // Bottom padding
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _primaryContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _primary.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -16,
            bottom: -16,
            child: Transform.rotate(
              angle: 0.2, // ~12 degrees
              child: Icon(
                Icons.school,
                size: 128,
                color: _onPrimaryContainer.withOpacity(0.30),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: FractionallySizedBox(
              widthFactor: 0.7,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Find Your Future University',
                    style: TextStyle(
                      color: _onPrimaryContainer,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Lexend',
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Explore top programs, faculties, and scholarship opportunities designed for high achievers.',
                    style: TextStyle(
                      color: _onPrimaryContainer.withOpacity(0.8),
                      fontSize: 12,
                      height: 1.4,
                      fontFamily: 'Lexend',
                    ),
                  ),
                  const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.push('/discover-universities'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _surface,
                    foregroundColor: _primary,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    minimumSize: const Size(0, 36),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'EXPLORE NOW',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      fontFamily: 'Lexend',
                    ),
                  ),
                ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildSearchBar() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: _surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const TextField(
        decoration: InputDecoration(
          hintText: 'Search universities, programs, or faculties...',
          hintStyle: TextStyle(
            color: _outline,
            fontSize: 14,
            fontFamily: 'Lexend',
          ),
          prefixIcon: Icon(Icons.search, color: _outline),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildQuickFilters() {
    final filters = [
      'All',
      'Public',
      'Private',
      'Medical',
      'Engineering',
      'Business',
      'ICT'
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = filter == 'All';
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () {},
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? _primary : _surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  filter,
                  style: TextStyle(
                    color: isSelected ? _onPrimary : _onSurfaceVariant,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Lexend',
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAiRecommendation() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E8FF), // tertiary-container/10 approximation
        border: Border.all(color: _tertiary.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _tertiary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome, color: _onTertiary, size: 14),
                SizedBox(width: 4),
                Text(
                  'AI POWERED',
                  style: TextStyle(
                    color: _onTertiary,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    fontFamily: 'Lexend',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'AI University Recommendations',
            style: TextStyle(
              color: _tertiary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Lexend',
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Matched with your Smart Exam score of 890. We suggest Top Tier Engineering programs.',
            style: TextStyle(
              color: _onSurfaceVariant,
              fontSize: 13,
              fontFamily: 'Lexend',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsGrid() {
    final stats = [
      {'val': '124', 'lbl': 'UNIS'},
      {'val': '2.1k', 'lbl': 'PROGRAMS'},
      {'val': '45', 'lbl': 'GRANTS'},
      {'val': '03', 'lbl': 'ACTIVE'},
    ];

    return Row(
      children: stats.map((stat) {
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: stat == stats.last ? 0 : 8),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: _surface,
              border: Border.all(color: _outlineVariant.withOpacity(0.5)),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  stat['val']!,
                  style: const TextStyle(
                    color: _primary,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'Lexend',
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  stat['lbl']!,
                  style: const TextStyle(
                    color: _outline,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    fontFamily: 'Lexend',
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFeaturesGrid(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildBentoCardLarge(
                icon: Icons.rocket_launch,
                title: 'Apply to University',
                isPrimary: true,
                onTap: () => context.push('/discover-universities'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildBentoCardLarge(
                icon: Icons.assignment_turned_in,
                title: 'My Applications',
                badgeText: '2 PENDING',
                onTap: () => context.push('/application-tracking'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 100,
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _buildBentoCardSmall(
              Icons.domain,
              'University Directory',
              onTap: () => context.push('/discover-universities'),
            ),
            _buildBentoCardSmall(
              Icons.layers, 
              'Faculties & Programs',
              onTap: () => context.push('/faculties-programs'),
            ),
            _buildBentoCardSmall(
              Icons.verified, 
              'Admission Req.',
              onTap: () => context.push('/admission-requirements/1'),
            ),
            _buildBentoCardSmall(Icons.analytics, 'Cut-off Marks',
              onTap: () => context.push('/cutoff-marks'),
            ),
            _buildBentoCardSmall(Icons.paid, 'Scholarships',
              onTap: () => context.push('/scholarships'),
            ),
            _buildBentoCardSmall(Icons.newspaper, 'University News'),
          ],
        ),
      ],
    );
  }

  Widget _buildBentoCardLarge({
    required IconData icon,
    required String title,
    bool isPrimary = false,
    String? badgeText,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 140,
        padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isPrimary ? _primary : _surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isPrimary
            ? [
                BoxShadow(
                    color: _primary.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4))
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                color: isPrimary ? _onPrimary : _primary,
                size: 28,
              ),
              if (badgeText != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _error,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badgeText,
                    style: const TextStyle(
                      color: _onError,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
            ],
          ),
          Text(
            title,
            style: TextStyle(
              color: isPrimary ? _onPrimary : _onSurface,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              fontFamily: 'Lexend',
            ),
          ),
        ],
      ),
    )));
  }

  Widget _buildBentoCardSmall(IconData icon, String title, {VoidCallback? onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _outlineVariant.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: _secondary, size: 20),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: _onSurface,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              fontFamily: 'Lexend',
            ),
          ),
        ],
      ),
    )));
  }

  Widget _buildSectionTitle(String title, {VoidCallback? onAction}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _onSurface,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'Lexend',
          ),
        ),
        if (onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
    );
  }

  Widget _buildFeaturedUniversities(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: UniversityService().getUniversities(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 280, child: Center(child: CircularProgressIndicator(color: _primary)));
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox(height: 280, child: Center(child: Text('No featured universities found.')));
        }
        final unis = snapshot.data!.take(5).toList();
        return SizedBox(
          height: 280,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: unis.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final u = unis[index];
              return _buildUniversityCard(
                context,
                u,
                u['name'] ?? 'Unknown',
                '${u['city'] ?? ''}, ${u['country'] ?? ''}'.trim().replaceAll(RegExp(r'^, |,$'), ''),
                u['type']?.toString().toUpperCase() ?? 'PUBLIC',
                '${u['total_students'] ?? '0'} Students',
                u['international_rank'] != null ? '#${u['international_rank']}' : 'N/A',
                getUniversityCoverImage(u),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildUniversityCard(BuildContext context, Map<String, dynamic> uni, String name, String location, String type,
      String programs, String rating, String imageUrl) {
    final isPublic = type == 'PUBLIC';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push('/university-detail', extra: uni),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 280,
          decoration: BoxDecoration(
            color: _surface,
            border: Border.all(color: _outlineVariant.withOpacity(0.5)),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _surfaceContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.account_balance, color: _primary, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  color: _onSurface,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Lexend',
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(Icons.location_on, size: 12, color: _outline),
                                  const SizedBox(width: 2),
                                  Expanded(
                                    child: Text(
                                      location,
                                      style: const TextStyle(color: _outline, fontSize: 12),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isPublic ? _primaryContainer.withOpacity(0.2) : _secondaryContainer,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            type,
                            style: TextStyle(
                              color: isPublic ? _primary : _onSecondaryContainer,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: _surfaceContainerHigh),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            const Text(
                              'PROGRAMS',
                              style: TextStyle(
                                color: _outline,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              programs,
                              style: const TextStyle(
                                color: _primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            const Text(
                              'RATING',
                              style: TextStyle(
                                color: _outline,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Text(
                                  rating,
                                  style: const TextStyle(color: _primary, fontSize: 14, fontWeight: FontWeight.w500),
                                ),
                                const SizedBox(width: 2),
                                const Icon(Icons.star, color: _primary, size: 12),
                              ],
                            ),
                          ],
                        ),
                        ElevatedButton(
                          onPressed: () => context.push('/university-detail', extra: uni),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryContainer,
                            foregroundColor: _onPrimaryContainer,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                            minimumSize: const Size(0, 28),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text(
                            'VIEW',
                            style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.0),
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

  Widget _buildNewsList() {
    return Column(
      children: [
        _buildNewsItem(
          'STANFORD GLOBAL • 2H AGO',
          'New Robotics Lab opens with \$2M Grant from Tech Giants',
          'https://images.unsplash.com/photo-1581091226825-a6a2a5aee158?auto=format&fit=crop&w=200&q=80',
        ),
        const SizedBox(height: 16),
        _buildNewsItem(
          'STATE TECH • 5H AGO',
          'Admission Cycle 2025: Key Changes you need to know',
          'https://images.unsplash.com/photo-1523050854058-8df90110c9f1?auto=format&fit=crop&w=200&q=80',
        ),
      ],
    );
  }

  Widget _buildNewsItem(String overline, String title, String imageUrl) {
    return Row(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            image: DecorationImage(
              image: NetworkImage(imageUrl),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                overline,
                style: const TextStyle(
                  color: _primary,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(
                  color: _onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Lexend',
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecentlyViewedList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: UniversityService().getUniversities(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No recently viewed items.'));
        }
        final unis = snapshot.data!.take(2).toList();
        return Container(
          decoration: BoxDecoration(
            color: _surface,
            border: Border.all(color: _outlineVariant.withOpacity(0.5)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: unis.asMap().entries.map((entry) {
              final index = entry.key;
              final uni = entry.value;
              return Column(
                children: [
                  _buildRecentlyViewedItem(
                    index == 0 ? Icons.science : Icons.payments,
                    uni['type']?.toString().toUpperCase() ?? 'PROGRAM',
                    uni['name'] ?? 'Unknown',
                  ),
                  if (index < unis.length - 1)
                    const Divider(height: 1, color: _surfaceContainerHigh),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildRecentlyViewedItem(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: _primary, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: _onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Lexend',
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: _outline,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
              minimumSize: Size.zero,
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'CONTINUE',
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
    );
  }
}
