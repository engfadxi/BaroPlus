import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_theme.dart';
import '../core/config/app_config.dart';
import '../core/services/api_client.dart';

// ── Models & State ────────────────────────────────────────────────────────────

class TaskItem {
  final String id;
  final String title;
  final bool isCompleted;

  TaskItem({required this.id, required this.title, this.isCompleted = false});

  TaskItem copyWith({bool? isCompleted}) {
    return TaskItem(
      id: id,
      title: title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class RoadmapMilestone {
  final String id;
  final String title;
  final String badgeText;
  final Color badgeBg;
  final Color badgeTextCol;
  final String description;
  final List<TaskItem> tasks;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final bool isFaded;

  RoadmapMilestone({
    required this.id,
    required this.title,
    required this.badgeText,
    required this.badgeBg,
    required this.badgeTextCol,
    required this.description,
    required this.tasks,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    this.isFaded = false,
  });

  RoadmapMilestone copyWith({List<TaskItem>? tasks}) {
    return RoadmapMilestone(
      id: id,
      title: title,
      badgeText: badgeText,
      badgeBg: badgeBg,
      badgeTextCol: badgeTextCol,
      description: description,
      tasks: tasks ?? this.tasks,
      icon: icon,
      iconBg: iconBg,
      iconColor: iconColor,
      isFaded: isFaded,
    );
  }

  factory RoadmapMilestone.fromJson(Map<String, dynamic> json) {
    IconData getIcon(String name) {
      switch (name) {
        case 'device_thermostat': return Icons.device_thermostat;
        case 'menu_book': return Icons.menu_book;
        case 'functions': default: return Icons.functions;
      }
    }
    
    Color parseColor(String hex) {
      if (hex.startsWith('#')) {
        hex = hex.replaceFirst('#', '0xFF');
      }
      return Color(int.parse(hex));
    }

    return RoadmapMilestone(
      id: json['id'].toString(),
      title: json['title'] ?? '',
      badgeText: json['badge_text'] ?? '',
      badgeBg: parseColor(json['badge_bg_hex'] ?? '#E0E7FF'),
      badgeTextCol: parseColor(json['badge_text_hex'] ?? '#4F46E5'),
      description: json['description'] ?? '',
      icon: getIcon(json['icon_name'] ?? ''),
      iconBg: parseColor(json['icon_bg_hex'] ?? '#1E3A8A'),
      iconColor: parseColor(json['icon_color_hex'] ?? '#FFFFFF'),
      isFaded: json['is_faded'] ?? false,
      tasks: (json['tasks'] as List?)?.map((t) => TaskItem(
        id: t['id'].toString(),
        title: t['title'] ?? '',
        isCompleted: t['is_completed'] ?? false,
      )).toList() ?? [],
    );
  }
}

class StudyPlanState {
  final List<RoadmapMilestone> milestones;
  final int totalTasks;
  final int baseCompleted;

  StudyPlanState({required this.milestones, required this.totalTasks, this.baseCompleted = 10});

  int get completedTasks {
    int count = 0;
    for (var m in milestones) {
      for (var t in m.tasks) {
        if (t.isCompleted) count++;
      }
    }
    return baseCompleted + count;
  }
  
  double get progress => totalTasks == 0 ? 0 : completedTasks / totalTasks;
}

class StudyPlanNotifier extends StateNotifier<AsyncValue<StudyPlanState>> {
  StudyPlanNotifier() : super(const AsyncValue.loading()) {
    fetchPlan();
  }

  Future<void> fetchPlan() async {
    try {
      final dio = ApiClient.instance.dio;
      final response = await dio.get('${AppConfig.baseUrl}/revisions/study-plan/');
      
      final data = response.data;
      final milestonesJson = data['milestones'] as List? ?? [];
      
      final milestones = milestonesJson.map((m) => RoadmapMilestone.fromJson(m)).toList();
      
      state = AsyncValue.data(StudyPlanState(
        milestones: milestones,
        totalTasks: data['total_tasks_mock'] ?? 18,
        baseCompleted: data['base_completed_mock'] ?? 10,
      ));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleTask(String milestoneId, String taskId) async {
    // Optimistic update
    final oldState = state;
    if (state is AsyncData) {
      final current = state.value!;
      final newMilestones = current.milestones.map((m) {
        if (m.id == milestoneId) {
          final newTasks = m.tasks.map((t) {
            if (t.id == taskId) return t.copyWith(isCompleted: !t.isCompleted);
            return t;
          }).toList();
          return m.copyWith(tasks: newTasks);
        }
        return m;
      }).toList();
      
      state = AsyncValue.data(StudyPlanState(
        milestones: newMilestones,
        totalTasks: current.totalTasks,
        baseCompleted: current.baseCompleted,
      ));
    }

    // Backend call
    try {
      final dio = ApiClient.instance.dio;
      await dio.post('${AppConfig.baseUrl}/revisions/study-plan/tasks/$taskId/toggle/');
    } catch (e) {
      // Revert on error
      state = oldState;
    }
  }
}

final studyPlanProvider = StateNotifierProvider<StudyPlanNotifier, AsyncValue<StudyPlanState>>((ref) {
  return StudyPlanNotifier();
});

// ── Screen ────────────────────────────────────────────────────────────────────

class StudyPlanScreen extends ConsumerWidget {
  const StudyPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(studyPlanProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF111827)),
          onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
        ),
        title: const Text(
          'AI Study Plan',
          style: TextStyle(color: Color(0xFF111827), fontSize: 18, fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined, color: Color(0xFF111827)),
            onPressed: () async {
              final selectedDate = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now().add(const Duration(days: 365)),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: Color(0xFF1E3A8A), // BaroTheme.primaryNavy
                        onPrimary: Colors.white,
                        onSurface: Color(0xFF111827),
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              // In the future, this selectedDate could be used to fetch the study plan for a specific week
            },
          ),
        ],
      ),
      body: stateAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text('Error: $err')),
        data: (state) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Overall Progress Card
              _buildProgressCard(state),
              const SizedBox(height: 24),

