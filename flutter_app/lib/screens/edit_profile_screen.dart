import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/dashboard_provider.dart';
import '../core/services/auth_service.dart';
import '../widgets/shared_bottom_nav_bar.dart';

// ── Main Learning Goal choices ────────────────────────────────────────────────
const _learningGoals = [
  'Improve exam scores',
  'University preparation',
  'Career skill building',
  'General knowledge',
  'Research & academia',
  'Professional certification',
];

// ── Notifier ──────────────────────────────────────────────────────────────────
class _EditProfileState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final String? successMessage;

  const _EditProfileState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.successMessage,
  });

  _EditProfileState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return _EditProfileState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class _EditProfileNotifier extends StateNotifier<_EditProfileState> {
  final AuthService _service;

  _EditProfileNotifier(this._service) : super(const _EditProfileState());

  Future<bool> save({
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String interests,
    required String? learningGoal,
  }) async {
    state = state.copyWith(isSaving: true, clearError: true, clearSuccess: true);

    try {
      await _service.updateProfile({
        'first_name': firstName.trim(),
        'last_name': lastName.trim(),
        'phone_number': phoneNumber.trim(),
        'bio': interests.trim(),
        if (learningGoal != null) 'city': learningGoal, // reuse city field to store goal
      });
      state = state.copyWith(isSaving: false, successMessage: 'Profile updated successfully!');
      return true;
    } on DioException catch (e) {
      final data = e.response?.data;
      String message = 'Failed to save profile.';
      if (data is Map && data.isNotEmpty) {
        final first = data.values.first;
        if (first is List && first.isNotEmpty) message = first.first.toString();
        if (first is String) message = first;
      }
      state = state.copyWith(isSaving: false, error: message);
      return false;
    } catch (_) {
      state = state.copyWith(isSaving: false, error: 'Unexpected error. Please try again.');
      return false;
    }
  }
}

final _editProfileProvider =
    StateNotifierProvider.autoDispose<_EditProfileNotifier, _EditProfileState>((ref) {
  return _EditProfileNotifier(ref.read(authServiceProvider));
});

// ── Screen ────────────────────────────────────────────────────────────────────
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _interestsController = TextEditingController();

  String? _selectedGoal;
  bool _initialized = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _interestsController.dispose();
    super.dispose();
  }

  void _initFromDashboard() {
    if (_initialized) return;
    final dashAsync = ref.read(dashboardProvider);
    dashAsync.whenData((data) {
      _firstNameController.text = data.user['first_name'] as String? ?? '';
      _lastNameController.text = data.user['last_name'] as String? ?? '';
      _phoneController.text = data.user['phone_number'] as String? ?? '';
      _interestsController.text = data.profile?['bio'] as String? ?? '';
      // goal stored in bio-style field for now
      _initialized = true;
      if (mounted) setState(() {});
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final notifier = ref.read(_editProfileProvider.notifier);
    final success = await notifier.save(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      phoneNumber: _phoneController.text,
      interests: _interestsController.text,
      learningGoal: _selectedGoal,
    );

    if (success && mounted) {
      // Refresh dashboard so the new name shows globally
      ref.invalidate(dashboardProvider);
      _showSuccessSnackBar();
    }
  }

  void _showSuccessSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1E3A8A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white),
            SizedBox(width: 12),
            Text('Profile saved!',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  String? _gradeDisplay(String? value) {
    if (value == null) return null;
    const map = {
      'primary': 'Primary School',
      'secondary': 'Secondary School',
      'university': 'University',
    };
    return map[value] ?? value;
  }

  @override
  Widget build(BuildContext context) {
    // Initialize controllers on first build when dashboard data is available
    _initFromDashboard();

    final editState = ref.watch(_editProfileProvider);
    final dashAsync = ref.watch(dashboardProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FC),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF111827)),
          onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            color: Color(0xFF1E3A8A),
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: true,
        actions: [
          if (editState.isSaving)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF1E3A8A),
                  ),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _save,
              child: const Text(
                'Save',
                style: TextStyle(
                  color: Color(0xFF1E3A8A),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: dashAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFF1E3A8A)),
        ),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_outlined, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              const Text('Could not load profile',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () => ref.refresh(dashboardProvider),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A)),
              ),
            ],
          ),
        ),
        data: (data) => Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Error Banner ──────────────────────────────────────────────
                if (editState.error != null)
                  _ErrorBanner(message: editState.error!),

                // ── Avatar Section ────────────────────────────────────────────
                const SizedBox(height: 16),
                Center(
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: const Color(0xFFE2E8F0),
                              child: Text(
                                _getInitials(
                                  data.user['first_name'] as String? ?? '',
                                  data.user['last_name'] as String? ?? '',
                                  data.user['email'] as String? ?? '',
                                ),
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E3A8A),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: -4,
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E3A8A),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                              ),
                              child: const Icon(Icons.camera_alt_outlined,
                                  size: 14, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'PROFILE PICTURE',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // ── Personal Information ──────────────────────────────────────
                _SectionHeader(
                  icon: Icons.person_outline,
                  title: 'Personal Information',
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _ProfileTextField(
                        label: 'First Name',
                        controller: _firstNameController,
                        prefixIcon: Icons.badge_outlined,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ProfileTextField(
                        label: 'Last Name',
                        controller: _lastNameController,
                        prefixIcon: Icons.badge_outlined,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _ProfileTextField(
                  label: 'Email Address',
                  initialValue: data.user['email'] as String? ?? '',
                  isReadOnly: true,
                  prefixIcon: Icons.email_outlined,
                  suffixIcon: Icons.info_outline,
                  helperText: 'Email cannot be changed here.',
                ),
                const SizedBox(height: 16),
                _ProfileTextField(
                  label: 'Phone Number',
                  controller: _phoneController,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 40),

                // ── Interests & Goals ─────────────────────────────────────────
                _SectionHeader(
                  icon: Icons.auto_awesome_outlined,
                  title: 'Interests & Goals',
                ),
                const SizedBox(height: 20),

                // Study Interests
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Study Interests',
                      style: TextStyle(
                        color: Color(0xFF374151),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD1D5DB)),
                      ),
                      child: TextFormField(
                        controller: _interestsController,
                        style: const TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'e.g., Quantum Physics, Literature...',
                          hintStyle: TextStyle(
                            color: Color(0xFF9CA3AF),
                            fontSize: 14,
                          ),
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Main Learning Goal dropdown
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Main Learning Goal',
                      style: TextStyle(
                        color: Color(0xFF374151),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD1D5DB)),
                      ),
                      child: DropdownButtonFormField<String>(
                        value: _selectedGoal,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                          border: InputBorder.none,
                        ),
                        hint: const Text(
                          'Select your goal',
                          style: TextStyle(
                            color: Color(0xFF9CA3AF),
                            fontSize: 14,
                          ),
                        ),
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF6B7280),
                          size: 22,
                        ),
                        style: const TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                        dropdownColor: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        items: _learningGoals.map((goal) {
                          return DropdownMenuItem<String>(
                            value: goal,
                            child: Text(goal),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => _selectedGoal = value);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // ── Summary Card ──────────────────────────────────────────────
                _ProfileSummaryCard(
                  email: data.user['email'] as String? ?? '',
                  currentSchool: data.profile?['school_name'] as String?,
                  currentGrade: _gradeDisplay(data.user['grade_level'] as String?),
                  joinedAt: data.user['created_at'] as String? ?? '',
                ),
                const SizedBox(height: 40),

                // ── Save Changes Button ───────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: editState.isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A8A),
                      disabledBackgroundColor: const Color(0xFF93C5FD),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 4,
                      shadowColor: const Color(0xFF1E3A8A).withOpacity(0.4),
                    ),
                    child: editState.isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle_outline_rounded,
                                  color: Colors.white, size: 22),
                              SizedBox(width: 10),
                              Text(
                                'Save Changes',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                Center(
                  child: Text(
                    'Updating your profile will refresh your\nacademic stats across all modules.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const SharedBottomNavBar(currentIndex: 4),
    );
  }

  String _getInitials(String firstName, String lastName, String email) {
    if (firstName.isNotEmpty && lastName.isNotEmpty) {
      return '${firstName[0]}${lastName[0]}'.toUpperCase();
    }
    if (firstName.isNotEmpty) return firstName[0].toUpperCase();
    if (email.isNotEmpty) return email[0].toUpperCase();
    return '?';
  }
}

