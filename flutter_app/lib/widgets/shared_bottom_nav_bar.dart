import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Tailwind Colors for Navbar
const Color _primary = Color(0xFF00246f);
const Color _primaryContainer = Color(0xFF1e3b8a);
const Color _surface = Color(0xFFfaf8ff);
const Color _outline = Color(0xFF757682);
const Color _outlineVariant = Color(0xFFc5c6d3);
const Color _background = Color(0xFFfaf8ff);

class SharedBottomNavBar extends StatelessWidget {
  final int currentIndex;

  const SharedBottomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _surface.withOpacity(0.9),
        border: Border(top: BorderSide(color: _outlineVariant.withOpacity(0.3))),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildNavItem(context, 0, Icons.home_outlined, Icons.home, 'Home', '/dashboard'),
              _buildNavItem(context, 1, Icons.menu_book_outlined, Icons.menu_book, 'Revision', '/learn'),
              _buildCenterFab(context, 2, Icons.quiz_outlined, Icons.quiz, 'Mocks', '/exam'),
              _buildNavItem(context, 3, Icons.psychology_outlined, Icons.psychology, 'AI Career', '/career_guidance'),
              _buildNavItem(context, 4, Icons.person_outline, Icons.person, 'Profile', '/profile'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index, IconData outlineIcon, IconData solidIcon, String label, String? route) {
    final isActive = currentIndex == index;
    return GestureDetector(
      onTap: () {
        if (!isActive && route != null) {
          context.go(route);
        }
      },
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isActive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _primaryContainer.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(solidIcon, color: _primary),
            )
          else
            Icon(outlineIcon, color: _outline),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? _primary : _outline,
              fontSize: 10,
              fontFamily: 'Lexend',
              letterSpacing: 0.1,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCenterFab(BuildContext context, int index, IconData outlineIcon, IconData solidIcon, String label, String? route) {
    final isActive = currentIndex == index;
    return GestureDetector(
      onTap: () {
        if (!isActive && route != null) {
          context.go(route);
        }
      },
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            transform: Matrix4.translationValues(0, -16, 0),
            decoration: BoxDecoration(
              color: _primary,
              shape: BoxShape.circle,
              border: Border.all(color: _background, width: 4),
              boxShadow: [
                BoxShadow(
                  color: _primary.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: Icon(Icons.quiz, color: Colors.white, size: 24),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -8),
            child: Text(
              label,
              style: TextStyle(
                color: isActive ? _primary : _outline,
                fontSize: 10,
                fontFamily: 'Lexend',
                letterSpacing: 0.1,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
