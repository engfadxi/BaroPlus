import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CustomExploreNavBar extends StatelessWidget {
  final int currentIndex;

  const CustomExploreNavBar({super.key, required this.currentIndex});

  static const Color _primaryContainer = Color(0xFF1e3b8a);
  static const Color _primaryFixed = Color(0xFFdce1ff);
  static const Color _onSurfaceVariant = Color(0xFF444651);
  static const Color _surface = Color(0xFFfaf8ff);
  static const Color _outlineVariant = Color(0xFFc5c6d3);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: _surface.withOpacity(0.95),
        border: Border(
          top: BorderSide(color: _outlineVariant.withOpacity(0.2)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildNavItem(
            context,
            icon: Icons.explore,
            label: 'Explore',
            index: 0,
            route: '/discover-universities',
          ),
          _buildNavItem(
            context,
            icon: Icons.analytics_outlined,
            label: 'Matches',
            index: 1,
            route: '/top-matches',
          ),
          _buildNavItem(
            context,
            icon: Icons.bookmark_border,
            label: 'Saved',
            index: 2,
            route: '/saved-universities',
          ),
          _buildNavItem(
            context,
            icon: Icons.person_outline,
            label: 'Profile',
            index: 3,
            route: '/profile',
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int index,
    required String route,
  }) {
    final isSelected = currentIndex == index;

    return GestureDetector(
      onTap: () {
        if (!isSelected && route.isNotEmpty) {
          context.go(route);
        }
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          width: 80,
          height: isSelected ? 80 : 64,
          margin: EdgeInsets.only(bottom: isSelected ? 0 : 8),
          decoration: isSelected
              ? const BoxDecoration(
                  color: _primaryContainer,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                )
              : const BoxDecoration(
                  color: Colors.transparent,
                ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isSelected)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: _primaryFixed,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: _primaryContainer,
                    size: 20,
                  ),
                )
              else
                Icon(
                  icon,
                  color: _onSurfaceVariant,
                  size: 24,
                ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? _primaryFixed : _onSurfaceVariant,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  fontFamily: 'Lexend',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
