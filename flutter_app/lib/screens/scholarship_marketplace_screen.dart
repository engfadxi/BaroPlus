import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/scholarship_marketplace.dart';

class ScholarshipMarketplaceScreen extends StatelessWidget {
  const ScholarshipMarketplaceScreen({super.key});

  static const Color _surface = Color(0xFFfaf8ff);
  static const Color _primary = Color(0xFF00246f);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      appBar: AppBar(
        backgroundColor: _surface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _primary),
          onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
        ),
        title: const Text(
          'Scholarships',
          style: TextStyle(
            color: _primary,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            fontFamily: 'Lexend',
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: _primary),
            onPressed: () {},
          ),
        ],
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          children: [
            ScholarshipMarketplace(),
            SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}
