import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_theme.dart';
import '../features/revision/providers/revision_settings_provider.dart';

class RevisionSettingsScreen extends ConsumerWidget {
  const RevisionSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(revisionSettingsProvider);
    final notifier = ref.read(revisionSettingsProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FE),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF111827)),
          onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
        ),
        title: const Text(
          'Revision Settings',
          style: TextStyle(
            color: Color(0xFF111827),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded,
                color: Color(0xFF111827)),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Optimize Flow Card ──────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    right: -10,
                    top: -10,
                    child: Icon(
                      Icons.settings_suggest,
                      size: 80,
                      color: const Color(0xFF9CA3AF).withOpacity(0.3),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Optimize Flow',
                        style: TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Tailor your study\nenvironment for peak\ncognitive performance.',
                        style: TextStyle(
                          color: Color(0xFF4B5563),
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Session Preferences ─────────────────────────────────────────
            _SectionHeader(icon: Icons.timer_outlined, title: 'SESSION PREFERENCES'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Default Mode',
                      style: TextStyle(color: Color(0xFF374151), fontSize: 13)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _OptionButton(
                        label: 'Study',
                        isSelected: settings.defaultMode == 'Study' || settings.defaultMode == 'Smart Mix',
                        onTap: () => notifier.updateDefaultMode('Study'),
                      ),
                      const SizedBox(width: 8),
                      _OptionButton(
                        label: 'Quiz',
                        isSelected: settings.defaultMode == 'Quiz',
                        onTap: () => notifier.updateDefaultMode('Quiz'),
                      ),
                      const SizedBox(width: 8),
                      _OptionButton(
                        label: 'Timed',
                        isSelected: settings.defaultMode == 'Timed',
                        onTap: () => notifier.updateDefaultMode('Timed'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Preferred Session Length (mins)',
                      style: TextStyle(color: Color(0xFF374151), fontSize: 13)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _OptionButton(
                        label: '10',
                        isSelected: settings.sessionLengthMins == 10,
                        onTap: () => notifier.updateSessionLength(10),
                      ),
                      const SizedBox(width: 8),
                      _OptionButton(
                        label: '15',
                        isSelected: settings.sessionLengthMins == 15,
                        onTap: () => notifier.updateSessionLength(15),
                      ),
                      const SizedBox(width: 8),
                      _OptionButton(
                        label: '20',
                        isSelected: settings.sessionLengthMins == 20,
                        onTap: () => notifier.updateSessionLength(20),
                      ),
                      const SizedBox(width: 8),
                      _OptionButton(
                        label: '30',
                        isSelected: settings.sessionLengthMins == 30,
                        onTap: () => notifier.updateSessionLength(30),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Default Difficulty',
                      style: TextStyle(color: Color(0xFF374151), fontSize: 13)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: settings.defaultDifficulty,
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded,
                            color: Color(0xFF6B7280)),
                        style: const TextStyle(
                            color: Color(0xFF111827), fontSize: 14),
                        items: ['Adaptive', 'Beginner', 'Intermediate', 'Advanced']
                            .map((d) => DropdownMenuItem(
                                value: d, child: Text(d)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            notifier.updateDefaultDifficulty(val);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── AI & Notifications ──────────────────────────────────────────
            _SectionHeader(
                icon: Icons.psychology_outlined, title: 'AI & NOTIFICATIONS'),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ListTileWithSwitch(
                    title: 'Smart Reminders',
                    subtitle: 'Adaptive study pings based on focus',
                    value: settings.smartReminders,
                    onChanged: notifier.toggleSmartReminders,
                  ),
                  const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('AI Nudge Frequency',
                                style: TextStyle(
                                    color: Color(0xFF374151), fontSize: 13)),
                            Text(
                              settings.aiNudgeFrequency == 0.0
                                  ? 'Low'
                                  : settings.aiNudgeFrequency == 0.5
                                      ? 'Med'
                                      : 'High',
                              style: const TextStyle(
                                  color: Color(0xFF111827),
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SliderTheme(
                          data: SliderThemeData(
                            trackHeight: 2,
                            activeTrackColor: const Color(0xFF1E3A8A),
                            inactiveTrackColor: const Color(0xFFE5E7EB),
                            thumbColor: const Color(0xFF1E3A8A),
                            overlayColor:
                                const Color(0xFF1E3A8A).withOpacity(0.1),
                            tickMarkShape: const RoundSliderTickMarkShape(),
                            activeTickMarkColor: const Color(0xFF1E3A8A),
                            inactiveTickMarkColor: const Color(0xFFD1D5DB),
                          ),
                          child: Slider(
                            value: settings.aiNudgeFrequency,
                            divisions: 2,
                            onChanged: notifier.updateAiNudgeFrequency,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text('LOW',
                                  style: TextStyle(
                                      color: Color(0xFF6B7280),
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.1)),
                              Text('MED',
                                  style: TextStyle(
                                      color: Color(0xFF6B7280),
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.1)),
                              Text('HIGH',
                                  style: TextStyle(
                                      color: Color(0xFF6B7280),
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.1)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Daily Goal',
                            style: TextStyle(
                                color: Color(0xFF374151), fontSize: 14)),
                        Row(
                          children: [
                            _IncrementButton(
                              icon: Icons.remove,
                              onTap: () => notifier
                                  .updateDailyGoal(settings.dailyGoalMins - 5),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              '${settings.dailyGoalMins}m',
                              style: const TextStyle(
                                color: Color(0xFF111827),
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 16),
                            _IncrementButton(
                              icon: Icons.add,
                              onTap: () => notifier
                                  .updateDailyGoal(settings.dailyGoalMins + 5),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Content Management ──────────────────────────────────────────
            _SectionHeader(
                icon: Icons.create_new_folder_outlined,
                title: 'CONTENT MANAGEMENT'),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                children: [
                  _ActionTile(
                    icon: Icons.download_outlined,
                    title: 'Download Topics for Offline',
                    trailing: const Icon(Icons.chevron_right,
                        color: Color(0xFF9CA3AF), size: 20),
                    onTap: () {},
                  ),
                  const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  _ActionTile(
                    icon: Icons.delete_outline_rounded,
                    title: 'Clear Cached Questions',
                    trailing: const Text(
                      '24.5 MB',
                      style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 13,
                          fontWeight: FontWeight.w500),
                    ),
                    onTap: () {
                      notifier.clearCachedQuestions();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Cache cleared successfully.'),
                            behavior: SnackBarBehavior.floating),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Accessibility ───────────────────────────────────────────────
            _SectionHeader(
                icon: Icons.accessibility_new_outlined, title: 'ACCESSIBILITY'),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                children: [
                  _ListTileWithSwitch(
                    title: 'Text-to-Speech',
                    subtitle: 'Narrate questions & explanations',
                    value: settings.textToSpeech,
                    onChanged: notifier.toggleTextToSpeech,
                  ),
                  const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  _ListTileWithSwitch(
                    title: 'High Contrast Mode',
                    value: settings.highContrastMode,
                    onChanged: notifier.toggleHighContrastMode,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF111827), size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF4B5563),
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }
}

class _OptionButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF111827)
                  : const Color(0xFFE5E7EB),
              width: isSelected ? 1.5 : 1.0,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2))
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF111827),
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _ListTileWithSwitch extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ListTileWithSwitch({
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      color: Color(0xFF374151), fontSize: 14),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                        color: Color(0xFF6B7280), fontSize: 13),
                  ),
                ]
              ],
            ),
          ),
          Switch(
            value: value,
            activeColor: const Color(0xFF1E3A8A),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _IncrementButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IncrementButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Icon(icon, size: 16, color: const Color(0xFF6B7280)),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget trailing;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF111827), size: 20),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                    color: Color(0xFF374151), fontSize: 14),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
