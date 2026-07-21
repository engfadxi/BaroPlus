import 'dart:async';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import '../core/config/app_config.dart';
import '../core/services/api_client.dart';
import '../features/exams/models/exam_models.dart';
import 'exam_result_screen.dart';
import 'widgets/calculator_sheet.dart';

class SmartExamSessionScreen extends StatefulWidget {
  final Exam exam;
  const SmartExamSessionScreen({super.key, required this.exam});

  @override
  State<SmartExamSessionScreen> createState() => _SmartExamSessionScreenState();
}

class _SmartExamSessionScreenState extends State<SmartExamSessionScreen> {
  final Dio _dio = ApiClient.instance.dio;

  List<Map<String, dynamic>> _questions = [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _loadError;

  int _currentIndex = 0;
  final Map<int, int> _userAnswers = {};

  late int _totalSeconds;
  int _elapsedSeconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _totalSeconds = widget.exam.durationMinutes * 60;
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

  // ─── Load questions from smart exam endpoint ────────────────────────────────
  Future<void> _loadQuestions() async {
    try {
      final response = await _dio.get(
        '${AppConfig.baseUrl}/exams/smart-exams/${widget.exam.id}/questions/',
      );

      List<dynamic> rawList = [];
      final data = response.data;
      if (data is List) {
        rawList = data;
      } else if (data is Map && data.containsKey('results')) {
        rawList = data['results'] is List ? data['results'] : [];
      } else if (data is Map && data.containsKey('questions')) {
        rawList = data['questions'] is List ? data['questions'] : [];
      }

      if (mounted) {
        setState(() {
          _questions = rawList
              .where((q) => q is Map && q.isNotEmpty)
              .map((q) => Map<String, dynamic>.from(q as Map))
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      // Fallback: try the exam questions endpoint
      try {
        final response = await _dio.get(
          '${AppConfig.baseUrl}/exams/${widget.exam.id}/questions/',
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
            _questions = rawList
                .where((q) => q is Map && q.isNotEmpty)
                .map((q) => Map<String, dynamic>.from(q as Map))
                .toList();
            _isLoading = false;
          });
        }
      } catch (_) {
        if (mounted) {
          setState(() {
            _loadError = 'Failed to load questions. Please try again.';
            _isLoading = false;
          });
        }
      }
    }
  }

  // ─── Timer display ──────────────────────────────────────────────────────────
  String get _timerDisplay {
    final remaining = _totalSeconds - _elapsedSeconds;
    if (remaining <= 0) return '00:00';
    final m = (remaining ~/ 60).toString().padLeft(2, '0');
    final s = (remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  bool get _isTimeLow => (_totalSeconds - _elapsedSeconds) < 120;

  // ─── Answer selection ───────────────────────────────────────────────────────
  void _selectAnswer(int idx) => setState(() => _userAnswers[_currentIndex] = idx);
  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) setState(() => _currentIndex++);
  }
  void _prevQuestion() {
    if (_currentIndex > 0) setState(() => _currentIndex--);
  }

  // ─── Build answers payload ──────────────────────────────────────────────────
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

      payload.add({'question_id': qId, 'choice_id': choiceId});
    }
    return payload;
  }

