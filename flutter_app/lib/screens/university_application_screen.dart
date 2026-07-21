import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/services/university_service.dart';
import 'dart:convert';
import 'package:universal_html/html.dart' as html;
import 'dart:typed_data';

class UniversityApplicationScreen extends StatefulWidget {
  final Map<String, dynamic>? university;
  const UniversityApplicationScreen({super.key, this.university});

  @override
  State<UniversityApplicationScreen> createState() => _UniversityApplicationScreenState();
}

class _UniversityApplicationScreenState extends State<UniversityApplicationScreen> {
  int _currentStep = 1;
  bool _isSubmitting = false;
  final UniversityService _universityService = UniversityService();

  // Colors based on the design
  static const Color _bgLight = Color(0xFFfaf8ff);
  static const Color _primary = Color(0xFF1e3b8a);
  static const Color _textHigh = Color(0xFF1a1b21);
  static const Color _textMid = Color(0xFF444651);
  static const Color _textLow = Color(0xFF757682);
  static const Color _border = Color(0xFFe9e7ef);
  static const Color _surface = Colors.white;
  static const Color _tagBg = Color(0xFFb0eaf1);
  static const Color _tagText = Color(0xFF0c4e55);
  static const Color _infoBg = Color(0xFFeeedf4);
  static const Color _infoText = Color(0xFF1e3b8a);

  // Form Controllers
  final _nameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _nationalityCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _schoolCtrl = TextEditingController();
  final _gpaCtrl = TextEditingController();
  final _satScoreCtrl = TextEditingController();
  final _englishScoreCtrl = TextEditingController(text: '7.5');

  // Dropdown States
  String? _gender;
  String? _gradeLevel;
  String? _gradYear;
  String? _fieldOfStudy;
  String _testType = 'SAT';
  String _englishExam = 'IELTS';
  String _phoneCode = '+1 US';

  List<String> _availableFaculties = ['Computer Science & Engineering', 'Business Administration', 'Biological Sciences', 'Arts & Humanities', 'Social Sciences'];
  String? _selectedFaculty;
  bool _isLoadingFaculties = true;

  // Step 2 State
  String _preferredIntake = 'Fall 2024';
  bool _satEnabled = false;
  bool _englishEnabled = true;

  // Step 3 State
  final Map<String, Map<String, dynamic>> _selectedFiles = {};

