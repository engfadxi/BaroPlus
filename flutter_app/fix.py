import sys

with open('lib/screens/university_portal_screen.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

start_index = -1
for i, line in enumerate(lines):
    if 'Widget _buildFeaturedUniversities(BuildContext context) {' in line:
        start_index = i
        break

if start_index == -1:
    print('Could not find _buildFeaturedUniversities')
    sys.exit(1)

content_to_keep = lines[:start_index]

new_content = """  Widget _buildFeaturedUniversities(BuildContext context) {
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
          'New Robotics Lab opens with $2M Grant from Tech Giants',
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
"""

with open('lib/screens/university_portal_screen.dart', 'w', encoding='utf-8') as f:
    f.writelines(content_to_keep)
    f.write(new_content)
