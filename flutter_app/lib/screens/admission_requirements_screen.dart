import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/services/university_service.dart';

const Color _arPrimary = Color(0xFF00246f);
const Color _arPrimaryContainer = Color(0xFF1e3b8a);
const Color _arSecondary = Color(0xFF316b71);
const Color _arSecondaryContainer = Color(0xFFb0eaf1);
const Color _arSurfaceBright = Color(0xFFfaf8ff);
const Color _arSurfaceContainer = Color(0xFFeeedf4);
const Color _arOnSurface = Color(0xFF1a1b21);
const Color _arOnSurfaceVariant = Color(0xFF444651);
const Color _arOutlineVariant = Color(0xFFc5c6d3);

class AdmissionRequirementsScreen extends StatefulWidget {
  final int programId;
  const AdmissionRequirementsScreen({super.key, required this.programId});

  @override
  State<AdmissionRequirementsScreen> createState() => _AdmissionRequirementsScreenState();
}

class _AdmissionRequirementsScreenState extends State<AdmissionRequirementsScreen> {
  int _currentTab = 0;
  final UniversityService _service = UniversityService();
  late Future<Map<String, dynamic>> _programFuture;

  @override
  void initState() {
    super.initState();
    _programFuture = _service.getProgramDetails(widget.programId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arSurfaceBright,
      appBar: AppBar(
        backgroundColor: _arSurfaceBright,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _arPrimary),
          onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.school, color: _arPrimary),
            SizedBox(width: 8),
            Text(
              'BaroPlus',
              style: TextStyle(
                color: _arPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'Lexend',
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _programFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _arPrimary));
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(child: Text('Failed to load: ${snapshot.error}', style: const TextStyle(color: _arOnSurfaceVariant)));
          }

          final program = snapshot.data!;
          final List requirements = program['requirements'] ?? [];
          final proficiencyReqs = requirements.where((r) => r['requirement_type'] == 'test_score').toList();
          final academicReqs = requirements.where((r) => r['requirement_type'] == 'subject_score' || r['requirement_type'] == 'overall_score').toList();
          final generalReqs = requirements.where((r) => r['requirement_type'] == 'document' || r['requirement_type'] == 'other').toList();

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildHeroSection(),
              const SizedBox(height: 24),
              _buildProgressBento(),
              const SizedBox(height: 32),
              _buildTabs(),
              const SizedBox(height: 16),
              if (_currentTab == 0) _buildGeneralTab(generalReqs),
              if (_currentTab == 1) _buildAcademicTab(academicReqs, program),
              if (_currentTab == 2) _buildProficiencyTab(proficiencyReqs),
              const SizedBox(height: 32),
              _buildHelpCard(),
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeroSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'ACADEMIC PORTAL',
          style: TextStyle(color: _arSecondary, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.0),
        ),
        SizedBox(height: 8),
        Text(
          'Admission Requirements',
          style: TextStyle(color: _arPrimary, fontSize: 24, fontWeight: FontWeight.w900, fontFamily: 'Lexend'),
        ),
        SizedBox(height: 8),
        Text(
          'Review and complete the following criteria to qualify.',
          style: TextStyle(color: _arOnSurfaceVariant, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildProgressBento() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _arPrimaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('OVERALL PROGRESS', style: TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('65%', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: 0.65,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _arSurfaceContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _arOutlineVariant.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('DEADLINE', style: TextStyle(color: _arOnSurfaceVariant, fontSize: 10, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('Oct 12', style: TextStyle(color: _arOnSurface, fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 16),
                Text('14 Days Left', style: TextStyle(color: Color(0xFFba1a1a), fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return Container(
      decoration: BoxDecoration(
        color: _arSurfaceContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          _buildTabButton(0, 'General'),
          _buildTabButton(1, 'Academic'),
          _buildTabButton(2, 'Proficiency'),
        ],
      ),
    );
  }

  Widget _buildTabButton(int index, String label) {
    final isActive = _currentTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? _arSecondaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? _arPrimary : _arOnSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGeneralTab(List requirements) {
    if (requirements.isEmpty) {
      return Column(
        children: [
          _buildRequirementCard('Digital Application Form', 'Completion of the online portal application.', true),
          _buildRequirementCard('Application Fee', 'Non-refundable processing fee of \$75.00.', false),
        ],
      );
    }
    return Column(
      children: requirements.map((req) => _buildRequirementCard('Requirement', req['requirement_text'] ?? 'Required step', false)).toList(),
    );
  }

  Widget _buildAcademicTab(List requirements, Map<String, dynamic> program) {
    return Column(
      children: [
        _buildRequirementCard('Official Transcripts', 'Certified copies of all records.', false),
        _buildRequirementCard('Statement of Purpose', '500-word essay detailing goals.', true),
      ],
    );
  }

  Widget _buildProficiencyTab(List requirements) {
    if (requirements.isEmpty) {
      return Column(
        children: [
          _buildTestScoreCard('IELTS Academic', '7.0', 0.85),
          _buildTestScoreCard('TOEFL iBT', '100', 0.0),
        ],
      );
    }
    return Column(
      children: requirements.map((req) {
        return _buildTestScoreCard(req['test_name']?.toString() ?? 'Test', req['test_minimum']?.toString() ?? 'Req', 0.0);
      }).toList(),
    );
  }

  Widget _buildRequirementCard(String title, String subtitle, bool isCompleted) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isCompleted ? _arSecondaryContainer : _arOutlineVariant.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(isCompleted ? Icons.check_circle : Icons.radio_button_unchecked, color: isCompleted ? _arPrimary : _arOutlineVariant),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: _arOnSurface, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: _arOnSurfaceVariant, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestScoreCard(String name, String min, double progress) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _arOutlineVariant.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: const TextStyle(color: _arOnSurface, fontSize: 14, fontWeight: FontWeight.bold)),
              Text('Min $min', style: const TextStyle(color: _arPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: _arSurfaceContainer,
            valueColor: const AlwaysStoppedAnimation<Color>(_arPrimary),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _arPrimary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Need Assistance?', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Our admissions officers are available for live chat support.', style: TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: _arPrimary,
            ),
            child: const Text('START LIVE CHAT'),
          ),
        ],
      ),
    );
  }
}