// ── Reusable Widgets ──────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF1E3A8A), size: 22),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF1E3A8A),
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _ProfileTextField extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final bool isReadOnly;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final String? hint;
  final String? helperText;

  const _ProfileTextField({
    required this.label,
    this.controller,
    this.initialValue,
    this.isReadOnly = false,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.keyboardType,
    this.hint,
    this.helperText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: Color(0xFF4B5563),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: isReadOnly ? const Color(0xFFF3F4F6) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isReadOnly
                  ? const Color(0xFFE5E7EB)
                  : const Color(0xFFE5E7EB),
            ),
          ),
          child: TextFormField(
            controller: controller,
            initialValue: controller == null ? initialValue : null,
            readOnly: isReadOnly,
            keyboardType: keyboardType,
            validator: validator,
            style: TextStyle(
              color: isReadOnly ? const Color(0xFF6B7280) : const Color(0xFF111827),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Color(0xFFD1D5DB)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              border: InputBorder.none,
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.redAccent),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.redAccent),
              ),
              prefixIcon: prefixIcon != null
                  ? Icon(prefixIcon,
                      color: isReadOnly
                          ? const Color(0xFF9CA3AF)
                          : const Color(0xFF1E3A8A),
                      size: 20)
                  : null,
              suffixIcon: suffixIcon != null
                  ? Icon(suffixIcon, color: const Color(0xFF9CA3AF), size: 20)
                  : null,
            ),
          ),
        ),
        if (helperText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              helperText!,
              style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 11),
            ),
          ),
      ],
    );
  }
}

class _ProfileSummaryCard extends StatelessWidget {
  final String email;
  final String? currentSchool;
  final String? currentGrade;
  final String joinedAt;

  const _ProfileSummaryCard({
    required this.email,
    this.currentSchool,
    this.currentGrade,
    required this.joinedAt,
  });

  @override
  Widget build(BuildContext context) {
    String joinedFormatted = '';
    try {
      final dt = DateTime.parse(joinedAt);
      joinedFormatted =
          '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      joinedFormatted = joinedAt;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEFF6FF), Color(0xFFF0F9FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CURRENT PROFILE',
            style: TextStyle(
              color: Color(0xFF3B82F6),
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          _summaryRow(Icons.email_outlined, 'Email', email),
          if (currentSchool != null && currentSchool!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _summaryRow(Icons.school_outlined, 'School', currentSchool!),
          ],
          if (currentGrade != null && currentGrade!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _summaryRow(Icons.layers_outlined, 'Level', currentGrade!),
          ],
          const SizedBox(height: 8),
          _summaryRow(Icons.calendar_today_outlined, 'Joined', joinedFormatted),
        ],
      ),
    );
  }

  Widget _summaryRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF3B82F6)),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Color(0xFF1E3A8A),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                  color: Colors.redAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
