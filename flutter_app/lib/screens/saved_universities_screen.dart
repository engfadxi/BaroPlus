import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/shared_bottom_nav_bar.dart';
import '../core/services/university_service.dart';
import '../core/utils/university_image_helper.dart';

class SavedUniversitiesScreen extends StatelessWidget {
  const SavedUniversitiesScreen({super.key});

  // Colors based on Tailwind config
  static const Color _primary = Color(0xFF00246f);
  static const Color _onPrimary = Color(0xFFffffff);
  static const Color _surface = Color(0xFFfaf8ff);
  static const Color _onSurface = Color(0xFF1a1b21);
  static const Color _onSurfaceVariant = Color(0xFF444651);
  static const Color _outline = Color(0xFF757682);
  static const Color _outlineVariant = Color(0xFFc5c6d3);
  static const Color _surfaceContainer = Color(0xFFeeedf4);
  static const Color _surfaceContainerLow = Color(0xFFf4f3fa);
  static const Color _surfaceContainerHigh = Color(0xFFe9e7ef);
  static const Color _surfaceContainerHighest = Color(0xFFe3e1e9);
  static const Color _error = Color(0xFFba1a1a);
  static const Color _errorContainer = Color(0xFFffdad6);
  static const Color _secondaryContainer = Color(0xFFb0eaf1);
  static const Color _onSecondaryContainer = Color(0xFF316b71);
  static const Color _tertiaryFixed = Color(0xFFe9ddff);
  static const Color _onTertiaryFixedVariant = Color(0xFF5516be);
  static const Color _primaryContainer = Color(0xFF1e3b8a);
  static const Color _onPrimaryContainer = Color(0xFF90a9ff);
  static const Color _primaryFixed = Color(0xFFdce1ff);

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
            child: Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined, color: _onSurfaceVariant),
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
            const SizedBox(height: 16),
            _buildSearchAndFilter(),
            const SizedBox(height: 24),
            _buildSavedList(),
            const SizedBox(height: 32),
            _buildSuggestionSection(),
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
            side: const BorderSide(color: Colors.white, width: 4),
          ),
          elevation: 8,
          child: const Icon(Icons.add),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: const SharedBottomNavBar(currentIndex: 2),
    );
  }

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Saved Institutions',
          style: TextStyle(
            color: _primary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'Lexend',
            letterSpacing: -0.5,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'You have 4 universities bookmarked for the 2024 cycle.',
          style: TextStyle(
            color: _onSurfaceVariant,
            fontSize: 12,
            fontFamily: 'Lexend',
          ),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilter() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: _surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const TextField(
              decoration: InputDecoration(
                hintText: 'Search saved list...',
                hintStyle: TextStyle(
                  color: _outlineVariant,
                  fontSize: 12,
                  fontFamily: 'Lexend',
                ),
                prefixIcon: Icon(Icons.search, color: _outline, size: 20),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _HoverScale(
          child: Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: _surfaceContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.filter_list, color: _primary),
              onPressed: () {},
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSavedList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: UniversityService().getUniversities(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Padding(padding: EdgeInsets.all(32.0), child: CircularProgressIndicator()));
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Padding(padding: EdgeInsets.all(32.0), child: Text('No saved universities found.')));
        }
        
        final unis = snapshot.data!.take(3).toList();
        
        return Column(
          children: unis.asMap().entries.map((entry) {
            final index = entry.key;
            final u = entry.value;
            final name = u['name'] ?? 'Unknown';
            final location = '${u['city'] ?? ''}, ${u['country'] ?? ''}'.trim().replaceAll(RegExp(r'^, |,$'), '');
            
            if (index == 2) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildSimpleCard(
                  name: name,
                  location: location,
                  deadlineText: 'Deadline Tomorrow',
                ),
              );
            }
            
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildStandardCard(
                name: name,
                shortName: name,
                location: location,
                statusText: index == 0 ? 'APPLICATION STARTED' : 'INTERESTED',
                statusBg: index == 0 ? _secondaryContainer.withOpacity(0.3) : _surfaceContainerHighest,
                statusColor: index == 0 ? _onSecondaryContainer : _onSurfaceVariant,
                statusBorder: index == 0 ? _secondaryContainer.withOpacity(0.5) : _outlineVariant.withOpacity(0.3),
                imageUrl: getUniversityCoverImage(u),
                logoUrl: getUniversityLogoUrl(u),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildStandardCard({
    required String name,
    required String shortName,
    required String location,
    required String statusText,
    required Color statusBg,
    required Color statusColor,
    required Color statusBorder,
    required String imageUrl,
    String? logoUrl,
  }) {
    return _HoverScale(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _surfaceContainer),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // Image Stack
            SizedBox(
              height: 128,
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
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              )
                            ],
                            image: logoUrl != null
                                ? DecorationImage(
                                    image: NetworkImage(logoUrl),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: logoUrl == null
                              ? const Icon(Icons.school, color: _primary, size: 16)
                              : null,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          shortName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Lexend',
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _HoverScale(
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.bookmark,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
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
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.location_on, color: _onSurfaceVariant, size: 14),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    location,
                                    style: const TextStyle(
                                      color: _onSurfaceVariant,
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
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusBg,
                          border: Border.all(color: statusBorder),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                            fontFamily: 'Lexend',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _HoverScale(
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primary,
                              foregroundColor: _onPrimary,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'VIEW DETAILS',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                                fontFamily: 'Lexend',
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _HoverButtonColor(
                          idleColor: _surfaceContainerHigh,
                          hoverColor: _errorContainer,
                          idleTextColor: _onSurfaceVariant,
                          hoverTextColor: _error,
                          text: 'REMOVE',
                          onPressed: () {},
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

  Widget _buildSimpleCard({
    required String name,
    required String location,
    required String deadlineText,
  }) {
    return _HoverScale(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _surfaceContainer),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: _primaryFixed,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.account_balance, color: _primary, size: 32),
            ),
            const SizedBox(width: 16),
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
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    location,
                    style: const TextStyle(
                      color: _onSurfaceVariant,
                      fontSize: 12,
                      fontFamily: 'Lexend',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: _error,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        deadlineText.toUpperCase(),
                        style: const TextStyle(
                          color: _error,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                          fontFamily: 'Lexend',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: _outlineVariant),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionSection() {
    return _HoverScale(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _primaryContainer.withOpacity(0.1),
          border: Border.all(color: _primary.withOpacity(0.1)),
          borderRadius: BorderRadius.circular(32),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              bottom: -16,
              right: -16,
              child: Transform.rotate(
                angle: 0.2, // 12 degrees
                child: Icon(
                  Icons.auto_awesome,
                  size: 120,
                  color: _primary.withOpacity(0.05),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Based on your bookmarks',
                  style: TextStyle(
                    color: _primary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Lexend',
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "You might also like Imperial College London's AI program. Would you like to explore it?",
                  style: TextStyle(
                    color: _onSurfaceVariant,
                    fontSize: 14,
                    fontFamily: 'Lexend',
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: _onPrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 4,
                  ),
                  child: const Text(
                    'EXPLORE NOW',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                      fontFamily: 'Lexend',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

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

class _HoverButtonColor extends StatefulWidget {
  final Color idleColor;
  final Color hoverColor;
  final Color idleTextColor;
  final Color hoverTextColor;
  final String text;
  final VoidCallback onPressed;

  const _HoverButtonColor({
    required this.idleColor,
    required this.hoverColor,
    required this.idleTextColor,
    required this.hoverTextColor,
    required this.text,
    required this.onPressed,
  });

  @override
  State<_HoverButtonColor> createState() => _HoverButtonColorState();
}

class _HoverButtonColorState extends State<_HoverButtonColor> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: TextButton(
        onPressed: widget.onPressed,
        style: TextButton.styleFrom(
          backgroundColor: _isHovered ? widget.hoverColor : widget.idleColor,
          foregroundColor: _isHovered ? widget.hoverTextColor : widget.idleTextColor,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          widget.text,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
            fontFamily: 'Lexend',
          ),
        ),
      ),
    );
  }
}
