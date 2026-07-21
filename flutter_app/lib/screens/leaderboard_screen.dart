import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/models/leaderboard_model.dart';
import '../core/providers/auth_provider.dart';

final leaderboardFutureProvider =
    FutureProvider.autoDispose<LeaderboardResponse>((ref) async {
  final authService = ref.read(authServiceProvider);
  return await authService.getLeaderboard();
});

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(leaderboardFutureProvider);
    final currentUser = ref.watch(authProvider).user;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
        ),
        title: const Text(
          'Leaderboard',
          style: TextStyle(
              color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Header & Scope Selector
          Container(
            padding: const EdgeInsets.only(bottom: 24, left: 16, right: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF1E3A8A),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Column(
              children: [
                // Removed _buildScopeToggle for Global Leaderboard
                const SizedBox(height: 24),
                // Show podium only when data is fully loaded and has at least 3 entries
                asyncData.when(
                  data: (res) {
                    if (res.leaderboard.length >= 3) {
                      return _buildPodium(res.leaderboard.take(3).toList());
                    } else if (res.leaderboard.isNotEmpty) {
                      return const SizedBox(
                          height: 140,
                          child: Center(
                              child: Text('Not enough participants yet',
                                  style: TextStyle(color: Colors.white70))));
                    }
                    return const SizedBox.shrink();
                  },
                  loading: () => const SizedBox(
                    height: 140,
                    child: Center(
                        child: CircularProgressIndicator(color: Colors.white)),
                  ),
                  error: (_, __) => const SizedBox(height: 140),
                ),
              ],
            ),
          ),

          // List Body
          Expanded(
            child: asyncData.when(
              data: (res) {
                if (res.leaderboard.isEmpty) {
                  return _buildEmptyState();
                }
                // Skip the top 3 (already in podium) if there are 3+
                final listStart = res.leaderboard.length >= 3 ? 3 : 0;
                final listData = res.leaderboard.skip(listStart).toList();

                return ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  itemCount: listData.length,
                  itemBuilder: (context, index) {
                    final entry = listData[index];
                    final isMe = currentUser != null &&
                        entry.userId == currentUser.id;
                    return _buildListItem(entry, isMe);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    Text('Failed to load leaderboard\n$err',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.refresh(leaderboardFutureProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildPodium(List<LeaderboardEntry> top3) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _buildPodiumItem(top3[1], 2, 100, const Color(0xFF94A3B8)), // Silver
        const SizedBox(width: 8),
        _buildPodiumItem(top3[0], 1, 130, const Color(0xFFFBBF24)), // Gold
        const SizedBox(width: 8),
        _buildPodiumItem(top3[2], 3, 90, const Color(0xFFB45309)), // Bronze
      ],
    );
  }

  Widget _buildPodiumItem(
      LeaderboardEntry entry, int rank, double height, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Avatar
        Stack(
          clipBehavior: Clip.none,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 25,
                backgroundColor: color.withValues(alpha: 0.2),
                child: Text(entry.initials,
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
              ),
            ),
            Positioned(
              bottom: -6,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Center(
                    child: Text(rank.toString(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ),
                ),
              ),
            )
          ],
        ),
        const SizedBox(height: 12),
        // Name
        SizedBox(
          width: 80,
          child: Text(
            entry.name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
        Text(
          '${entry.score.toInt()} XP',
          style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8), fontSize: 11),
        ),
        const SizedBox(height: 8),
        // Podium Bar
        Container(
          width: 70,
          height: height,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            border: Border(
                top: BorderSide(color: color, width: 3),
                left: BorderSide(color: color.withValues(alpha: 0.5), width: 1),
                right:
                    BorderSide(color: color.withValues(alpha: 0.5), width: 1)),
          ),
        ),
      ],
    );
  }

  Widget _buildListItem(LeaderboardEntry entry, bool isMe) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isMe ? const Color(0xFFE0F2FE) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isMe ? const Color(0xFF3B82F6) : const Color(0xFFF3F4F6),
            width: isMe ? 2 : 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 30,
              child: Text(
                '#${entry.rank}',
                style: TextStyle(
                  color: isMe ? const Color(0xFF3B82F6) : const Color(0xFF6B7280),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFF3F4F6),
              child: Text(entry.initials,
                  style: const TextStyle(
                      color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        title: Text(
          entry.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF111827),
            fontSize: 15,
          ),
        ),
        subtitle: entry.school != null && entry.school!.isNotEmpty
            ? Text(entry.school!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12))
            : null,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${entry.score.toInt()}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A),
                fontSize: 16,
              ),
            ),
            const Text('XP',
                style: TextStyle(color: Color(0xFF6B7280), fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.emoji_events_outlined,
              size: 64, color: Color(0xFFD1D5DB)),
          SizedBox(height: 16),
          Text(
            'No rank data available yet',
            style: TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 16,
                fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
