import 'dart:async';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import '../core/config/app_config.dart';
import '../core/services/api_client.dart';
import '../features/exams/models/exam_models.dart';
import 'exam_result_screen.dart';
import 'widgets/calculator_sheet.dart';

// ─── Exam Session Screen ─────────────────────────────────────────────────────

class ExamSessionScreen extends StatefulWidget {
  final Exam exam;
  const ExamSessionScreen({super.key, required this.exam});

  @override
  State<ExamSessionScreen> createState() => _ExamSessionScreenState();
}

class _ExamSessionScreenState extends State<ExamSessionScreen> {
  final Dio _dio = ApiClient.instance.dio;

  List<Map<String, dynamic>> _questions = [];
  bool _isLoading = true;
  String? _loadError;

  int _currentIndex = 0;
  final Map<int, int> _userAnswers = {};

  late int _totalSeconds;
  int _elapsedSeconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _totalSeconds = (widget.exam.durationMinutes) * 60;
    if (_totalSeconds <= 0) _totalSeconds = 3600;
    _loadQuestions();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_elapsedSeconds < _totalSeconds) {
          _elapsedSeconds++;
        } else {
          _finishExam();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    try {
      final response = await _dio.get(
        '${AppConfig.baseUrl}/exams/past-exams/${widget.exam.id}/questions/',
      );

      List<dynamic> rawList = [];
      final data = response.data;
      if (data is List) {
        rawList = data;
      } else if (data is Map && data.containsKey('results')) {
        rawList = data['results'] is List ? data['results'] : [];
      }

      if (mounted) {
        setState(() {
          if (rawList.isNotEmpty) {
            _questions = rawList
                .where((q) => q is Map && q.isNotEmpty)
                .map((q) => Map<String, dynamic>.from(q as Map))
                .toList();
          }
          // Fallback to sample questions if backend has none
          if (_questions.isEmpty) {
            _questions = _getSampleQuestions();
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _questions = _getSampleQuestions();
          _isLoading = false;
        });
      }
    }
  }

  /// Sample questions used when the backend returns no questions for this exam
  List<Map<String, dynamic>> _getSampleQuestions() => [
    {
      'id': -1,
      'text': 'A train travels at a speed of 75 km/h. How many kilometers will it travel in 2 hours and 40 minutes?',
      'difficulty': 'medium',
      'choices': [
        {'id': -1, 'text': '180 km', 'is_correct': false},
        {'id': -2, 'text': '200 km', 'is_correct': false},
        {'id': -3, 'text': '210 km', 'is_correct': true},
        {'id': -4, 'text': '225 km', 'is_correct': false},
      ],
    },
    {
      'id': -2,
      'text': 'If x + y = 10 and x - y = 4, what is the value of x × y?',
      'difficulty': 'medium',
      'choices': [
        {'id': -5, 'text': '21', 'is_correct': true},
        {'id': -6, 'text': '24', 'is_correct': false},
        {'id': -7, 'text': '16', 'is_correct': false},
        {'id': -8, 'text': '25', 'is_correct': false},
      ],
    },
    {
      'id': -3,
      'text': 'What is the value of sin(90°)?',
      'difficulty': 'easy',
      'choices': [
        {'id': -9,  'text': '0',    'is_correct': false},
        {'id': -10, 'text': '1',    'is_correct': true},
        {'id': -11, 'text': '−1',   'is_correct': false},
        {'id': -12, 'text': '0.5',  'is_correct': false},
      ],
    },
  ];

  String get _timerDisplay {
    final remaining = _totalSeconds - _elapsedSeconds;
    if (remaining <= 0) return '00:00 remaining';
    final m = (remaining ~/ 60).toString().padLeft(2, '0');
    final s = (remaining % 60).toString().padLeft(2, '0');
    return '$m:$s remaining';
  }

  void _selectAnswer(int idx) => setState(() => _userAnswers[_currentIndex] = idx);

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) setState(() => _currentIndex++);
  }

  void _prevQuestion() {
    if (_currentIndex > 0) setState(() => _currentIndex--);
  }

  /// Build the answers payload for submission:
  /// [{question_id, choice_id}] — uses actual DB IDs from the loaded questions
  List<Map<String, dynamic>> _buildAnswersPayload() {
    final List<Map<String, dynamic>> payload = [];
    for (int i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      final qId = q['id'];
      final sel = _userAnswers[i];
      final choicesRaw = q['choices'];
      final choices = choicesRaw is List ? choicesRaw : [];

      int? choiceId;
      if (sel != null && sel < choices.length) {
        final c = choices[sel];
        if (c is Map) choiceId = c['id'] as int?;
      }

      payload.add({
        'question_id': qId,
        'choice_id': choiceId,
      });
    }
    return payload;
  }

  /// Grade locally (used as fallback / for sample questions with negative IDs)
  Map<String, dynamic> _gradeLocally() {
    int correct = 0;
    final List<Map<String, dynamic>> graded = [];
    for (int i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      final choicesRaw = q['choices'];
      final choices = choicesRaw is List ? choicesRaw : [];
      final sel = _userAnswers[i];
      bool isCorrect = false;
      String correctText = '';
      int? correctChoiceId;

      if (sel != null && sel < choices.length) {
        final c = choices[sel];
        isCorrect = c is Map && c['is_correct'] == true;
      }
      for (final c in choices) {
        if (c is Map && c['is_correct'] == true) {
          correctText = c['text']?.toString() ?? '';
          correctChoiceId = c['id'] as int?;
          break;
        }
      }
      if (isCorrect) correct++;
      graded.add({
        'question_id': q['id'],
        'choice_id': sel != null && sel < choices.length
            ? (choices[sel] is Map ? choices[sel]['id'] : null)
            : null,
        'is_correct': isCorrect,
        'correct_choice_id': correctChoiceId,
        'correct_choice_text': correctText,
        'explanation': q['explanation'] ?? '',
      });
    }
    final score = _questions.isNotEmpty ? correct / _questions.length * 100.0 : 0.0;
    return {
      'score': score,
      'correct': correct,
      'total': _questions.length,
      'passed': score >= widget.exam.passPercentage,
      'answers': graded,
    };
  }

  Future<void> _finishExam() async {
    _timer?.cancel();

    // If these are sample questions (negative IDs), grade locally
    final usingSamples = _questions.isNotEmpty && (_questions.first['id'] as int? ?? 0) < 0;

    Map<String, dynamic> result;

    if (usingSamples) {
      result = _gradeLocally();
    } else {
      // Show loading while submitting
      setState(() => _isLoading = true);
      try {
        final payload = _buildAnswersPayload();
        final response = await _dio.post(
          '${AppConfig.baseUrl}/exams/past-exams/${widget.exam.id}/submit/',
          data: {
            'answers': payload,
            'elapsed_seconds': _elapsedSeconds,
          },
        );
        result = Map<String, dynamic>.from(response.data as Map);
      } catch (e) {
        // Fallback: grade locally if submission fails
        result = _gradeLocally();
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }

    if (!mounted) return;

    // Attach question text to each graded answer for the result screen
    final gradedAnswers = (result['answers'] as List? ?? []).asMap().entries.map((e) {
      final idx = e.key;
      final ans = Map<String, dynamic>.from(e.value as Map);
      if (idx < _questions.length) {
        ans['question_text'] = _questions[idx]['text'] ?? '';
      }
      return ans;
    }).toList();

    context.go('/exam-result', extra: {
      'exam': widget.exam,
      'score': (result['score'] as num?)?.toDouble() ?? 0.0,
      'correct': result['correct'] as int? ?? 0,
      'total': result['total'] as int? ?? _questions.length,
      'elapsed_seconds': result['elapsed_seconds'] as int? ?? _elapsedSeconds,
      'answers': gradedAnswers,
      'questions': _questions,
    });
  }

  // ─── UI Helpers ────────────────────────────────────────────────────────

  Widget _buildSafeButton({
    required String text,
    required VoidCallback? onTap,
    bool isPrimary = true,
    IconData? iconLeft,
    IconData? iconRight,
  }) {
    final bool disabled = onTap == null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: disabled ? const Color(0xFFF3F4F6) : (isPrimary ? const Color(0xFF00205B) : Colors.white),
          border: isPrimary ? null : Border.all(color: const Color(0xFFD1D5DB)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (iconLeft != null) ...[
              Icon(iconLeft, color: disabled ? const Color(0xFF9CA3AF) : (isPrimary ? Colors.white : const Color(0xFF111827)), size: 18),
              const SizedBox(width: 8),
            ],
            Text(
              text,
              style: TextStyle(
                color: disabled ? const Color(0xFF9CA3AF) : (isPrimary ? Colors.white : const Color(0xFF111827)),
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            if (iconRight != null) ...[
              const SizedBox(width: 8),
              Icon(iconRight, color: disabled ? const Color(0xFF9CA3AF) : (isPrimary ? Colors.white : const Color(0xFF111827)), size: 18),
            ],
          ],
        ),
      ),
    );
  }

  Widget _iconBtn(IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(child: Icon(icon, color: const Color(0xFF374151), size: 22)),
      ),
    );
  }

  Widget _buildChoiceTile(int idx, Map<dynamic, dynamic> choice) {
    final isSelected = _userAnswers[_currentIndex] == idx;
    final label = String.fromCharCode(65 + idx);

    return GestureDetector(
      onTap: () => _selectAnswer(idx),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE0E7FF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF00205B) : const Color(0xFFE5E7EB),
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF00205B) : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(color: isSelected ? const Color(0xFF00205B) : const Color(0xFFD1D5DB)),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF4B5563),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                choice['text']?.toString() ?? 'Option',
                style: TextStyle(
                  color: const Color(0xFF111827),
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Build Method ────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8F9FC),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF00205B))),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FC),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No questions available.', style: TextStyle(fontSize: 18, color: Color(0xFF111827))),
              const SizedBox(height: 20),
              _buildSafeButton(text: 'Go Back', onTap: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); }),
            ],
          ),
        ),
      );
    }

    if (_currentIndex >= _questions.length) {
      _currentIndex = 0;
    }

    final question = _questions[_currentIndex];
    final choicesRaw = question['choices'];
    final choices = choicesRaw is List ? choicesRaw : [];

    final progress = _questions.isNotEmpty ? (_currentIndex + 1) / _questions.length : 0.0;
    final difficulty = (question['difficulty']?.toString() ?? 'General').toUpperCase();
    final subject = (widget.exam.subjectName.isNotEmpty ? widget.exam.subjectName : 'Exam').toUpperCase();
    final subjectLower = subject.toLowerCase();
    final bool showCalculator = subjectLower.contains('math') || subjectLower.contains('physics') || subjectLower.contains('chemistry');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Bar ──
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: const Color(0xFFF8F9FC),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {}, // Optional menu or grid
                    child: const Icon(Icons.grid_view_rounded, color: Color(0xFF00205B), size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'QUESTION ${_currentIndex + 1} OF ${_questions.length}',
                          style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'BaroPlus',
                          style: TextStyle(color: Color(0xFF00205B), fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  // Timer Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0E7FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time, color: Color(0xFF00205B), size: 16),
                        const SizedBox(width: 6),
                        Text(
                          _timerDisplay,
                          style: const TextStyle(color: Color(0xFF00205B), fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Progress Bar Line
            Container(
              height: 2,
              width: double.infinity,
              color: const Color(0xFFE5E7EB),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progress,
                child: Container(
                  color: const Color(0xFF00205B),
                ),
              ),
            ),

            // ── Scrollable Body ──
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category & Tags Row
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0F2FE),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '${question['year'] ?? 'Recent'} National Exam',
                            style: const TextStyle(color: Color(0xFF0369A1), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF224293),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            (question['subject_name']?.toString() ?? subject).toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5E7EB),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            (question['difficulty']?.toString() ?? difficulty).toUpperCase(),
                            style: const TextStyle(color: Color(0xFF4B5563), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1),
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: _showQuitDialog,
                          child: const Icon(Icons.exit_to_app_rounded, color: Color(0xFF9CA3AF), size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Question Text
                    Text(
                      question['text']?.toString() ?? 'No Question Text',
                      style: const TextStyle(
                        color: Color(0xFF111827),
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Choices
                    ...choices.asMap().entries.map((e) {
                      final val = e.value;
                      final mapVal = val is Map ? val : {};
                      return _buildChoiceTile(e.key, mapVal);
                    }),
                    
                    const SizedBox(height: 40),
                    Center(
                      child: GestureDetector(
                        onTap: _showQuitDialog,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.exit_to_app_rounded, color: Color(0xFF9CA3AF), size: 16),
                            SizedBox(width: 8),
                            Text(
                              'SAVE & EXIT EXAM',
                              style: TextStyle(
                                color: Color(0xFF9CA3AF),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Bottom Navigation Bar ──
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FC),
                border: Border(top: BorderSide(color: const Color(0xFFE5E7EB).withValues(alpha: 0.8))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left Tools
                  Row(
                    children: [
                      _iconBtn(Icons.bookmark_border_rounded),
                      if (showCalculator) ...[
                        const SizedBox(width: 12),
                        _iconBtn(
                          Icons.calculate_outlined,
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => const CalculatorSheet(),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                  // Navigation Buttons
                  Row(
                    children: [
                      GestureDetector(
                        onTap: _currentIndex > 0 ? _prevQuestion : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFD1D5DB)),
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.arrow_back, color: Color(0xFF4B5563), size: 18),
                              SizedBox(width: 8),
                              Text('Previous', style: TextStyle(color: Color(0xFF4B5563), fontSize: 15, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: _currentIndex == _questions.length - 1 ? _finishExam : _nextQuestion,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00205B),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Text(
                                _currentIndex == _questions.length - 1 ? 'Submit' : 'Next',
                                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                              ),
                              if (_currentIndex != _questions.length - 1) ...[
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuitDialog() {
    final answered = _userAnswers.length;
    final unanswered = _questions.length - answered;

    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Header ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDC2626).withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        color: Color(0xFFDC2626),
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Quit Exam?',
                      style: TextStyle(
                        color: Color(0xFF111827),
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Are you sure you want to leave?\nYour progress will not be saved.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Progress Summary ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFBBF7D0)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '$answered',
                              style: const TextStyle(
                                color: Color(0xFF16A34A),
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Answered',
                              style: TextStyle(
                                color: Color(0xFF16A34A),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '$unanswered',
                              style: const TextStyle(
                                color: Color(0xFFDC2626),
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Unanswered',
                              style: TextStyle(
                                color: Color(0xFFDC2626),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Action Buttons ──
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                child: Column(
                  children: [
                    // Continue Exam button
                    GestureDetector(
                      onTap: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00205B),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'Continue Exam',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Quit button
                    GestureDetector(
                      onTap: () {
                        if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); }
                        context.go('/exam-detail', extra: widget.exam);
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'Quit Exam',
                          style: TextStyle(
                            color: Color(0xFFDC2626),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

