import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/custom_explore_nav_bar.dart';
import '../core/services/university_service.dart';
import '../core/utils/university_image_helper.dart';

class DiscoverUniversitiesScreen extends StatelessWidget {
  const DiscoverUniversitiesScreen({super.key});

  // Colors based on Tailwind config
  static const Color _surface = Color(0xFFfaf8ff);
  static const Color _onSurface = Color(0xFF1a1b21);
  static const Color _onSurfaceVariant = Color(0xFF444651);
  static const Color _primary = Color(0xFF00246f);
  static const Color _onPrimary = Color(0xFFffffff);
  static const Color _outline = Color(0xFF757682);
  static const Color _outlineVariant = Color(0xFFc5c6d3);
  static const Color _surfaceContainerHigh = Color(0xFFe9e7ef);
  static const Color _surfaceContainerLow = Color(0xFFf4f3fa);
  static const Color _primaryContainer = Color(0xFF1e3b8a);
  static const Color _onPrimaryContainer = Color(0xFF90a9ff);
  
  // Custom colors for match pill
  static const Color _matchBgStart = Color(0xFFdcfce7);
  static const Color _matchBgEnd = Color(0xFFbbf7d0);
  static const Color _matchText = Color(0xFF166534);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Prevent default pop so we control where the back leads
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          context.go('/university-portal');
        }
      },
      child: Scaffold(
      backgroundColor: _surface,
      appBar: AppBar(
        backgroundColor: _surface.withOpacity(0.9),
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _primary),
          onPressed: () => context.go('/university-portal'),
        ),
        title: const Text(
          'Discover Universities',
          style: TextStyle(
            color: _primary,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            fontFamily: 'Lexend',
          ),
        ),
        actions: [
          _HoverIconButton(
            icon: Icons.search,
            onPressed: () {},
          ),
          _HoverIconButton(
            icon: Icons.tune,
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSearchSection(),
            const SizedBox(height: 16),
            _buildTopRecommendationsHeader(context),
            const SizedBox(height: 16),
            _buildUniversityCards(context),
            const SizedBox(height: 100), // Padding for bottom nav and FAB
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
          child: const Icon(Icons.chat_bubble),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: const CustomExploreNavBar(currentIndex: 0),
    ), // Scaffold
    ); // PopScope
  }

  Widget _buildSearchSection() {
    return Column(
      children: [
        Container(
          height: 48,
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
              hintText: 'Search by name, major, or country',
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
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip('All Programs', isSelected: true),
              _buildFilterChip('Engineering'),
              _buildFilterChip('Medicine'),
              _buildFilterChip('Computer Science'),
              _buildFilterChip('Business'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, {bool isSelected = false}) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: _HoverScale(
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? _primary : Colors.white,
              border: Border.all(
                color: isSelected ? _primary : _outlineVariant,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? _onPrimary : _onSurfaceVariant,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontFamily: 'Lexend',
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopRecommendationsHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Top Recommendations',
          style: TextStyle(
            color: _onSurface,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Lexend',
            letterSpacing: -0.5,
          ),
        ),
        _HoverScale(
          child: InkWell(
            onTap: () {
              context.push('/university-directory');
            },
            child: const Row(
              children: [
                Text(
                  'View All',
                  style: TextStyle(
                    color: _primary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Lexend',
                  ),
                ),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward, color: _primary, size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUniversityCards(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: UniversityService().getUniversities(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(32.0),
            child: CircularProgressIndicator(color: _primary),
          ));
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(32.0),
            child: Text('No recommendations found at the moment.'),
          ));
        }
        
        final unis = snapshot.data!.take(3).toList();
        
        return Column(
          children: unis.map((u) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildUniversityCard(
                context: context,
                uni: u,
                name: u['name'] ?? 'Unknown',
                location: '${u['city'] ?? ''}, ${u['country'] ?? ''}'.trim().replaceAll(RegExp(r'^, |,$'), ''),
                matchScore: '${(80 + ((u['id'] as int?) ?? 0) % 20)}%',
                tags: [u['type']?.toString().toUpperCase() ?? 'PUBLIC', u['international_rank'] != null ? 'TOP RANKED' : 'FEATURED'],
                imageUrl: getUniversityCoverImage(u),
                logoUrl: getUniversityLogoUrl(u),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildUniversityCard({
    required BuildContext context,
    required Map<String, dynamic> uni,
    required String name,
    required String location,
    required String matchScore,
    required List<String> tags,
    required String imageUrl,
    String? logoUrl,
  }) {
    return _HoverScale(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _outlineVariant.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Image Area
            SizedBox(
              height: 140,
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
                    bottom: 12,
                    left: 16,
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _outlineVariant.withOpacity(0.2)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: logoUrl != null 
                            ? Image.network(
                                logoUrl,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.school, color: _primary),
                              )
                            : const Icon(Icons.school, color: _primary),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [_matchBgStart, _matchBgEnd],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 2,
                                offset: const Offset(0, 1),
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.bolt, color: _matchText, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                '$matchScore MATCH',
                                style: const TextStyle(
                                  color: _matchText,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0,
                                  fontFamily: 'Lexend',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Content Area
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                color: _onSurface,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Lexend',
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.location_on, color: _outline, size: 14),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    location,
                                    style: const TextStyle(
                                      color: _outline,
                                      fontSize: 12,
                                      fontFamily: 'Lexend',
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      _HoverIconButton(
                        icon: Icons.bookmark_border,
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: tags.map((tag) => _buildTag(tag)).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _HoverScale(
                          child: OutlinedButton(
                            onPressed: () => context.push('/university-detail', extra: uni),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _primary,
                              side: const BorderSide(color: _primary),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'View Details',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Lexend',
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _HoverScale(
                          child: ElevatedButton(
                            onPressed: () => context.push('/university-application', extra: uni),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primary,
                              foregroundColor: _onPrimary,
                              elevation: 4,
                              shadowColor: _primary.withOpacity(0.4),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Apply Now',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Lexend',
                              ),
                            ),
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
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _surfaceContainerHigh,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: _onSurfaceVariant,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
          fontFamily: 'Lexend',
        ),
      ),
    );
  }
}

// Reusable Hover Widgets for the awesome interactions requested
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

class _HoverIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _HoverIconButton({required this.icon, required this.onPressed});

  @override
  State<_HoverIconButton> createState() => _HoverIconButtonState();
}

class _HoverIconButtonState extends State<_HoverIconButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: IconButton(
        icon: Icon(widget.icon),
        color: _isHovered ? const Color(0xFF00246f) : const Color(0xFF757682),
        onPressed: widget.onPressed,
      ),
    );
  }
}