  void _pickFile(String documentType) {
    final html.FileUploadInputElement uploadInput = html.FileUploadInputElement();
    uploadInput.accept = '.pdf,.png,.jpg,.jpeg';
    uploadInput.click();

    uploadInput.onChange.listen((e) {
      final files = uploadInput.files;
      if (files != null && files.isNotEmpty) {
        final file = files[0];
        final reader = html.FileReader();

        reader.onLoadEnd.listen((e) {
          if (reader.result != null && mounted) {
            setState(() {
              _selectedFiles[documentType] = {
                'filename': file.name,
                'bytes': reader.result as Uint8List,
              };
            });
          }
        });

        reader.readAsArrayBuffer(file);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    // Pre-fill field of study from program data passed via extra
    if (widget.university != null) {
      final fos = widget.university!['field_of_study'] as String?;
      if (fos != null && fos.isNotEmpty) {
        _fieldOfStudy = fos;
        _selectedFaculty = fos;
      }
      _fetchFaculties(widget.university!['id'] as int? ?? 1);
    } else {
      _fetchFaculties(1);
    }
  }

  Future<void> _fetchFaculties(int universityId) async {
    try {
      final programs = await _universityService.getPrograms(universityId);
      final faculties = programs
          .map((p) => p['field_of_study'] as String?)
          .where((f) => f != null && f.isNotEmpty)
          .map((f) => f!)
          .toSet()
          .toList();
      
      if (mounted) {
        setState(() {
          if (faculties.isNotEmpty) {
            _availableFaculties = faculties;
            if (_selectedFaculty == null || !_availableFaculties.contains(_selectedFaculty)) {
              _selectedFaculty = _availableFaculties.first;
              _fieldOfStudy = _selectedFaculty;
            }
          }
          _isLoadingFaculties = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingFaculties = false);
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dobCtrl.dispose();
    _nationalityCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _schoolCtrl.dispose();
    _gpaCtrl.dispose();
    _satScoreCtrl.dispose();
    _englishScoreCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitApplication() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      // Build internal notes for extra fields that don't fit directly in the schema
      final internalNotes = jsonEncode({
        'name': _nameCtrl.text,
        'dob': _dobCtrl.text,
        'gender': _gender,
        'nationality': _nationalityCtrl.text,
        'email': _emailCtrl.text,
        'phone': _phoneCtrl.text,
        'previous_school': _schoolCtrl.text,
        'grade_level': _gradeLevel,
        'grad_year': _gradYear,
        'field_of_study': _fieldOfStudy,
        'preferred_intake': _preferredIntake,
        'test_type': _testType,
        'sat_enabled': _satEnabled,
        'sat_score': _satEnabled ? _satScoreCtrl.text : null,
        'english_exam': _englishExam,
        'english_enabled': _englishEnabled,
        'english_score': _englishEnabled ? _englishScoreCtrl.text : null,
      });

      // Submit application — resolve program ID dynamically from field of study
      final String fieldOfStudy = _fieldOfStudy ?? 'Computer Science & Engineering';
      final int universityId = widget.university != null ? (widget.university!['id'] as int? ?? 1) : 1;
      final int? programId = await _universityService.getProgramIdByFieldOfStudy(fieldOfStudy, universityId);

      if (programId == null) {
        throw Exception('Could not find a matching program. Please check server data.');
      }

      final appData = {
        'program': programId,
        'status': 'submitted',
        'gpa': _gpaCtrl.text.isNotEmpty ? double.tryParse(_gpaCtrl.text) : null,
        'internal_notes': internalNotes,
      };

      final response = await _universityService.submitApplication(appData);
      final int appId = response['id'];

      for (final docType in _selectedFiles.keys) {
        final fileInfo = _selectedFiles[docType]!;
        await _universityService.uploadDocument(
          appId,
          docType,
          fileInfo['filename'],
          fileInfo['filename'],
          fileInfo['bytes'] as Uint8List,
        );
      }

      if (mounted) {
        showDialog(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('Success'),
            content: const Text('Your application has been successfully submitted!'),
            actions: [
              TextButton(
                onPressed: () {
                  if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); } // close dialog
                  if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); } // go back
                },
                child: const Text('OK'),
              )
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Submission failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          _buildProgressTracker(),
          const Divider(height: 1, color: _border),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _currentStep == 1 
                          ? KeyedSubtree(key: const ValueKey(1), child: _buildStep1Content())
                          : _currentStep == 2 
                              ? KeyedSubtree(key: const ValueKey(2), child: _buildStep2Content())
                              : KeyedSubtree(key: const ValueKey(3), child: _buildStep3Content()),
                    ),
                  ),
                ),
              ),
            ),
          ),
          _buildFooter(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: _bgLight,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: _textHigh),
        onPressed: () {
          if (_currentStep > 1) {
            setState(() => _currentStep--);
          } else {
            if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); }
          }
        },
      ),
      title: const Text(
        'BAROPLUS',
        style: TextStyle(
          color: _primary,
          fontSize: 18,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.0,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: CircleAvatar(
            radius: 16,
            backgroundImage: const NetworkImage('https://lh3.googleusercontent.com/aida-public/AB6AXuAyUP-dSJL5YvTKiD0wpWDctCP-zRL_dN2BTrzI5ERGUXqSvS4IzDZnxQkFcW3_MFv6ZSPAKwkx-PCSRbPHRPhlH2bv7qZJb8a4hlsemYKxF_TI7SxXkmOrxBKzCPdWmKjW2Q7l_QZ1-RSgkHUGnqCGpf4dpR0WRWmBaZxjwEf-dx8RxpGxiIcvooO4BngIuboT1ep2LqwPrPZpSRk3yvlZeE9G_CNCVOKNpg3SYBmwuu5Z6AzPObRfRQ'),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(color: _border, height: 1),
      ),
    );
  }

  Widget _buildProgressTracker() {
    return Container(
      color: _bgLight,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Row(
            children: [
              _buildStepItem(
                number: 1,
                label: 'PERSONAL',
                icon: Icons.check,
                isCompleted: _currentStep > 1,
                isActive: _currentStep == 1,
              ),
              _buildConnector(_currentStep > 1),
              _buildStepItem(
                number: 2,
                label: 'ACADEMIC',
                icon: Icons.check,
                isCompleted: _currentStep > 2,
                isActive: _currentStep == 2,
              ),
              _buildConnector(_currentStep > 2),
              _buildStepItem(
                number: 3,
                label: 'UPLOADS',
                icon: Icons.cloud_upload,
                isCompleted: false,
                isActive: _currentStep == 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepItem({
    required int number,
    required String label,
    required IconData icon,
    required bool isCompleted,
    required bool isActive,
  }) {
    Color bgColor;
    Color iconColor;
    Color textColor;

    if (isCompleted) {
      bgColor = _infoBg; 
      iconColor = _textHigh;
      textColor = _textHigh;
    } else if (isActive) {
      bgColor = _surface;
      iconColor = _primary;
      textColor = _primary;
    } else {
      bgColor = _infoBg;
      iconColor = _textLow;
      textColor = _textLow.withOpacity(0.5);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
            border: isActive ? Border.all(color: _primary, width: 2) : null,
          ),
          child: Center(
            child: Icon(icon, color: iconColor, size: 20),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }

  Widget _buildConnector(bool isCompleted) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12).copyWith(bottom: 24),
        child: Container(
          height: 2,
          color: isCompleted ? _tagBg : _infoBg,
        ),
      ),
    );
  }

  Widget _buildStep1Content() {
    return Column(
      key: const ValueKey(1),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 24),
        _buildPersonalDetailsCard(),
        const SizedBox(height: 24),
        _buildContactInfoCard(),
        const SizedBox(height: 24),
        _buildInfoAlert(),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildStep2Content() {
    return Column(
      key: const ValueKey(2),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(Icons.history_edu, 'Previous Education'),
        const SizedBox(height: 16),
        _buildPreviousEducationCard(),
        const SizedBox(height: 32),
        _buildSectionHeader(Icons.track_changes, 'Intended Major'),
        const SizedBox(height: 16),
        _buildIntendedMajorCard(),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSectionHeader(Icons.analytics_outlined, 'Standardized Tests'),
            const Text(
              'Optional',
              style: TextStyle(color: _textLow, fontStyle: FontStyle.italic, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildStandardizedTestsSection(),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildStep3Content() {
    return Column(
      key: const ValueKey(3),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Required Documents',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textHigh),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFffdad6), // error-container
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                '3 Missing',
                style: TextStyle(color: Color(0xFF93000a), fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildUploadCard('High School Transcript', 'Official scanned copy (PDF only)', Icons.description_outlined, 'transcript'),
        const SizedBox(height: 12),
        _buildUploadCard('Passport or National ID', 'Clear photo of identification page', Icons.badge_outlined, 'id_proof'),
        const SizedBox(height: 12),
        _buildUploadCard('Personal Statement', '500-word essay about your goals', Icons.edit_document, 'personal_statement'),
        const SizedBox(height: 32),
        const Text(
          'Supporting Materials',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textHigh),
        ),
        const SizedBox(height: 16),
        _buildOptionalUploadCard(),
        const SizedBox(height: 32),
        _buildGamificationBanner(),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'University Application',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _textHigh,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _tagBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'FALL 2024',
                  style: TextStyle(
                    color: _tagText,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.save_outlined, size: 18),
          label: const Text('Save'),
          style: OutlinedButton.styleFrom(
            foregroundColor: _textMid,
            side: const BorderSide(color: _border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.person_outline, color: _primary),
              SizedBox(width: 12),
              Text(
                'Personal Details',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _textHigh,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: _border),
          const SizedBox(height: 20),
          _buildTextField(
            label: 'FULL NAME (AS PER PASSPORT)',
            hint: 'e.g. Jordan Alexander Smith',
            controller: _nameCtrl,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: 'DATE OF BIRTH',
                  hint: 'mm/dd/yyyy',
                  trailingIcon: Icons.calendar_today_outlined,
                  controller: _dobCtrl,
                  readOnly: true,
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      _dobCtrl.text = "${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}";
                    }
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildDropdownField(
                  label: 'GENDER',
                  hint: 'Select',
                  items: ['Male', 'Female', 'Other', 'Prefer not to say'],
                  value: _gender,
                  onChanged: (val) => setState(() => _gender = val),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _isLoadingFaculties
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(child: CircularProgressIndicator()),
                )
              : _buildDropdownField(
                  label: 'FACULTY',
                  hint: 'Select Faculty',
                  items: _availableFaculties,
                  value: _selectedFaculty,
                  onChanged: (val) {
                    setState(() {
                      _selectedFaculty = val;
                      _fieldOfStudy = val; // Keep step 2 in sync
                    });
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildContactInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.alternate_email, color: _primary),
              SizedBox(width: 12),
              Text(
                'Contact Information',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _textHigh,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: _border),
          const SizedBox(height: 20),
          _buildTextField(
            label: 'CONTACT EMAIL ADDRESS',
            hint: 'jordan.smith@example.com',
            leadingIcon: Icons.mail_outline,
            controller: _emailCtrl,
          ),
          const SizedBox(height: 16),
          _buildPhoneField(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: _primary),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _textHigh,
          ),
        ),
      ],
    );
  }

  Widget _buildPreviousEducationCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTextField(
            label: 'SCHOOL NAME',
            hint: 'Start typing school name...',
            trailingIcon: Icons.search,
            controller: _schoolCtrl,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildDropdownField(
                  label: 'GRADE LEVEL',
                  hint: 'High School',
                  items: ['High School', 'Undergraduate', 'Masters'],
                  value: _gradeLevel,
                  onChanged: (val) => setState(() => _gradeLevel = val),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildDropdownField(
                  label: 'GRAD YEAR',
                  hint: '2023',
                  items: ['2023', '2024', '2025', '2026', '2027'],
                  value: _gradYear,
                  onChanged: (val) => setState(() => _gradYear = val),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'FINAL GPA / GRADE',
            hint: 'e.g. 3.85',
            controller: _gpaCtrl,
          ),
        ],
      ),
    );
  }

  Widget _buildIntendedMajorCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDropdownField(
            label: 'FIELD OF STUDY',
            hint: 'Computer Science & Engineering',
            items: ['Computer Science & Engineering', 'Business Administration', 'Biological Sciences', 'Arts & Humanities', 'Social Sciences'],
            value: _fieldOfStudy,
            onChanged: (val) => setState(() => _fieldOfStudy = val),
          ),
          const SizedBox(height: 20),
          const Text(
            'PREFERRED INTAKE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: _textLow,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _preferredIntake = 'Fall 2024'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: _preferredIntake == 'Fall 2024' ? _primary : _bgLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _preferredIntake == 'Fall 2024' ? _primary : _bgLight, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Fall 2024',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _preferredIntake == 'Fall 2024' ? Colors.white : _textHigh,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _preferredIntake = 'Spring 2025'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: _preferredIntake == 'Spring 2025' ? _primary : _bgLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _preferredIntake == 'Spring 2025' ? _primary : _bgLight, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Spring 2025',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _preferredIntake == 'Spring 2025' ? Colors.white : _textHigh,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStandardizedTestsSection() {
    return Column(
      children: [
        _buildTestCard(
          icon: Icons.auto_graph,
          iconBg: const Color(0xFFe9ddff),
          iconColor: const Color(0xFF5516be),
          title: 'SAT / ACT',
          isEnabled: _satEnabled,
          onToggle: (v) => setState(() => _satEnabled = v),
          fields: _satEnabled ? Row(
            children: [
              Expanded(child: _buildSimpleDropdown('TEST TYPE', ['SAT', 'ACT'], _testType, (val) => setState(() => _testType = val!))),
              const SizedBox(width: 12),
              Expanded(child: _buildSimpleField('TOTAL SCORE', 'Score', controller: _satScoreCtrl)),
            ],
          ) : null,
        ),
        const SizedBox(height: 16),
        _buildTestCard(
          icon: Icons.language,
          iconBg: const Color(0xFFb0eaf1),
          iconColor: const Color(0xFF0c4e55),
          title: 'English Proficiency',
          isEnabled: _englishEnabled,
          onToggle: (v) => setState(() => _englishEnabled = v),
          fields: _englishEnabled ? Row(
            children: [
              Expanded(child: _buildSimpleDropdown('EXAM', ['IELTS', 'TOEFL', 'Duolingo'], _englishExam, (val) => setState(() => _englishExam = val!))),
              const SizedBox(width: 12),
              Expanded(child: _buildSimpleField('SCORE', '7.5', controller: _englishScoreCtrl)),
            ],
          ) : null,
        ),
      ],
    );
  }

  Widget _buildTestCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required bool isEnabled,
    required ValueChanged<bool> onToggle,
    Widget? fields,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: iconColor, size: 20),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: _textHigh,
                    ),
                  ),
                ],
              ),
              Switch(
                value: isEnabled,
                onChanged: onToggle,
                activeColor: Colors.white,
                activeTrackColor: _primary,
                inactiveThumbColor: _textMid,
                inactiveTrackColor: _infoBg,
              ),
            ],
          ),
          if (fields != null) ...[
            const SizedBox(height: 16),
            fields,
          ],
        ],
      ),
    );
  }

  Widget _buildSimpleDropdown(String label, List<String> items, String value, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: _textLow,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            filled: true,
            fillColor: _bgLight,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
          icon: const Icon(Icons.keyboard_arrow_down, color: _textLow, size: 18),
          isExpanded: true,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item, style: const TextStyle(color: _textHigh, fontWeight: FontWeight.w500)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildSimpleField(String label, String hint, {TextEditingController? controller}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: _textLow,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: _textLow.withOpacity(0.5)),
            filled: true,
            fillColor: _bgLight,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadCard(String title, String subtitle, IconData icon, String documentType) {
    final fileInfo = _selectedFiles[documentType];
    final isUploaded = fileInfo != null;

    return GestureDetector(
      onTap: () => _pickFile(documentType),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isUploaded ? Colors.green : _border, width: isUploaded ? 2 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isUploaded ? Colors.green.withOpacity(0.1) : _infoBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(isUploaded ? Icons.check : icon, color: isUploaded ? Colors.green : _primary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: _textHigh)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: _textLow)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.circle, color: isUploaded ? Colors.green : const Color(0xFFba1a1a), size: 8),
                      const SizedBox(width: 4),
                      Text(isUploaded ? fileInfo['filename'] : 'Not Uploaded', 
                        style: TextStyle(
                          color: isUploaded ? Colors.green : const Color(0xFFba1a1a), 
                          fontSize: 10, 
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(isUploaded ? Icons.check_circle : Icons.upload_outlined, color: isUploaded ? Colors.green : _textLow),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionalUploadCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: _bgLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
              ],
            ),
            child: const Icon(Icons.add, color: _primary),
          ),
          const SizedBox(height: 12),
          const Text('Add Optional Documents', style: TextStyle(fontWeight: FontWeight.bold, color: _primary)),
          const SizedBox(height: 4),
          const Text(
            'Certificates, recommendation letters, or extracurricular portfolios.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: _textLow),
          ),
        ],
      ),
    );
  }

  Widget _buildGamificationBanner() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1e3b8a), // primaryContainer
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1e3b8a).withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.auto_awesome, color: Color(0xFFb5c4ff), size: 16),
              SizedBox(width: 8),
              Text('BOOST YOUR CHANCES', style: TextStyle(color: Color(0xFFb5c4ff), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Complete Uploads for 500 XP',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Students with complete profiles are 3x more likely to be accepted.',
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 8,
              color: Colors.white.withOpacity(0.2),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 0.66,
                child: Container(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PHONE NUMBER',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: _textLow,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              decoration: BoxDecoration(
                color: _bgLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _phoneCode,
                  icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: _textLow),
                  style: const TextStyle(fontWeight: FontWeight.w600, color: _textHigh, fontSize: 14),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _phoneCode = newValue;
                      });
                    }
                  },
                  items: <String>['+1 US', '+44 UK', '+252 SO', '+254 KE', '+971 AE']
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _phoneCtrl,
                decoration: InputDecoration(
                  hintText: '000 000 0000',
                  hintStyle: TextStyle(color: _textLow.withOpacity(0.5)),
                  prefixIcon: const Icon(Icons.phone_outlined, color: _textLow),
                  filled: true,
                  fillColor: _bgLight,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: _border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: _border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: _primary, width: 2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    IconData? trailingIcon,
    IconData? leadingIcon,
    TextEditingController? controller,
    VoidCallback? onTap,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: _textLow,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          onTap: onTap,
          readOnly: readOnly,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: _textLow.withOpacity(0.5)),
            suffixIcon: trailingIcon != null
                ? (onTap != null
                    ? IconButton(
                        icon: Icon(trailingIcon, color: _textLow),
                        onPressed: onTap,
                      )
                    : Icon(trailingIcon, color: _textLow))
                : null,
            prefixIcon: leadingIcon != null ? Icon(leadingIcon, color: _textLow) : null,
            filled: true,
            fillColor: _bgLight,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: _border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: _border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: _primary, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String hint,
    required List<String> items,
    required String? value,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: _textLow,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          hint: Text(hint, style: TextStyle(color: _textHigh.withOpacity(0.5), fontWeight: FontWeight.w500)),
          decoration: InputDecoration(
            filled: true,
            fillColor: _bgLight,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: _border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: _border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: _primary, width: 2),
            ),
          ),
          icon: const Icon(Icons.keyboard_arrow_down, color: _textLow),
          isExpanded: true,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item, style: const TextStyle(color: _textHigh)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildInfoAlert() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _infoBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(Icons.info_outline, color: _infoText),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Ensure your name matches your passport exactly to avoid delays in visa processing later in the application cycle.',
              style: TextStyle(
                color: _infoText,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        border: const Border(top: BorderSide(color: _border)),
      ),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : () {
                      if (_currentStep < 3) {
                        setState(() => _currentStep++);
                      } else {
                        _submitApplication();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      disabledBackgroundColor: _primary.withOpacity(0.5),
                      foregroundColor: Colors.white,
                      disabledForegroundColor: Colors.white.withOpacity(0.8),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSubmitting 
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _currentStep == 1 
                              ? 'Continue to Step 2' 
                              : _currentStep == 2 
                                  ? 'Continue to Step 3' 
                                  : 'Final Review & Submit',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(_currentStep == 3 ? Icons.send : Icons.arrow_forward, size: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _currentStep == 1 
                      ? 'STEP 1 OF 3 • PERSONAL INFORMATION'
                      : _currentStep == 2 
                          ? 'STEP 2 OF 3 • HIGH PERFORMANCE ENROLLMENT'
                          : 'STEP 3 OF 3 • DOCUMENT UPLOADS',
                  style: TextStyle(
                    color: _textLow.withOpacity(0.7),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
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
