import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_theme.dart';
import '../widgets/shared_bottom_nav_bar.dart';
import '../core/services/university_service.dart';

class UniversityDirectoryScreen extends StatefulWidget {
  const UniversityDirectoryScreen({super.key});

  @override
  State<UniversityDirectoryScreen> createState() => _UniversityDirectoryScreenState();
}

class _UniversityDirectoryScreenState extends State<UniversityDirectoryScreen> {
  String _selectedFilter = 'ALL INSTITUTIONS';
  bool _isHoveringSearch = false;

  final List<String> _filters = [
    'ALL INSTITUTIONS',
    'TOP RANKED',
    'STEM MAJORS',
    'NORTH AMERICA',
    'EUROPE'
  ];

  final UniversityService _universityService = UniversityService();
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _universities = [];

  // Search
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadUniversities();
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
      setState(() => _searchQuery = value);
      _loadUniversities(search: value);
    });
  }

  Future<void> _loadUniversities({String? search}) async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final data = await _universityService.getUniversities(search: search);
      final List<Map<String, dynamic>> mappedUnis = data.map((u) {
        return {
          'id': u['id'],
          'name': u['name'] ?? 'Unknown University',
          'location': '${u['city'] ?? ''}, ${u['country'] ?? ''}'.trim().replaceAll(RegExp(r'^, |,$'), ''),
          'rank': u['international_rank'] != null ? 'Global #${u['international_rank']}' : (u['national_rank'] != null ? 'National #${u['national_rank']}' : 'Unranked'),
          'type': u['type'] ?? 'Public',
          'image': 'https://images.unsplash.com/photo-1541339907198-e08756dedf3f?auto=format&fit=crop&q=80',
          'promoted': u['is_verified'] == true,
        };
      }).toList();

      if (mounted) {
        setState(() {
          _universities = mappedUnis;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF00246F);
    const surfaceContainer = Color(0xFFEEEDF4);
    const surfaceContainerLowest = Color(0xFFFFFFFF);
    const onSurfaceVariant = Color(0xFF444651);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.9),
        elevation: 0,
        scrolledUnderElevation: 1,
        title: Row(
          children: [
            Icon(Icons.school, color: primaryColor),
            const SizedBox(width: 8),
            const Text(
              'BaroPlus',
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: onSurfaceVariant),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Search Input
              MouseRegion(
                onEnter: (_) => setState(() => _isHoveringSearch = true),
                onExit: (_) => setState(() => _isHoveringSearch = false),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  transform: Matrix4.identity()..scale(_isHoveringSearch ? 1.02 : 1.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F3FA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFC5C6D3)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Search universities...',
                      hintStyle: const TextStyle(color: onSurfaceVariant, fontSize: 14),
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF757682)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                _onSearchChanged('');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: _filters.map((filter) {
                    final isSelected = _selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: InkWell(
                        onTap: () => setState(() => _selectedFilter = filter),
                        borderRadius: BorderRadius.circular(20),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? primaryColor : surfaceContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              if (filter == 'ALL INSTITUTIONS') ...[
                                Icon(
                                  Icons.tune,
                                  size: 14,
                                  color: isSelected ? Colors.white : onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                              ],
                              Text(
                                filter,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : onSurfaceVariant,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),
              // Directory Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Explore Institutions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  Text(
                    '${_isLoading ? '...' : _universities.length} found',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // University List
              if (_isLoading)
                const Center(child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(color: primaryColor),
                ))
              else if (_error != null)
                Center(child: Text('Error: $_error', style: const TextStyle(color: Colors.red)))
              else if (_universities.isEmpty)
                const Center(child: Text('No institutions found.'))
              else
                ..._universities.map((uni) => _buildUniversityCard(uni, primaryColor, surfaceContainerLowest)),
              
              const SizedBox(height: 24),
              if (!_isLoading && _universities.isNotEmpty)
                Center(
                  child: Text('Showing ${_universities.length} of ${_universities.length} universities', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: primaryColor, width: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text(
                    'Load More Institutions',
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 100), // Padding for BottomNav and FAB
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: primaryColor,
        child: const Icon(Icons.support_agent, color: Colors.white),
      ),
      bottomNavigationBar: const SharedBottomNavBar(currentIndex: 0),
    );
  }

  Widget _buildUniversityCard(Map<String, dynamic> uni, Color primaryColor, Color surfaceContainerLowest) {
    bool isHovering = false;
    final bool promoted = uni['promoted'] as bool;
    
    return StatefulBuilder(
      builder: (context, setState) {
        return MouseRegion(
          onEnter: (_) => setState(() => isHovering = true),
          onExit: (_) => setState(() => isHovering = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: promoted ? const Color(0xFF1E3B8A) : surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: promoted ? primaryColor.withOpacity(0.2) : const Color(0xFFC5C6D3).withOpacity(0.3),
              ),
              boxShadow: [
                if (isHovering)
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (promoted)
                  Positioned(
                    top: -16,
                    right: -16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: const BoxDecoration(
                        color: Color(0xFF00246F),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(8),
                          topRight: Radius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'PROMOTED',
                        style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: NetworkImage(uni['image']),
                          fit: BoxFit.cover,
                        ),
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
                              Expanded(
                                child: Text(
                                  uni['name'],
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: promoted ? Colors.white : const Color(0xFF1A1B21),
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.bookmark_border,
                                color: promoted ? Colors.white : const Color(0xFF757682),
                                size: 20,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 14,
                                color: promoted ? Colors.white.withOpacity(0.8) : const Color(0xFF757682),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                uni['location'],
                                style: TextStyle(
                                  fontSize: 12,
                                  color: promoted ? Colors.white.withOpacity(0.8) : const Color(0xFF757682),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: promoted ? Colors.white.withOpacity(0.2) : const Color(0xFFB0EAF1).withOpacity(0.3),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      uni['rank'],
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        color: promoted ? Colors.white : const Color(0xFF316B71),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: promoted ? Colors.white.withOpacity(0.2) : const Color(0xFF4F05B8).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      uni['type'],
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        color: promoted ? Colors.white : const Color(0xFF4F05B8),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              InkWell(
                                onTap: () {
                                  context.push('/university-detail', extra: uni);
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: promoted ? Colors.white.withOpacity(0.2) : primaryColor.withOpacity(0.05),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        'VIEW DETAILS',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: promoted ? Colors.white : primaryColor,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.arrow_forward,
                                        size: 14,
                                        color: promoted ? Colors.white : primaryColor,
                                      ),
                                    ],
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
              ],
            ),
          ),
        );
      }
    );
  }
}
