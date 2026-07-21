import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:go_router/go_router.dart';
import '../core/services/university_service.dart';

class ApplicationTrackingScreen extends StatelessWidget {
  const ApplicationTrackingScreen({super.key});

  // ── Colors from Tailwind config
  static const Color _background = Color(0xFFfaf8ff);
  static const Color _onBackground = Color(0xFF1a1b21);
  static const Color _surface = Color(0xFFfaf8ff);
  static const Color _onSurface = Color(0xFF1a1b21);
  static const Color _onSurfaceVariant = Color(0xFF444651);
  static const Color _primary = Color(0xFF00246f);
  static const Color _primaryContainer = Color(0xFF1e3b8a);
  static const Color _onPrimaryContainer = Color(0xFF90a9ff);
  static const Color _primaryFixed = Color(0xFFdce1ff);
  static const Color _secondary = Color(0xFF2d676d);
  static const Color _secondaryContainer = Color(0xFFb0eaf1);
  static const Color _onSecondaryContainer = Color(0xFF316b71);
  static const Color _secondaryFixed = Color(0xFFb3ecf4);
  static const Color _tertiary = Color(0xFF350083);
  static const Color _tertiaryContainer = Color(0xFF4f05b8);
  static const Color _onTertiaryContainer = Color(0xFFb99dff);
  static const Color _error = Color(0xFFba1a1a);
  static const Color _errorContainer = Color(0xFFffdad6);
  static const Color _surfaceContainerLowest = Color(0xFFffffff);
  static const Color _surfaceContainer = Color(0xFFeeedf4);
  static const Color _surfaceContainerHigh = Color(0xFFe9e7ef);
  static const Color _outlineVariant = Color(0xFFc5c6d3);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Padding(
              padding: const EdgeInsets.only(
                  top: 80, left: 16, right: 16, bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 24),
                  _buildStatsGrid(),
                  const SizedBox(height: 32),
                  _buildAppList(),
                  const SizedBox(height: 40),
                  _buildNextSteps(),
                  const SizedBox(height: 40),
                  _buildAdvisorCTA(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(64),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            decoration: BoxDecoration(
              color: _surface.withOpacity(0.9),
              border: const Border(bottom: BorderSide(color: _surfaceContainer)),
            ),
            child: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: _primary),
                          onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
                          splashRadius: 24,
                        ),
                        const Text(
                          'BaroPlus',
                          style: TextStyle(
                            color: _primary,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: _primaryFixed, width: 2),
                            image: const DecorationImage(
                              image: NetworkImage(
                                  'https://lh3.googleusercontent.com/aida-public/AB6AXuAG8fnJ8iDtZTklh2coHV5SO91_ordwUqZDVjwo4IJvAUfCQ4tS38dQEl1jtWGPDvZ549iLhdpLxD3IlBWEiJQhg_tp2bi3_L_VV2069oDRSOkq2YVQ2mzErUTne3eEFOoVR8v1edueq_0IGV0ugLgIfPvtgM25RAGywCfRRKcbH0Rjy9qWTwl2e27NUPsO2McYAXWN16O8CjkmahX0pqKdaO0nEeiSB3Bvl41dRok3m0mVnQK2dZal2Q'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'My Applications',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _onSurface,
            letterSpacing: -0.02 * 18,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'You have 4 active university submissions.',
          style: TextStyle(fontSize: 12, color: _onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 112,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _primaryContainer,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Icon(Icons.analytics, color: _onPrimaryContainer),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ACTIVE TRACKS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                        color: _onPrimaryContainer.withOpacity(0.8),
                      ),
                    ),
                    const Text(
                      '04',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: _onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 112,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _secondaryContainer,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Icon(Icons.verified, color: _onSecondaryContainer),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OFFERS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                        color: _onSecondaryContainer.withOpacity(0.8),
                      ),
                    ),
                    const Text(
                      '01',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: _onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAppList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: UniversityService().getUniversities(),
      builder: (context, snapshot) {
        final unis = snapshot.data ?? [];
        final uni1 = unis.isNotEmpty ? unis[0]['name'] : 'Global University';
        final uni2 = unis.length > 1 ? unis[1]['name'] : 'Tech Institute';
        final uni3 = unis.length > 2 ? unis[2]['name'] : 'State Academy';

        return Column(
          children: [
            _AppCard(
              school: uni1,
              program: 'M.S. Computer Science',
              icon: Icons.school_outlined,
              iconColor: _primary,
              statusLabel: 'Offered',
              statusColor: const Color(0xFF065f46),
              statusBg: const Color(0xFFd1fae5),
              glowColor: const Color(0xFF10b981).withOpacity(0.3),
              bottomLeftIcon: Icons.calendar_today_outlined,
              bottomLeftText: 'Submitted: Oct 12, 2023',
              actionText: 'View Details',
              showProgress: false,
            ),
            const SizedBox(height: 16),
            _AppCard(
              school: uni2,
              program: 'PhD Quantum Physics',
              icon: Icons.account_balance_outlined,
              iconColor: _primary,
              statusLabel: 'Under Review',
              statusColor: _primary,
              statusBg: _primaryFixed,
              glowColor: const Color(0xFF1e3b8a).withOpacity(0.2),
              bottomLeftIcon: Icons.history,
              bottomLeftText: 'Updated 2 days ago',
              showProgress: true,
              progressValue: 0.65,
            ),
            const SizedBox(height: 16),
            _AppCard(
              school: uni3,
              program: 'M.Phil Economics',
              icon: Icons.warning_amber_rounded,
              iconColor: _error,
              statusLabel: 'Action Required',
              statusColor: _error,
              statusBg: _errorContainer,
              glowColor: const Color(0xFFf59e0b).withOpacity(0.3),
              isError: true,
              errorText: 'Missing Document: Final Transcript (Official)',
              actionButtonText: 'Upload Now',
              showProgress: false,
            ),
          ],
        );
      },
    );
  }


