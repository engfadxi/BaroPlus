import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/revision/providers/revision_providers.dart';
import '../widgets/shared_bottom_nav_bar.dart';

// Tailwind Colors from the provided HTML
const Color _primary = Color(0xFF00246f);
const Color _background = Color(0xFFfaf8ff);
const Color _surfaceContainerLowest = Color(0xFFffffff);
const Color _surfaceContainerLow = Color(0xFFf4f3fa);
const Color _outlineVariant = Color(0xFFc5c6d3);
const Color _onSurfaceVariant = Color(0xFF444651);
const Color _onSurface = Color(0xFF1a1b21);
const Color _primaryContainer = Color(0xFF1e3b8a);
const Color _onPrimaryContainer = Color(0xFF90a9ff);

class PdfSelectSubjectScreen extends ConsumerStatefulWidget {
  const PdfSelectSubjectScreen({super.key});

  @override
  ConsumerState<PdfSelectSubjectScreen> createState() => _PdfSelectSubjectScreenState();
}

class _PdfSelectSubjectScreenState extends ConsumerState<PdfSelectSubjectScreen> {
  String _searchQuery = '';

  static const List<IconData> _subjectIcons = [
    Icons.biotech,
    Icons.calculate,
    Icons.rocket_launch,
    Icons.science,
    Icons.history_edu,
    Icons.castle,
    Icons.palette,
    Icons.trending_up,
  ];

  static const List<Color> _iconColors = [
    Color(0xFF15803d), // green-700
    Color(0xFF1d4ed8), // blue-700
    Color(0xFFc2410c), // orange-700
    Color(0xFFbe185d), // pink-700
    Color(0xFF7e22ce), // purple-700
    Color(0xFFb45309), // amber-700
    Color(0xFF0f766e), // teal-700
    Color(0xFFb91c1c), // red-700
  ];

  static const List<Color> _bgColors = [
    Color(0xFFdcfce7), // green-100
    Color(0xFFdbeafe), // blue-100
    Color(0xFFffedd5), // orange-100
    Color(0xFFfce7f3), // pink-100
    Color(0xFFf3e8ff), // purple-100
    Color(0xFFfef3c7), // amber-100
    Color(0xFFccfbf1), // teal-100
    Color(0xFFfee2e2), // red-100
  ];

  static const List<double> _mockProgress = [
    0.70, 0.50, 0.30, 0.90, 0.15, 0.60, 0.0, 0.10
  ];

  @override
  Widget build(BuildContext context) {
    final subjectsAsync = ref.watch(subjectsProvider);

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background.withOpacity(0.9),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _primary),
          onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
        ),
        title: const Text(
          'Select Subject',
          style: TextStyle(
            color: _primary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Lexend',
            letterSpacing: -0.02,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, color: _primary),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: subjectsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: _primary)),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (subjects) {
          final filteredSubjects = subjects.where((s) {
            final name = (s['subject_name'] ?? s['name'] ?? '').toString().toLowerCase();
            return name.contains(_searchQuery.toLowerCase());
          }).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Banner
                const Text(
                  'Ready to Learn?',
                  style: TextStyle(
                    color: _primary,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'Lexend',
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Choose a subject from your curriculum to resume your progress and unlock new achievements.',
                  style: TextStyle(
                    color: _onSurfaceVariant,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),

                // Search / Filter
                Container(
                  decoration: BoxDecoration(
                    color: _surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    decoration: InputDecoration(
                      hintText: 'Search subjects...',
                      hintStyle: TextStyle(color: _onSurfaceVariant.withOpacity(0.6)),
                      prefixIcon: const Icon(Icons.search, color: _onSurfaceVariant, size: 20),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Subject Bento-Style Grid
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 140, // Fixed height to match the compact design
                  ),
                  itemCount: filteredSubjects.length,
                  itemBuilder: (context, index) {
                    final subj = filteredSubjects[index];
                    final topics = subj['topics'] as List? ?? [];
                    final numTopics = topics.length;
                    // Mock PDFs count
                    final numPdfs = numTopics * 3; 

                    final colorIdx = index % _iconColors.length;
                    final progress = _mockProgress[index % _mockProgress.length];

                    return _SubjectCard(
                      title: subj['subject_name'] ?? subj['name'] ?? '',
                      topicsCount: numTopics,
                      pdfsCount: numPdfs,
                      progress: progress,
                      icon: _subjectIcons[colorIdx],
                      iconColor: _iconColors[colorIdx],
                      bgColor: _bgColors[colorIdx],
                      onTap: () {
                        context.push(
                          '/subject-library'
                          '?subject_id=${subj['id'] ?? subj['subject_id']}'
                          '&subject_name=${Uri.encodeComponent(subj['subject_name'] ?? subj['name'] ?? 'Library')}',
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 32),

                // Call to Action Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Stack(
                    children: [
                      // Decorative Element
                      Positioned(
                        right: -40,
                        top: -40,
                        child: Container(
                          width: 128,
                          height: 128,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Missing a Subject?',
                            style: TextStyle(
                              color: _onPrimaryContainer,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Lexend',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Request a new study track or explore open courses.',
                            style: TextStyle(
                              color: _onPrimaryContainer.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: _primary,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text(
                              'Browse Marketplace',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const SharedBottomNavBar(currentIndex: 1),
    );
  }
}

class _SubjectCard extends StatefulWidget {
  final String title;
  final int topicsCount;
  final int pdfsCount;
  final double progress;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final VoidCallback onTap;

  const _SubjectCard({
    required this.title,
    required this.topicsCount,
    required this.pdfsCount,
    required this.progress,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.onTap,
  });

  @override
  State<_SubjectCard> createState() => _SubjectCardState();
}

class _SubjectCardState extends State<_SubjectCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _surfaceContainerLowest,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: widget.bgColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(widget.icon, color: widget.iconColor, size: 24),
                  ),
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: 1.0,
                          strokeWidth: 3,
                          color: _outlineVariant.withOpacity(0.5),
                        ),
                        CircularProgressIndicator(
                          value: widget.progress,
                          strokeWidth: 3,
                          strokeCap: StrokeCap.round,
                          color: _primary,
                        ),
                        Text(
                          '${(widget.progress * 100).toInt()}%',
                          style: const TextStyle(
                            color: _onSurface,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Lexend',
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${widget.topicsCount} Topics • ${widget.pdfsCount} PDFs',
                    style: const TextStyle(
                      color: _onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
