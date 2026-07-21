import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/auth_provider.dart';
import '../widgets/shared_bottom_nav_bar.dart';

// ── Local preferences provider (notification/dark-mode toggles) ───────────────
class _AppPreferences {
  final bool pushNotifications;
  final bool emailNotifications;
  final bool darkMode;

  const _AppPreferences({
    this.pushNotifications = true,
    this.emailNotifications = false,
    this.darkMode = false,
  });

  _AppPreferences copyWith({
    bool? pushNotifications,
    bool? emailNotifications,
    bool? darkMode,
  }) =>
      _AppPreferences(
        pushNotifications: pushNotifications ?? this.pushNotifications,
        emailNotifications: emailNotifications ?? this.emailNotifications,
        darkMode: darkMode ?? this.darkMode,
      );
}

class _PreferencesNotifier extends StateNotifier<_AppPreferences> {
  _PreferencesNotifier() : super(const _AppPreferences());

  void togglePush() =>
      state = state.copyWith(pushNotifications: !state.pushNotifications);
  void toggleEmail() =>
      state = state.copyWith(emailNotifications: !state.emailNotifications);
  void toggleDarkMode() =>
      state = state.copyWith(darkMode: !state.darkMode);
}

final _prefsProvider =
    StateNotifierProvider<_PreferencesNotifier, _AppPreferences>(
        (ref) => _PreferencesNotifier());