  Widget _buildNextSteps() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: UniversityService().getUniversities(),
      builder: (context, snapshot) {
        final unis = snapshot.data ?? [];
        final uni1 = unis.isNotEmpty ? unis[0]['name'] : 'Global University';
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'RECOMMENDED NEXT STEPS',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: _outlineVariant,
              ),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              clipBehavior: Clip.none,
              child: Row(
                children: [
                  _NextStepCard(
                    icon: Icons.description_outlined,
                    title: 'Scholarship Match',
                    subtitle: '3 new grants matched your $uni1 offer.',
                    buttonText: 'Apply Early',
                    bgColor: _tertiaryContainer,
                    onBgColor: _onTertiaryContainer,
                    buttonTextColor: _tertiary,
                    watermarkIcon: Icons.auto_awesome,
                  ),
                  const SizedBox(width: 16),
                  _NextStepCard(
                    icon: Icons.home_work_outlined,
                    title: 'Housing Portal',
                    subtitle: 'Housing applications for Palo Alto open in 5 days.',
                    buttonText: 'Set Reminder',
                    bgColor: _secondary,
                    onBgColor: _secondaryFixed,
                    buttonTextColor: _secondary,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAdvisorCTA() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: UniversityService().getUniversities(),
      builder: (context, snapshot) {
        final unis = snapshot.data ?? [];
        final uni1 = unis.isNotEmpty ? unis[0]['name'] : 'Global University';

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _surfaceContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _outlineVariant),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Need Guidance?',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Talk to your dedicated advisor about your $uni1 \noffer details.',
                      style: const TextStyle(fontSize: 12, color: _onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.chat_bubble_outline, size: 18),
                      label: const Text('Talk to Advisor'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primary,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: _primary.withOpacity(0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: _primaryFixed,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
                child: const Icon(Icons.support_agent, color: _primary, size: 40),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomNav() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            color: _surface.withOpacity(0.9),
            border: const Border(top: BorderSide(color: _surfaceContainer)),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              )
            ],
          ),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _navItem(Icons.home, 'Home', false),
                    _navItem(Icons.edit_note, 'Apply', false),
                    _navItem(Icons.assignment_turned_in, 'Status', true),
                    _navItem(Icons.person, 'Profile', false),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, bool isActive) {
    if (isActive) {
      return Container(
        width: 64,
        height: 64,
        decoration: const BoxDecoration(
          color: _primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: _surfaceContainerLowest, size: 24),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: _surfaceContainerLowest,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: _onSurfaceVariant, size: 24),
        const SizedBox(height: 4),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: _onSurfaceVariant,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}

// ── Custom Widgets for Cards

class _AppCard extends StatefulWidget {
  final String school;
  final String program;
  final IconData icon;
  final Color iconColor;
  final String statusLabel;
  final Color statusColor;
  final Color statusBg;
  final Color glowColor;
  final IconData? bottomLeftIcon;
  final String? bottomLeftText;
  final String? actionText;
  final bool showProgress;
  final double? progressValue;
  final bool isError;
  final String? errorText;
  final String? actionButtonText;

  const _AppCard({
    required this.school,
    required this.program,
    required this.icon,
    required this.iconColor,
    required this.statusLabel,
    required this.statusColor,
    required this.statusBg,
    required this.glowColor,
    this.bottomLeftIcon,
    this.bottomLeftText,
    this.actionText,
    this.showProgress = false,
    this.progressValue,
    this.isError = false,
    this.errorText,
    this.actionButtonText,
  });

  @override
  State<_AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<_AppCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ApplicationTrackingScreen._surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.isError
                ? widget.iconColor.withOpacity(0.2)
                : ApplicationTrackingScreen._surfaceContainer,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.glowColor,
              blurRadius: _isHovered ? 20 : 15,
              spreadRadius: -3,
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: widget.isError
                            ? widget.statusBg.withOpacity(0.3)
                            : ApplicationTrackingScreen._surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: widget.isError
                              ? widget.iconColor.withOpacity(0.1)
                              : ApplicationTrackingScreen._outlineVariant,
                        ),
                      ),
                      child: Icon(widget.icon,
                          color: widget.iconColor, size: 32),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.school,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: ApplicationTrackingScreen._onSurface,
                          ),
                        ),
                        Text(
                          widget.program,
                          style: const TextStyle(
                            fontSize: 12,
                            color: ApplicationTrackingScreen._onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: widget.statusBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: widget.statusColor.withOpacity(0.2)),
                  ),
                  child: Text(
                    widget.statusLabel.toUpperCase(),
                    style: TextStyle(
                      color: widget.statusColor,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ],
            ),
            if (widget.showProgress) ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Review Progress',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: ApplicationTrackingScreen._primary)),
                  Text('${(widget.progressValue! * 100).toInt()}%',
                      style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: ApplicationTrackingScreen._onSurfaceVariant)),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: widget.progressValue,
                  minHeight: 8,
                  backgroundColor: ApplicationTrackingScreen._surfaceContainerHigh,
                  valueColor: AlwaysStoppedAnimation(
                      ApplicationTrackingScreen._primary),
                ),
              ),
            ],
            if (widget.isError && widget.errorText != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: widget.statusBg.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.errorText!,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: widget.iconColor),
                ),
              ),
            ],
            if (widget.bottomLeftText != null ||
                widget.actionText != null ||
                widget.actionButtonText != null) ...[
              const SizedBox(height: 12),
              const Divider(
                  color: ApplicationTrackingScreen._surfaceContainer),
              const SizedBox(height: 12),
              if (widget.actionButtonText != null)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.iconColor,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      widget.actionButtonText!,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (widget.bottomLeftText != null)
                      Row(
                        children: [
                          if (widget.bottomLeftIcon != null) ...[
                            Icon(widget.bottomLeftIcon,
                                size: 14,
                                color: ApplicationTrackingScreen._onSurfaceVariant),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            widget.bottomLeftText!,
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: ApplicationTrackingScreen._onSurfaceVariant),
                          ),
                        ],
                      ),
                    if (widget.actionText != null)
                      Row(
                        children: [
                          Text(
                            widget.actionText!,
                            style: const TextStyle(
                              color: ApplicationTrackingScreen._primary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_forward,
                              size: 14,
                              color: ApplicationTrackingScreen._primary),
                        ],
                      )
                  ],
                ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.push('/university-application'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ApplicationTrackingScreen._primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Start Application',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextStepCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String buttonText;
  final Color bgColor;
  final Color onBgColor;
  final Color buttonTextColor;
  final IconData? watermarkIcon;

  const _NextStepCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.bgColor,
    required this.onBgColor,
    required this.buttonTextColor,
    this.watermarkIcon,
  });

  @override
  State<_NextStepCard> createState() => _NextStepCardState();
}

class _NextStepCardState extends State<_NextStepCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 256, // w-64
        decoration: BoxDecoration(
          color: widget.bgColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_isHovered ? 0.2 : 0.1),
              blurRadius: _isHovered ? 12 : 8,
              offset: Offset(0, _isHovered ? 6 : 4),
            )
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            if (widget.watermarkIcon != null)
              Positioned(
                right: -20,
                bottom: -20,
                child: Icon(
                  widget.watermarkIcon,
                  size: 100,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(widget.icon, color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.subtitle,
                    style: TextStyle(
                      color: widget.onBgColor.withOpacity(0.9),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: widget.buttonTextColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      minimumSize: const Size(0, 32),
                    ),
                    child: Text(
                      widget.buttonText,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