  // ─── Local grading (fallback) ───────────────────────────────────────────────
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
        'question_text': q['text'] ?? '',
      });
    }

    final score = _questions.isNotEmpty ? correct / _questions.length * 100.0 : 0.0;
    return {
      'score': score,
      'correct': correct,
      'total': _questions.length,
      'answers': graded,
    };
  }

  // ─── Submit exam ────────────────────────────────────────────────────────────
  Future<void> _finishExam() async {
    _timer?.cancel();
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    Map<String, dynamic> result;

    try {
      final payload = _buildAnswersPayload();
      final response = await _dio.post(
        '${AppConfig.baseUrl}/exams/smart-exams/${widget.exam.id}/submit/',
        data: {
          'answers': payload,
          'elapsed_seconds': _elapsedSeconds,
        },
      );
      result = Map<String, dynamic>.from(response.data as Map);
    } catch (_) {
      result = _gradeLocally();
    }

    if (!mounted) return;

    // Attach question data to each graded answer
    final rawAnswers = result['answers'] as List? ?? [];
    final gradedAnswers = rawAnswers.asMap().entries.map((e) {
      final idx = e.key;
      final ans = Map<String, dynamic>.from(e.value as Map);
      if (idx < _questions.length) {
        ans['question_text'] = ans['question_text'] ?? _questions[idx]['text'] ?? '';
      }
      return ans;
    }).toList();

    setState(() => _isSubmitting = false);

    context.go('/smart-exam-result', extra: {
      'exam': widget.exam,
      'score': (result['score'] as num?)?.toDouble() ?? 0.0,
      'correct': result['correct'] as int? ?? 0,
      'total': result['total'] as int? ?? _questions.length,
      'elapsed_seconds': _elapsedSeconds,
      'answers': gradedAnswers,
      'questions': _questions,
    });
  }

  // ─── Build UI ───────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FC),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              CircularProgressIndicator(color: Color(0xFF00205B)),
              SizedBox(height: 20),
              Text('Preparing your Smart Exam…', style: TextStyle(color: Color(0xFF6B7280), fontSize: 14)),
            ],
          ),
        ),
      );
    }

    if (_loadError != null || _questions.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FC),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: Color(0xFFDC2626), size: 56),
                const SizedBox(height: 16),
                Text(
                  _loadError ?? 'No questions found for this Smart Exam.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF374151), fontSize: 15, height: 1.5),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00205B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  ),
                  child: const Text('Go Back', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_isSubmitting) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FC),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              CircularProgressIndicator(color: Color(0xFF00205B)),
              SizedBox(height: 20),
              Text('Submitting your exam…', style: TextStyle(color: Color(0xFF6B7280), fontSize: 14)),
            ],
          ),
        ),
      );
    }

    if (_currentIndex >= _questions.length) _currentIndex = 0;

    final question = _questions[_currentIndex];
    final choicesRaw = question['choices'];
    final choices = choicesRaw is List ? choicesRaw : [];
    final progress = (_currentIndex + 1) / _questions.length;

    final subjectName = (question['subject_name']?.toString() ?? widget.exam.subjectName).toUpperCase();
    final difficulty = (question['difficulty']?.toString() ?? 'General').toUpperCase();
    final yearLabel = question['year'] != null ? '${question['year']} National Exam' : 'National Exam';
    final subjectLower = widget.exam.subjectName.toLowerCase();
    final showCalculator = subjectLower.contains('math') || subjectLower.contains('phys') || subjectLower.contains('chem');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Bar ──────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              color: Colors.white,
              child: Row(
                children: [
                  // Left: question counter
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'QUESTION ${_currentIndex + 1} OF ${_questions.length}',
                        style: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Smart Exam',
                        style: TextStyle(
                          color: Color(0xFF00205B),
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Timer pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: _isTimeLow ? const Color(0xFFFEF2F2) : const Color(0xFFE0E7FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          color: _isTimeLow ? const Color(0xFFDC2626) : const Color(0xFF00205B),
                          size: 15,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _timerDisplay,
                          style: TextStyle(
                            color: _isTimeLow ? const Color(0xFFDC2626) : const Color(0xFF00205B),
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Quit icon
                  GestureDetector(
                    onTap: _showQuitDialog,
                    child: const Icon(Icons.close_rounded, color: Color(0xFF9CA3AF), size: 22),
                  ),
                ],
              ),
            ),

            // ── Progress bar ─────────────────────────────────────────────────
            Container(
              height: 3,
              width: double.infinity,
              color: const Color(0xFFE5E7EB),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progress,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [Color(0xFF224293), Color(0xFF4F86F7)]),
                  ),
                ),
              ),
            ),

            // ── Scrollable Body ───────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Metadata badges: Year · Subject · Difficulty
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _badge(yearLabel, const Color(0xFF0369A1), const Color(0xFFE0F2FE)),
                        _badge(subjectName, Colors.white, const Color(0xFF224293)),
                        _badge(difficulty, const Color(0xFF4B5563), const Color(0xFFF3F4F6)),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Question text
                    Text(
                      question['text']?.toString() ?? 'No question text available.',
                      style: const TextStyle(
                        color: Color(0xFF111827),
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Answer choices
                    ...choices.asMap().entries.map((e) {
                      final val = e.value;
                      final mapVal = val is Map ? val : <String, dynamic>{};
                      return _buildChoiceTile(e.key, mapVal);
                    }),

                    const SizedBox(height: 32),

                    // Save & Exit link
                    Center(
                      child: GestureDetector(
                        onTap: _showQuitDialog,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.exit_to_app_rounded, color: Color(0xFF9CA3AF), size: 15),
                            SizedBox(width: 6),
                            Text(
                              'SAVE & EXIT EXAM',
                              style: TextStyle(
                                color: Color(0xFF9CA3AF),
                                fontSize: 10,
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

            // ── Bottom Navigation ──────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: const Color(0xFFE5E7EB).withValues(alpha: 0.8))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left tools
                  Row(
                    children: [
                      _iconBtn(Icons.bookmark_border_rounded),
                      if (showCalculator) ...[
                        const SizedBox(width: 10),
                        _iconBtn(Icons.calculate_outlined, onTap: () {
                          showDialog(context: context, builder: (_) => const CalculatorSheet());
                        }),
                      ],
                    ],
                  ),
                  // Prev / Next
                  Row(
                    children: [
                      // Previous
                      GestureDetector(
                        onTap: _currentIndex > 0 ? _prevQuestion : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                          decoration: BoxDecoration(
                            color: _currentIndex > 0 ? Colors.white : const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: _currentIndex > 0 ? const Color(0xFFD1D5DB) : const Color(0xFFE5E7EB),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.arrow_back_rounded,
                                  color: _currentIndex > 0 ? const Color(0xFF374151) : const Color(0xFFD1D5DB), size: 17),
                              const SizedBox(width: 6),
                              Text('Previous',
                                  style: TextStyle(
                                    color: _currentIndex > 0 ? const Color(0xFF374151) : const Color(0xFFD1D5DB),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  )),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Next / Submit
                      GestureDetector(
                        onTap: _currentIndex == _questions.length - 1 ? _finishExam : _nextQuestion,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
                          decoration: BoxDecoration(
                            color: _currentIndex == _questions.length - 1
                                ? const Color(0xFF059669)
                                : const Color(0xFF00205B),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Text(
                                _currentIndex == _questions.length - 1 ? 'Submit' : 'Next',
                                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                _currentIndex == _questions.length - 1
                                    ? Icons.check_rounded
                                    : Icons.arrow_forward_rounded,
                                color: Colors.white,
                                size: 17,
                              ),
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

  // ─── Badge widget ───────────────────────────────────────────────────────────
  Widget _badge(String text, Color textColor, Color bgColor, {Color? textColor2}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)),
      child: Text(
        text,
        style: TextStyle(
          color: textColor2 ?? textColor,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  // ─── Choice tile ────────────────────────────────────────────────────────────
  Widget _buildChoiceTile(int idx, Map<dynamic, dynamic> choice) {
    final isSelected = _userAnswers[_currentIndex] == idx;
    final label = String.fromCharCode(65 + idx);

    return GestureDetector(
      onTap: () => _selectAnswer(idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE0E7FF) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFF224293) : const Color(0xFFE5E7EB),
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF224293) : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFF224293) : const Color(0xFFD1D5DB),
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF6B7280),
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                choice['text']?.toString() ?? 'Option $label',
                style: TextStyle(
                  color: const Color(0xFF111827),
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  height: 1.4,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_rounded, color: Color(0xFF224293), size: 20),
          ],
        ),
      ),
    );
  }

  // ─── Icon button ─────────────────────────────────────────────────────────────
  Widget _iconBtn(IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(child: Icon(icon, color: const Color(0xFF374151), size: 21)),
      ),
    );
  }

  // ─── Quit dialog ─────────────────────────────────────────────────────────────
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
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDC2626).withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626), size: 34),
                    ),
                    const SizedBox(height: 14),
                    const Text('Quit Smart Exam?',
                        style: TextStyle(color: Color(0xFF111827), fontSize: 20, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    const Text(
                      'Your progress will not be saved.\nAre you sure you want to leave?',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF6B7280), fontSize: 13, height: 1.5),
                    ),
                  ],
                ),
              ),

              // Stats
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Row(
                  children: [
                    Expanded(child: _statBox('$answered', 'Answered', const Color(0xFF059669), const Color(0xFFF0FDF4), const Color(0xFFBBF7D0))),
                    const SizedBox(width: 12),
                    Expanded(child: _statBox('$unanswered', 'Remaining', const Color(0xFFDC2626), const Color(0xFFFEF2F2), const Color(0xFFFECACA))),
                  ],
                ),
              ),

              // Buttons
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00205B),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Continue Exam', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          if (context.canPop()) { context.pop(); } else { context.go('/dashboard'); }
                          context.go('/smart-exam-detail', extra: widget.exam);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFDC2626),
                          side: const BorderSide(color: Color(0xFFE5E7EB)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Quit Exam', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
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

  Widget _statBox(String value, String label, Color textColor, Color bgColor, Color borderColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(color: textColor, fontSize: 26, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: textColor, fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
