import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../core/providers/certificates_provider.dart';

class CertificatesScreen extends ConsumerWidget {
  const CertificatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(certificatesProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FC),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF8F9FC),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF111827)),
            onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
          ),
          title: const Text(
            'Certificates & Achievements',
            style: TextStyle(
              color: Color(0xFF111827),
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          centerTitle: true,
          bottom: const TabBar(
            labelColor: Color(0xFF3B82F6),
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xFF3B82F6),
            tabs: [
              Tab(text: 'Certificates'),
              Tab(text: 'Achievements'),
            ],
          ),
        ),
        body: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : state.error != null
                ? Center(
                    child: Text(
                      'Error: ${state.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  )
                : TabBarView(
                    children: [
                      _buildCertificatesTab(context, state.certificates),
                      _buildAchievementsTab(context, state.achievements),
                    ],
                  ),
      ),
    );
  }

  Widget _buildCertificatesTab(BuildContext context, List certificates) {
    if (certificates.isEmpty) {
      return _buildEmptyState(
        icon: Icons.workspace_premium_outlined,
        title: 'No Certificates Yet',
        message: 'Complete courses to earn certificates or upload your external ones.',
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: certificates.length,
      itemBuilder: (context, index) {
        final cert = certificates[index];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.only(bottom: 16),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFEFF6FF),
              child: const Icon(Icons.description, color: Color(0xFF3B82F6)),
            ),
            title: Text(
              cert.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('Issued by: ${cert.issuer}'),
                const SizedBox(height: 4),
                Text('Date: ${cert.dateIssued}'),
              ],
            ),
            isThreeLine: true,
            trailing: cert.credentialUrl != null
                ? IconButton(
                    icon: const Icon(Icons.open_in_new, color: Colors.blue),
                    onPressed: () {
                      // Handle opening credential url
                    },
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildAchievementsTab(BuildContext context, List achievements) {
    if (achievements.isEmpty) {
      return _buildEmptyState(
        icon: Icons.emoji_events_outlined,
        title: 'No Achievements Yet',
        message: 'Keep learning and completing exams to earn achievements!',
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: achievements.length,
      itemBuilder: (context, index) {
        final studentAchievement = achievements[index];
        final achievement = studentAchievement.achievement;
        
        DateTime? earnedDate;
        try {
          earnedDate = DateTime.parse(studentAchievement.earnedAt);
        } catch (_) {}

        final formattedDate = earnedDate != null
            ? DateFormat.yMMMd().format(earnedDate)
            : '';

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: _parseColor(achievement.color).withOpacity(0.1),
                  child: Icon(
                    Icons.star_rounded, // fallback icon
                    size: 32,
                    color: _parseColor(achievement.color),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  achievement.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  formattedDate,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState({required IconData icon, required String title, required String message}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Color _parseColor(String colorString) {
    if (colorString.isEmpty) return const Color(0xFFFFD700);
    try {
      String hexColor = colorString.replaceAll('#', '');
      if (hexColor.length == 6) {
        hexColor = 'FF$hexColor';
      }
      return Color(int.parse(hexColor, radix: 16));
    } catch (e) {
      return const Color(0xFFFFD700);
    }
  }
}