// ─────────────────────────────────────────────────────────────────────────────
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF111827)),
          onPressed: () {
            if (context.canPop()) {
              if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); }
            } else {
              context.go('/dashboard');
            }
          },
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
              color: Color(0xFF111827),
              fontSize: 18,
              fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
      ),
      body: Builder(builder: (context) {
        final authState = ref.watch(authProvider);
        final prefs = ref.watch(_prefsProvider);
        final user = authState.user;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              _buildProfileHeader(user),
              const SizedBox(height: 24),

              // ── ACCOUNT ────────────────────────────────────────────────────
              _buildSection(
                title: 'ACCOUNT',
                icon: Icons.person_outline,
                items: [
                  _SettingsItem(
                    icon: Icons.edit_outlined,
                    title: 'Edit Profile',
                    onTap: () => context.push('/edit-profile'),
                  ),
                  _SettingsItem(
                    icon: Icons.lock_outline,
                    title: 'Change Password',
                    onTap: () => _showChangePasswordDialog(context, ref),
                  ),
                  _SettingsItem(
                    icon: Icons.mail_outline,
                    title: 'Change Email',
                    onTap: () => _showChangeEmailDialog(context, ref),
                  ),
                  _SettingsItem(
                    icon: Icons.link,
                    title: 'Linked Accounts',
                    onTap: () => _showComingSoon(context, 'Linked Accounts'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── MY ACTIVITY ────────────────────────────────────────────────
              _buildSection(
                title: 'MY ACTIVITY',
                icon: Icons.assessment_outlined,
                items: [
                  _SettingsItem(
                    icon: Icons.leaderboard_outlined,
                    title: 'Leaderboard',
                    onTap: () => context.push('/leaderboard'),
                  ),
                  _SettingsItem(
                    icon: Icons.workspace_premium_outlined,
                    title: 'Certificates & Achievements',
                    onTap: () => context.push('/certificates'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── UNIVERSITY PORTAL ──────────────────────────────────────────
              _buildSection(
                title: 'UNIVERSITY PORTAL',
                icon: Icons.school_outlined,
                items: [
                  _SettingsItem(
                    icon: Icons.auto_awesome,
                    title: 'University Recommendations',
                    onTap: () => context.push('/university-portal'),
                  ),
                  _SettingsItem(
                    icon: Icons.menu_book_outlined,
                    title: 'University Directory',
                    onTap: () => context.push('/university-portal'),
                  ),
                  _SettingsItem(
                    icon: Icons.assignment_outlined,
                    title: 'Admission Requirements',
                    onTap: () => context.push('/university-portal'),
                  ),
                  _SettingsItem(
                    icon: Icons.account_tree_outlined,
                    title: 'Faculties & Programs',
                    onTap: () => context.push('/university-portal'),
                  ),
                  _SettingsItem(
                    icon: Icons.star_border,
                    title: 'Cut-off Marks',
                    onTap: () => context.push('/university-portal'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── NOTIFICATIONS ──────────────────────────────────────────────
              _buildSection(
                title: 'NOTIFICATIONS',
                icon: Icons.notifications_outlined,
                items: [
                  _SettingsItem(
                    icon: Icons.notifications_none,
                    title: 'Push Notifications',
                    trailing: _buildToggle(
                      value: prefs.pushNotifications,
                      onTap: () =>
                          ref.read(_prefsProvider.notifier).togglePush(),
                    ),
                    hideArrow: true,
                  ),
                  _SettingsItem(
                    icon: Icons.alternate_email,
                    title: 'Email Notifications',
                    trailing: _buildToggle(
                      value: prefs.emailNotifications,
                      onTap: () =>
                          ref.read(_prefsProvider.notifier).toggleEmail(),
                    ),
                    hideArrow: true,
                  ),
                  _SettingsItem(
                    icon: Icons.schedule,
                    title: 'Reminder Settings',
                    onTap: () => _showComingSoon(context, 'Reminder Settings'),
                  ),
                  _SettingsItem(
                    icon: Icons.alarm,
                    title: 'Study Schedule Alerts',
                    onTap: () =>
                        _showComingSoon(context, 'Study Schedule Alerts'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── DOWNLOADS ─────────────────────────────────────────────────
              _buildSection(
                title: 'DOWNLOADS',
                icon: Icons.download_outlined,
                items: [
                  _SettingsItem(
                    icon: Icons.picture_as_pdf_outlined,
                    title: 'Downloaded PDFs',
                    onTap: () => _showComingSoon(context, 'Downloaded PDFs'),
                  ),
                  _SettingsItem(
                    icon: Icons.offline_pin_outlined,
                    title: 'Offline Revision Materials',
                    onTap: () =>
                        _showComingSoon(context, 'Offline Revision Materials'),
                  ),
                  _SettingsItem(
                    icon: Icons.note_alt_outlined,
                    title: 'Saved Notes',
                    onTap: () => _showComingSoon(context, 'Saved Notes'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── PRIVACY & SECURITY ────────────────────────────────────────
              _buildSection(
                title: 'PRIVACY & SECURITY',
                icon: Icons.security_outlined,
                items: [
                  _SettingsItem(
                    icon: Icons.verified_user_outlined,
                    title: 'Two-Factor Authentication',
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2FE),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'ON',
                        style: TextStyle(
                            color: Color(0xFF0369A1),
                            fontSize: 10,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    hideArrow: true,
                    onTap: () =>
                        _showComingSoon(context, 'Two-Factor Authentication'),
                  ),
                  _SettingsItem(
                    icon: Icons.shield_outlined,
                    title: 'Privacy Settings',
                    onTap: () => _showComingSoon(context, 'Privacy Settings'),
                  ),
                  _SettingsItem(
                    icon: Icons.devices,
                    title: 'Login Devices',
                    onTap: () => _showComingSoon(context, 'Login Devices'),
                  ),
                  _SettingsItem(
                    icon: Icons.exit_to_app,
                    title: 'Logout From All Devices',
                    textColor: Colors.red,
                    iconColor: Colors.red,
                    hideArrow: true,
                    onTap: () async {
                      final confirmed =
                          await _showLogoutAllConfirmDialog(context);
                      if (confirmed == true) {
                        await ref.read(authProvider.notifier).logout();
                        if (context.mounted) context.go('/');
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── APP PREFERENCES ───────────────────────────────────────────
              _buildSection(
                title: 'APP PREFERENCES',
                icon: Icons.settings_outlined,
                items: [
                  _SettingsItem(
                    icon: Icons.dark_mode_outlined,
                    title: 'Dark Mode',
                    trailing: _buildToggle(
                      value: prefs.darkMode,
                      onTap: () =>
                          ref.read(_prefsProvider.notifier).toggleDarkMode(),
                    ),
                    hideArrow: true,
                  ),
                  _SettingsItem(
                    icon: Icons.language,
                    title: 'Language',
                    trailingText: 'English (US)',
                    onTap: () => _showComingSoon(context, 'Language Settings'),
                  ),
                  _SettingsItem(
                    icon: Icons.format_size,
                    title: 'Font Size',
                    trailingText: 'Medium',
                    hideArrow: true,
                    onTap: () => _showComingSoon(context, 'Font Size'),
                  ),
                  _SettingsItem(
                    icon: Icons.accessibility_new,
                    title: 'Accessibility',
                    onTap: () => _showComingSoon(context, 'Accessibility'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── SUPPORT ───────────────────────────────────────────────────
              _buildSection(
                title: 'SUPPORT',
                icon: Icons.help_outline,
                items: [
                  _SettingsItem(
                    icon: Icons.help_center_outlined,
                    title: 'Help Center',
                    onTap: () => _showComingSoon(context, 'Help Center'),
                  ),
                  _SettingsItem(
                    icon: Icons.quiz_outlined,
                    title: 'FAQs',
                    onTap: () => _showComingSoon(context, 'FAQs'),
                  ),
                  _SettingsItem(
                    icon: Icons.support_agent,
                    title: 'Contact Support',
                    onTap: () => _showComingSoon(context, 'Contact Support'),
                  ),
                  _SettingsItem(
                    icon: Icons.report_problem_outlined,
                    title: 'Report a Problem',
                    onTap: () => _showFeedbackDialog(
                        context, 'Report a Problem', 'Describe the issue...'),
                  ),
                  _SettingsItem(
                    icon: Icons.feedback_outlined,
                    title: 'Send Feedback',
                    onTap: () => _showFeedbackDialog(
                        context, 'Send Feedback', 'Share your feedback...'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── ABOUT ─────────────────────────────────────────────────────
              _buildSection(
                title: 'ABOUT',
                icon: Icons.info_outline,
                items: [
                  _SettingsItem(
                    icon: Icons.info_outline,
                    title: 'About BaroPlus',
                    onTap: () => _showAboutDialog(context),
                  ),
                  _SettingsItem(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy Policy',
                    onTap: () => _showComingSoon(context, 'Privacy Policy'),
                  ),
                  _SettingsItem(
                    icon: Icons.gavel_outlined,
                    title: 'Terms & Conditions',
                    onTap: () =>
                        _showComingSoon(context, 'Terms & Conditions'),
                  ),
                  const _SettingsItem(
                    icon: Icons.system_update_alt,
                    title: 'App Version',
                    trailingText: '2.4.1 (105)',
                    hideArrow: true,
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // ── Logout Button ─────────────────────────────────────────────
              Container(
                width: double.infinity,
                height: 54,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E3A8A), Color(0xFF0F172A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1E3A8A).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () async {
                    final confirmed = await _showLogoutConfirmDialog(context);
                    if (confirmed == true) {
                      await ref.read(authProvider.notifier).logout();
                      if (context.mounted) context.go('/');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(16)),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout_rounded, color: Colors.white, size: 22),
                      SizedBox(width: 12),
                      Text(
                        'Logout',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      }),
      bottomNavigationBar: const SharedBottomNavBar(currentIndex: 4),
    );
  }

  // ── Change Password Dialog ─────────────────────────────────────────────────
  void _showChangePasswordDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ChangePasswordDialog(ref: ref),
    );
  }

  // ── Change Email Dialog ────────────────────────────────────────────────────
  void _showChangeEmailDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ChangeEmailDialog(ref: ref),
    );
  }

  // ── Coming Soon SnackBar ───────────────────────────────────────────────────
  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature — coming soon!'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: const Color(0xFF1E3A8A),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ── Feedback Dialog ────────────────────────────────────────────────────────
  void _showFeedbackDialog(
      BuildContext context, String title, String hint) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A))),
        content: TextField(
          controller: ctrl,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFF1E3A8A), width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF6B7280))),
          ),
          ElevatedButton(
            onPressed: () {
              if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Thank you for your feedback!'),
                  backgroundColor: const Color(0xFF1E3A8A),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A8A),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: const Text('Submit',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ── About Dialog ──────────────────────────────────────────────────────────
  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E3A8A),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.auto_stories,
                  color: Colors.white, size: 40),
            ),
            const SizedBox(height: 16),
            const Text('BaroPlus',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A8A))),
            const SizedBox(height: 4),
            const Text('Version 2.4.1 (105)',
                style: TextStyle(color: Color(0xFF6B7280), fontSize: 13)),
            const SizedBox(height: 16),
            const Text(
              'Your academic companion for smarter studying, exam preparation, and university discovery.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF374151), fontSize: 14, height: 1.5),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10))),
              child:
                  const Text('Close', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  // ── Logout Confirm ────────────────────────────────────────────────────────
  Future<bool?> _showLogoutConfirmDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout',
            style: TextStyle(
                fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
        content: const Text('Are you sure you want to logout?',
            style: TextStyle(color: Color(0xFF374151))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF6B7280))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child:
                const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showLogoutAllConfirmDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout All Devices',
            style: TextStyle(
                fontWeight: FontWeight.bold, color: Colors.red)),
        content: const Text(
            'This will log you out from all devices. Continue?',
            style: TextStyle(color: Color(0xFF374151))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF6B7280))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: const Text('Logout All',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ── UI Helpers ────────────────────────────────────────────────────────────

  Widget _buildProfileHeader(dynamic user) {
    final String displayName = (user != null && user.fullName.isNotEmpty)
        ? user.fullName
        : 'My Profile';
    final String displayEmail = user?.email ?? '';
    final String initials = displayName.trim().isNotEmpty
        ? displayName
            .trim()
            .split(' ')
            .map((w) => w.isNotEmpty ? w[0] : '')
            .take(2)
            .join()
            .toUpperCase()
        : '?';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3F4F6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: const Color(0xFF1E3A8A),
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1E3A8A),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit, size: 12, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  displayEmail,
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<_SettingsItem> items,
    Widget? bottomWidget,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8),
          child: Row(
            children: [
              Icon(icon, size: 14, color: const Color(0xFF6B7280)),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF3F4F6)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              ...items.asMap().entries.map((entry) {
                final int idx = entry.key;
                final _SettingsItem item = entry.value;
                return Column(
                  children: [
                    item,
                    if (idx < items.length - 1)
                      const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFF3F4F6),
                          indent: 56),
                  ],
                );
              }),
              if (bottomWidget != null) bottomWidget,
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildToggle({required bool value, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        width: 44,
        height: 24,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: value ? const Color(0xFF1E3A8A) : const Color(0xFFE5E7EB),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Change Password Dialog ─────────────────────────────────────────────────────
class _ChangePasswordDialog extends ConsumerStatefulWidget {
  final WidgetRef ref;
  const _ChangePasswordDialog({required this.ref});

  @override
  ConsumerState<_ChangePasswordDialog> createState() =>
      _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends ConsumerState<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _oldCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final error = await ref.read(authProvider.notifier).changePassword(
          oldPassword: _oldCtrl.text,
          newPassword: _newCtrl.text,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error == null) {
      if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('Password changed successfully!'),
          ]),
          backgroundColor: const Color(0xFF1E3A8A),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else {
      setState(() => _errorMessage = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.lock_outline, color: Color(0xFF1E3A8A), size: 22),
          SizedBox(width: 8),
          Text('Change Password',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A8A))),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_errorMessage != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.red, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_errorMessage!,
                            style: const TextStyle(
                                color: Colors.red, fontSize: 13)),
                      ),
                    ],
                  ),
                ),
              _buildPasswordField(
                label: 'Current Password',
                controller: _oldCtrl,
                obscure: _obscureOld,
                onToggle: () => setState(() => _obscureOld = !_obscureOld),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter current password' : null,
              ),
              const SizedBox(height: 12),
              _buildPasswordField(
                label: 'New Password',
                controller: _newCtrl,
                obscure: _obscureNew,
                onToggle: () => setState(() => _obscureNew = !_obscureNew),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter new password';
                  if (v.length < 8) return 'At least 8 characters';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              _buildPasswordField(
                label: 'Confirm New Password',
                controller: _confirmCtrl,
                obscure: _obscureConfirm,
                onToggle: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Confirm password';
                  if (v != _newCtrl.text) return 'Passwords do not match';
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
          child: const Text('Cancel',
              style: TextStyle(color: Color(0xFF6B7280))),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1E3A8A),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Text('Update', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool obscure,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
        border:
            OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: Color(0xFF1E3A8A), width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        suffixIcon: IconButton(
          icon: Icon(
              obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              size: 20,
              color: const Color(0xFF9CA3AF)),
          onPressed: onToggle,
        ),
      ),
    );
  }
}

// ── Change Email Dialog ────────────────────────────────────────────────────────
class _ChangeEmailDialog extends ConsumerStatefulWidget {
  final WidgetRef ref;
  const _ChangeEmailDialog({required this.ref});

  @override
  ConsumerState<_ChangeEmailDialog> createState() => _ChangeEmailDialogState();
}

class _ChangeEmailDialogState extends ConsumerState<_ChangeEmailDialog> {
  final _formKey = GlobalKey<FormState>();
  final _newEmailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _obscurePass = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _newEmailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final error = await ref.read(authProvider.notifier).changeEmail(
          newEmail: _newEmailCtrl.text.trim(),
          password: _passwordCtrl.text,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error == null) {
      if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('Email updated successfully!'),
          ]),
          backgroundColor: const Color(0xFF1E3A8A),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else {
      setState(() => _errorMessage = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentEmail =
        ref.read(authProvider).user?.email ?? '';

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.mail_outline, color: Color(0xFF1E3A8A), size: 22),
          SizedBox(width: 8),
          Text('Change Email',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A8A))),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (currentEmail.isNotEmpty) ...[
                const Text('Current email:',
                    style: TextStyle(
                        fontSize: 11, color: Color(0xFF6B7280))),
                const SizedBox(height: 2),
                Text(currentEmail,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827))),
                const SizedBox(height: 16),
              ],
              if (_errorMessage != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.red, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_errorMessage!,
                            style: const TextStyle(
                                color: Colors.red, fontSize: 13)),
                      ),
                    ],
                  ),
                ),
              TextFormField(
                controller: _newEmailCtrl,
                keyboardType: TextInputType.emailAddress,
                style:
                    const TextStyle(fontSize: 14, color: Color(0xFF111827)),
                decoration: InputDecoration(
                  labelText: 'New Email Address',
                  labelStyle: const TextStyle(
                      fontSize: 13, color: Color(0xFF6B7280)),
                  prefixIcon: const Icon(Icons.email_outlined,
                      size: 20, color: Color(0xFF9CA3AF)),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: Color(0xFF1E3A8A), width: 2),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Enter new email';
                  }
                  if (!v.contains('@') || !v.contains('.')) {
                    return 'Enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordCtrl,
                obscureText: _obscurePass,
                style:
                    const TextStyle(fontSize: 14, color: Color(0xFF111827)),
                decoration: InputDecoration(
                  labelText: 'Current Password',
                  labelStyle: const TextStyle(
                      fontSize: 13, color: Color(0xFF6B7280)),
                  prefixIcon: const Icon(Icons.lock_outline,
                      size: 20, color: Color(0xFF9CA3AF)),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: Color(0xFF1E3A8A), width: 2),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  suffixIcon: IconButton(
                    icon: Icon(
                        _obscurePass
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                        color: const Color(0xFF9CA3AF)),
                    onPressed: () =>
                        setState(() => _obscurePass = !_obscurePass),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter your password' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
          child: const Text('Cancel',
              style: TextStyle(color: Color(0xFF6B7280))),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1E3A8A),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Text('Update', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}

// ── Settings Item ─────────────────────────────────────────────────────────────
class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final String? trailingText;
  final Color? textColor;
  final Color? iconColor;
  final bool hideArrow;
  final VoidCallback? onTap;

  const _SettingsItem({
    required this.icon,
    required this.title,
    this.trailing,
    this.trailingText,
    this.textColor,
    this.iconColor,
    this.hideArrow = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        hoverColor: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Icon(icon,
                  size: 20, color: iconColor ?? const Color(0xFF1E3A8A)),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: textColor ?? const Color(0xFF111827),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (trailingText != null) ...[
                Text(
                  trailingText!,
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (trailing != null) trailing!,
              if (trailing == null && !hideArrow)
                const Icon(Icons.chevron_right,
                    size: 18, color: Color(0xFF9CA3AF)),
            ],
          ),
        ),
      ),
    );
  }
}
