import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/providers/auth_provider.dart';
import '../widgets/shared_bottom_nav_bar.dart';
import 'package:go_router/go_router.dart';
import '../core/services/university_service.dart';
import '../core/utils/university_image_helper.dart';

class FutureScreen extends ConsumerWidget {
  const FutureScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final String firstName = user?.firstName.isNotEmpty == true
        ? user!.firstName
        : user?.fullName.split(' ').first ?? 'there';
    final String initials = user != null
        ? (user.firstName.isNotEmpty ? user.firstName[0] : '') +
              (user.lastName.isNotEmpty ? user.lastName[0] : '')
        : '?';
    final String displayInitials = initials.trim().isEmpty ? '?' : initials.toUpperCase();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FC),
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: const Color(0xFF1E3A8A),
            child: Text(
              displayInitials,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
        title: const Text(
          'BaroPlus',
          style: TextStyle(
            color: Color(0xFF00205B),
            fontWeight: FontWeight.w900,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAiHubCard(firstName),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildActionCard(
                    'AI Study Plan',
                    'Optimize\nschedule',
                    Icons.calendar_today,
                    const Color(0xFFE0E7FF),
                    onTap: () => context.push('/study-plan'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildActionCard(
                    'AI Career Path',
                    'Future guidance\n',
                    Icons.rocket_launch_outlined,
                    const Color(0xFFD1FAE5),
                    onTap: () => context.push('/career-guidance'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Weekly Pulse',
                  style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.w600),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E7FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'HIGHLY PERSONALIZED',
                    style: TextStyle(color: Color(0xFF1E3A8A), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildPulseItem(
              'Focus on Integration',
              'Your scores in indefinite integrals have dropped by 12%. I recommend a 30-min deep dive tonight.',
              Icons.lightbulb_outline,
              const Color(0xFFCCFBF1),
              const Color(0xFF0F766E),
            ),
            const SizedBox(height: 12),
            _buildPulseItem(
              'Consistency Peak',
              'You\'ve hit a 5-day study streak! This pace increases your predicted grade to an A-.',
              Icons.trending_up,
              const Color(0xFFF3E8FF),
              const Color(0xFF6B21A8),
            ),
            const SizedBox(height: 32),
            const Text(
              'What\'s Next',
              style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: UniversityService().getUniversities(),
                builder: (context, snapshot) {
                  final unis = snapshot.data ?? [];
                  final uni = unis.isNotEmpty ? unis[0] : null;
                  final uniName = uni != null ? uni['name'] as String : 'Featured University';
                  final imageUrl = uni != null ? getUniversityCoverImage(uni) : 'https://images.unsplash.com/photo-1541339907198-e08756dedf3f?ixlib=rb-4.0.3&auto=format&fit=crop&w=600&q=80';
                  return ListView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    children: [
                      _buildNextCard(
                        uniName,
                        '92% Profile Alignment',
                        'UNIVERSITY MATCH',
                        imageUrl,
                      ),
                      _buildNextCard(
                        'Python for Data Science',
                        'Recommended Path',
                        'SKILL UP',
                        'https://images.unsplash.com/photo-1515879218367-8466d910aaa4?ixlib=rb-4.0.3&auto=format&fit=crop&w=600&q=80',
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: const SharedBottomNavBar(currentIndex: 3),
    );
  }

  Widget _buildAiHubCard(String firstName) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E3A8A),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3A8A).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Icon(Icons.psychology, size: 120, color: Colors.white.withOpacity(0.1)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: Color(0xFF6EE7B7), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'AI HUB ACTIVE',
                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Hello $firstName, I\'ve analyzed your latest results.',
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              Text(
                'Based on your recent activity, I\'ve identified key areas for immediate growth.',
                style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14, height: 1.5),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(String title, String subtitle, IconData icon, Color iconBg, {VoidCallback? onTap}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap ?? () {},
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                child: Icon(icon, color: const Color(0xFF1F2937), size: 20),
              ),
              const SizedBox(height: 16),
              Text(title, style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPulseItem(String title, String description, IconData icon, Color iconBg, Color iconColor) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                child: Icon(icon, color: iconColor, size: 16),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(description, style: const TextStyle(color: Color(0xFF4B5563), fontSize: 13, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNextCard(String title, String subtitle, String badge, String imageUrl) {
    return Container(
      width: 240,
      margin: const EdgeInsets.only(right: 16), // Replaces SizedBox spacer
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                    image: DecorationImage(
                      image: NetworkImage(imageUrl),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFF1E3A8A), borderRadius: BorderRadius.circular(4)),
                        child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(color: Color(0xFF111827), fontSize: 15, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(subtitle, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