              // Weekly Roadmap
              const Text(
                'Weekly Roadmap',
                style: TextStyle(color: Color(0xFF111827), fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 16),
              _buildTimeline(state, ref),
              const SizedBox(height: 24),

              // Mentor AI Tips
              _buildAiTipsCard(),
              const SizedBox(height: 32),

              // Skill Proficiency
              const Text(
                'Skill Proficiency',
                style: TextStyle(color: Color(0xFF111827), fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildSkillCard('Problem Solving', 0.78, '78%')),
                  const SizedBox(width: 12),
                  Expanded(child: _buildSkillCard('Critical Analysis', 0.42, '42%')),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildProgressCard(StudyPlanState state) {
    final pct = (state.progress * 100).toInt();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'OVERALL PROGRESS',
                style: TextStyle(color: Color(0xFF6B8CC2), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.0),
              ),
              Text(
                '$pct%',
                style: const TextStyle(color: BaroTheme.primaryNavy, fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Stack(
            children: [
              Container(height: 8, decoration: BoxDecoration(color: const Color(0xFFE5E7EB), borderRadius: BorderRadius.circular(4))),
              FractionallySizedBox(
                widthFactor: state.progress.clamp(0.0, 1.0),
                child: Container(height: 8, decoration: BoxDecoration(color: BaroTheme.primaryNavy, borderRadius: BorderRadius.circular(4))),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${state.completedTasks} of ${state.totalTasks} milestone tasks completed',
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(StudyPlanState state, WidgetRef ref) {
    return Column(
      children: List.generate(state.milestones.length, (i) {
        final isLast = i == state.milestones.length - 1;
        return _buildTimelineItem(state.milestones[i], isLast, ref);
      }),
    );
  }

  Widget _buildTimelineItem(RoadmapMilestone milestone, bool isLast, WidgetRef ref) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline line & icon
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(color: milestone.iconBg, shape: BoxShape.circle),
                  child: Icon(milestone.icon, color: milestone.iconColor, size: 18),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1,
                      color: const Color(0xFFD1D5DB),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          
          // Card content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            milestone.title,
                            style: TextStyle(
                              color: milestone.isFaded ? const Color(0xFF6B7280) : const Color(0xFF111827),
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: milestone.badgeBg, borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            milestone.badgeText,
                            style: TextStyle(color: milestone.badgeTextCol, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      milestone.description,
                      style: TextStyle(color: milestone.isFaded ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563), fontSize: 13, height: 1.4),
                    ),
                    if (milestone.tasks.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      ...milestone.tasks.map((task) {
                        return GestureDetector(
                          onTap: () => ref.read(studyPlanProvider.notifier).toggleTask(milestone.id, task.id),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Row(
                              children: [
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: task.isCompleted ? BaroTheme.primaryNavy : Colors.transparent,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: task.isCompleted ? BaroTheme.primaryNavy : const Color(0xFFD1D5DB)),
                                  ),
                                  child: task.isCompleted ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    task.title,
                                    style: TextStyle(
                                      color: task.isCompleted ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563),
                                      fontSize: 13,
                                      decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiTipsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFCBD5E1),
          style: BorderStyle.solid,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.lightbulb, color: BaroTheme.primaryNavy, size: 20),
              SizedBox(width: 12),
              Text('Mentor AI Tips', style: TextStyle(color: BaroTheme.primaryNavy, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          _buildTip(
            'You usually perform better in Mathematics during the morning hours. Try scheduling Calculus before 11 AM.',
          ),
          const SizedBox(height: 16),
          _buildTip(
            'Take a 5-minute break for every 25 minutes of focus. Your focus retention dropped by 15% yesterday during long sessions.',
          ),
        ],
      ),
    );
  }

  Widget _buildTip(String text) {
    return IntrinsicHeight(
      child: Row(
        children: [
          Container(width: 3, color: BaroTheme.primaryNavy),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '"$text"',
              style: const TextStyle(color: Color(0xFF334155), fontSize: 13, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillCard(String title, double progress, String percentLabel) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF4B5563), fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(height: 6, decoration: BoxDecoration(color: const Color(0xFFE5E7EB), borderRadius: BorderRadius.circular(3))),
                    FractionallySizedBox(
                      widthFactor: progress.clamp(0.0, 1.0),
                      child: Container(height: 6, decoration: BoxDecoration(color: BaroTheme.primaryNavy, borderRadius: BorderRadius.circular(3))),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(percentLabel, style: const TextStyle(color: Color(0xFF111827), fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBottomNavItem(Icons.calendar_today, 'Plan', true),
              _buildBottomNavItem(Icons.menu_book_outlined, 'Subjects', false),
              _buildBottomNavItem(Icons.insights_outlined, 'Analytics', false),
              _buildBottomNavItem(Icons.person_outline, 'Profile', false),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem(IconData icon, String label, bool isActive) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: isActive ? BaroTheme.primaryNavy : const Color(0xFF9CA3AF), size: 22),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isActive ? BaroTheme.primaryNavy : const Color(0xFF9CA3AF),
            fontSize: 10,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
