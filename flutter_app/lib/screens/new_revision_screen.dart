import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_theme.dart';
import '../features/revision/providers/revision_providers.dart';

class NewRevisionScreen extends ConsumerStatefulWidget {
  const NewRevisionScreen({super.key});

  @override
  ConsumerState<NewRevisionScreen> createState() => _NewRevisionScreenState();
}

class _NewRevisionScreenState extends ConsumerState<NewRevisionScreen> {
  Map<String, dynamic>? _selectedSubject;
  Map<String, dynamic>? _selectedTopic;
  String _selectedMode = 'Quiz'; // 'Study', 'Quiz', or 'Timed'

  void _showSubjectPicker(List<Map<String, dynamic>> subjects) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Subject',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: BaroTheme.primaryNavy),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ...subjects.map((subject) => ListTile(
                        title: Text(subject['subject_name'] ?? subject['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                        trailing: (_selectedSubject?['subject_id'] ?? _selectedSubject?['id']) == (subject['subject_id'] ?? subject['id']) 
                            ? const Icon(Icons.check_circle, color: Color(0xFF1E3A8A)) 
                            : null,
                        onTap: () {
                          setState(() {
                            _selectedSubject = subject;
                            final topics = subject['topics'] as List?;
                            if (topics != null && topics.isNotEmpty) {
                              _selectedTopic = topics.first;
                            } else {
                              _selectedTopic = null;
                            }
                          });
                          if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); }
                        },
                      )),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showTopicPicker() {
    if (_selectedSubject == null) return;
    
    final topics = _selectedSubject!['topics'] as List? ?? [];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Topic',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: BaroTheme.primaryNavy),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (topics.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text('No topics available for this subject.'),
                        ),
                      ...topics.map((topic) => ListTile(
                        title: Text(topic['topic_name'] ?? topic['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                        trailing: (_selectedTopic?['topic_id'] ?? _selectedTopic?['id']) == (topic['topic_id'] ?? topic['id']) 
                            ? const Icon(Icons.check_circle, color: Color(0xFF1E3A8A)) 
                            : null,
                        onTap: () {
                          setState(() {
                            _selectedTopic = topic;
                          });
                          if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); }
                        },
                      )),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final subjectsAsync = ref.watch(subjectsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FE),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF111827), size: 20),
          onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
        ),
        title: const Text(
          'New Revision',
          style: TextStyle(
            color: BaroTheme.primaryNavy,
            fontWeight: FontWeight.w900,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF111827), size: 28),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: subjectsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: BaroTheme.primaryNavy)),
        error: (err, stack) => Center(child: Text('Error loading subjects: $err')),
        data: (subjects) {
          // Initialize default selection if not set
          if (_selectedSubject == null && subjects.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              setState(() {
                _selectedSubject = subjects.first;
                final topics = subjects.first['topics'] as List?;
                if (topics != null && topics.isNotEmpty) {
                  _selectedTopic = topics.first;
                }
              });
            });
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Hero Banner Card ─────────────────────────────────────────────
                Container(
                  width: double.infinity,
                  height: 140,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    image: const DecorationImage(
                      image: NetworkImage(
                        'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=600&auto=format&fit=crop&q=80',
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.black.withOpacity(0.2),
                        ],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'CONFIGURE SESSION',
                          style: TextStyle(
                            color: Color(0xFFD1D5DB),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Ready to Level Up?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // ── Select Subject Dropdown ──────────────────────────────────────
                const Text(
                  'SELECT SUBJECT',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () => _showSubjectPicker(subjects),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedSubject?['subject_name'] ?? _selectedSubject?['name'] ?? 'Select Subject',
                          style: const TextStyle(
                            color: Color(0xFF111827),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF1E3A8A)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // ── Select Topic Dropdown ────────────────────────────────────────
                const Text(
                  'SELECT TOPIC',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: _showTopicPicker,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedTopic?['topic_name'] ?? _selectedTopic?['name'] ?? 'Select Topic',
                          style: const TextStyle(
                            color: Color(0xFF111827),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF1E3A8A)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // ── Choose Mode Section ──────────────────────────────────────────
                const Text(
                  'CHOOSE MODE',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.3,
                  ),
                ),
                const SizedBox(height: 12),

                // Mode 1: Study Mode
                _buildModeCard(
                  modeKey: 'Study',
                  title: 'Study Mode',
                  subtitle: 'Instant feedback and explanations.',
                  icon: Icons.menu_book_outlined,
                  iconBgColor: const Color(0xFFCCFBF1),
                  iconColor: const Color(0xFF0D9488),
                ),
                const SizedBox(height: 12),

                // Mode 2: Quiz Mode
                _buildModeCard(
                  modeKey: 'Quiz',
                  title: 'Quiz Mode',
                  subtitle: 'Test your knowledge with a score summary.',
                  icon: Icons.help_outline_rounded,
                  iconBgColor: const Color(0xFFDBEAFE).withOpacity(0.3),
                  iconColor: Colors.white,
                ),
                const SizedBox(height: 12),

                // Mode 3: Timed Revision
                _buildModeCard(
                  modeKey: 'Timed',
                  title: 'Timed Revision',
                  subtitle: 'Practice under exam pressure with a countdown.',
                  icon: Icons.timer_outlined,
                  iconBgColor: const Color(0xFFEDE9FE),
                  iconColor: const Color(0xFF6D28D9),
                ),
                const SizedBox(height: 32),

                // ── Start Session CTA ────────────────────────────────────────────
                ElevatedButton.icon(
                  onPressed: _selectedTopic == null
                      ? null
                      : () {
                          final topicId = _selectedTopic!['topic_id'] ?? _selectedTopic!['id'] ?? 0;
                          final subjectName = _selectedSubject?['subject_name'] ?? _selectedSubject?['name'] ?? '';
                          final topicName = _selectedTopic?['topic_name'] ?? _selectedTopic?['name'] ?? '';
                          context.push(
                            '/active-session?topic_id=$topicId'
                            '&mode=${Uri.encodeComponent(_selectedMode)}'
                            '&subject=${Uri.encodeComponent(subjectName)}'
                            '&topic=${Uri.encodeComponent(topicName)}',
                          );
                        },
                  icon: const Icon(Icons.rocket_launch_outlined, color: Colors.white, size: 20),
                  label: const Text(
                    'Start Session',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    disabledBackgroundColor: const Color(0xFF9CA3AF),
                    minimumSize: const Size(double.infinity, 54),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 0,
                  ),
                ),
                const SizedBox(height: 16),

                // Estimating pace note
                Center(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 13, height: 1.4),
                      children: const [
                        TextSpan(text: 'Estimating '),
                        TextSpan(
                          text: '15 minutes',
                          style: TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold),
                        ),
                        TextSpan(text: ' for this session\nbased on your current pace.'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        }
      ),
    );
  }

  Widget _buildModeCard({
    required String modeKey,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
  }) {
    final isSelected = _selectedMode == modeKey;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedMode = modeKey;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E3A8A) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.transparent : const Color(0xFFE5E7EB),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF1E3A8A).withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF3B82F6).withOpacity(0.3) : iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : iconColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF111827),
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: isSelected ? const Color(0xFF93C5FD) : const Color(0xFF6B7280),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.white : const Color(0xFF9CA3AF),
                  width: 2,
                ),
              ),
              padding: const EdgeInsets.all(3),
              child: isSelected
                  ? Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
