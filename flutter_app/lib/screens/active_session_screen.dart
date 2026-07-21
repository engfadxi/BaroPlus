import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_theme.dart';
import '../features/revision/providers/revision_providers.dart';
import '../features/revision/providers/session_history_provider.dart';

class ActiveSessionScreen extends ConsumerStatefulWidget {
  final int topicId;
  final String mode;
  final String subjectName;
  final String topicName;

  const ActiveSessionScreen({
    super.key,
    required this.topicId,
    this.mode = 'Study',
    this.subjectName = '',
    this.topicName = '',
  });

  @override
  ConsumerState<ActiveSessionScreen> createState() =>
      _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends ConsumerState<ActiveSessionScreen> {
  int _currentQuestionIndex = 0;
  int _selectedOptionIndex = -1;

  // Study mode: shows correct/wrong per question
  // Quiz mode: records silently, reveals everything at end
  bool _isAnswerChecked = false;

  int _correctAnswers = 0;
  int _elapsedSeconds = 0;
  Timer? _timer;
  final List<SessionAnswer> _answers = [];

  // Backend session tracking
  int? _backendSessionId;
  bool _sessionCreated = false;

  bool get isQuizMode => widget.mode == 'Quiz';
  bool get isTimedMode => widget.mode == 'Timed';

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsedSeconds++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _timerDisplay {
    final m = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  /// Creates a session on the backend when questions are first loaded
  Future<void> _ensureSessionCreated(int totalQuestions) async {
    if (_sessionCreated) return;
    _sessionCreated = true;
    _backendSessionId = await ref.read(sessionHistoryProvider.notifier).startSession(
      topicId: widget.topicId,
      totalQuestions: totalQuestions,
    );
  }

  void _finishSession(List<Map<String, dynamic>> questions) {
    final result = SessionResult(
      subject: widget.subjectName.isNotEmpty ? widget.subjectName : 'Revision',
      topic: widget.topicName.isNotEmpty ? widget.topicName : 'Session',
      topicId: widget.topicId,
      correctAnswers: _correctAnswers,
      totalQuestions: questions.length,
      timeSpentSeconds: _elapsedSeconds,
      answers: _answers,
      completedAt: DateTime.now(),
      backendSessionId: _backendSessionId,
    );

    // Complete session on backend
    if (_backendSessionId != null) {
      ref.read(sessionHistoryProvider.notifier).completeSession(
        sessionId: _backendSessionId!,
        score: _correctAnswers,
        result: result,
      );
    } else {
      ref.read(sessionHistoryProvider.notifier).addSession(result);
    }
    context.push('/revision-results');
  }

  @override
  Widget build(BuildContext context) {
    final questionsAsync = ref.watch(questionsProvider(widget.topicId));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: _buildAppBar(),
      body: questionsAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: BaroTheme.primaryNavy)),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (questions) {
          if (questions.isEmpty) {
            return _buildEmpty();
          }
          // Create backend session on first load
          _ensureSessionCreated(questions.length);

          if (_currentQuestionIndex >= questions.length) {
            return const Center(child: CircularProgressIndicator());
          }

          final question = questions[_currentQuestionIndex];

          // Build choices list - handle both exams format (choices list)
          // and revision format (option_a/b/c/d fields)
          List choices;
          if (question.containsKey('choices') && question['choices'] is List && (question['choices'] as List).isNotEmpty) {
            choices = question['choices'] as List;
          } else if (question.containsKey('option_a')) {
            // Revision question format - build choices from option_a/b/c/d
            final correctLetter = question['correct_answer'] as String? ?? 'A';
            choices = [
              {'text': question['option_a'] ?? '', 'is_correct': correctLetter == 'A'},
              {'text': question['option_b'] ?? '', 'is_correct': correctLetter == 'B'},
              {'text': question['option_c'] ?? '', 'is_correct': correctLetter == 'C'},
              {'text': question['option_d'] ?? '', 'is_correct': correctLetter == 'D'},
            ];
          } else {
            choices = [];
          }

          final currentQNum = _currentQuestionIndex + 1;
          final totalQ = questions.length;
          final progress = currentQNum / totalQ;

          return Column(
            children: [
              // ── Progress Bar ───────────────────────────────────────────
              _buildProgressBar(currentQNum, totalQ, progress),

              // ── Mode Badge ──────────────────────────────────────────────
              if (isQuizMode)
                Container(
                  color: const Color(0xFF1E3A8A).withOpacity(0.06),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.quiz_outlined,
                          color: Color(0xFF1E3A8A), size: 14),
                      SizedBox(width: 6),
                      Text(
                        'QUIZ MODE — Answers revealed at the end',
                        style: TextStyle(
                          color: Color(0xFF1E3A8A),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),

              // ── Scrollable Content ─────────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Question Card
                      _buildQuestionCard(question, currentQNum),
                      const SizedBox(height: 24),

                      // Options
                      ...List.generate(choices.length, (index) =>
                          _buildOption(index, choices)),

                      // Study Mode: Explanation after checking
                      if (!isQuizMode && _isAnswerChecked)
                        _buildExplanation(question),

                      // Quiz Mode: Neutral confirmation after selecting
                      if (isQuizMode && _isAnswerChecked)
                        _buildQuizConfirmation(),

                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),

              // ── Bottom CTA ─────────────────────────────────────────────
              _buildBottomButton(choices, questions),
            ],
          );
        },
      ),
    );
  }

  // ─── Sub-widgets ────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.close_rounded,
            color: Color(0xFF111827), size: 24),
        onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
      ),
      title: Text(
        widget.mode.isNotEmpty ? '${widget.mode} Mode' : 'BaroPlus',
        style: const TextStyle(
          color: BaroTheme.primaryNavy,
          fontWeight: FontWeight.w900,
          fontSize: 18,
        ),
      ),
      centerTitle: true,
      actions: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: isTimedMode
                ? const Color(0xFF6D28D9)
                : const Color(0xFF1E3A8A),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(
                isTimedMode ? Icons.timer : Icons.timer_outlined,
                color: Colors.white,
                size: 14,
              ),
              const SizedBox(width: 6),
              Text(
                _timerDisplay,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
      ],
    );
  }

  Widget _buildProgressBar(int currentQNum, int totalQ, double progress) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'QUESTION $currentQNum OF $totalQ',
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                '${(progress * 100).toInt()}% COMPLETE',
                style: const TextStyle(
                  color: Color(0xFF1E3A8A),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFFE5E7EB),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFF1E3A8A)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(Map<String, dynamic> question, int num) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFA5F3FC),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              '$num',
              style: const TextStyle(
                color: Color(0xFF0891B2),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              question['text'] ?? question['question_text'] ?? '',
              style: const TextStyle(
                color: Color(0xFF111827),
                fontSize: 16,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(int index, List choices) {
    final choice = choices[index];
    final isSelected = _selectedOptionIndex == index;

    Color bgColor = Colors.white;
    Color borderColor = const Color(0xFFE5E7EB);
    Color textColor = const Color(0xFF374151);
    Color letterBgColor = const Color(0xFFF3F4F6);
    Color letterColor = const Color(0xFF374151);
    Widget? trailingIcon;

    if (!_isAnswerChecked && isSelected) {
      // Selected but not yet confirmed
      bgColor = const Color(0xFF1E3A8A);
      borderColor = Colors.transparent;
      textColor = Colors.white;
      letterBgColor = const Color(0xFF93C5FD).withOpacity(0.3);
      letterColor = const Color(0xFF93C5FD);
      trailingIcon = const Icon(Icons.check_circle_outline_rounded,
          color: Colors.white, size: 24);
    } else if (_isAnswerChecked && !isQuizMode) {
      // Study mode: reveal correct/wrong immediately
      if (choice['is_correct'] == true) {
        bgColor = const Color(0xFFD1FAE5);
        borderColor = const Color(0xFF34D399);
        textColor = const Color(0xFF065F46);
        letterBgColor = const Color(0xFF10B981);
        letterColor = Colors.white;
        trailingIcon = const Icon(Icons.check_circle,
            color: Color(0xFF059669), size: 24);
      } else if (isSelected) {
        bgColor = const Color(0xFFFEE2E2);
        borderColor = const Color(0xFFF87171);
        textColor = const Color(0xFF991B1B);
        letterBgColor = const Color(0xFFEF4444);
        letterColor = Colors.white;
        trailingIcon =
            const Icon(Icons.cancel, color: Color(0xFFDC2626), size: 24);
      }
    } else if (_isAnswerChecked && isQuizMode && isSelected) {
      // Quiz mode: just show "locked in" neutral highlight, no reveal
      bgColor = const Color(0xFFEFF6FF);
      borderColor = const Color(0xFF93C5FD);
      textColor = const Color(0xFF1E3A8A);
      letterBgColor = const Color(0xFF1E3A8A).withOpacity(0.1);
      letterColor = const Color(0xFF1E3A8A);
      trailingIcon = const Icon(Icons.lock_outline_rounded,
          color: Color(0xFF1E3A8A), size: 20);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: _isAnswerChecked
            ? null
            : () => setState(() => _selectedOptionIndex = index),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
            boxShadow: (!_isAnswerChecked && isSelected)
                ? [
                    BoxShadow(
                      color: const Color(0xFF1E3A8A).withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ]
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: letterBgColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  String.fromCharCode(65 + index),
                  style: TextStyle(
                    color: letterColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  choice['text'] ?? '',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (trailingIcon != null) trailingIcon,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExplanation(Map<String, dynamic> question) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2FE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBAE6FD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: Color(0xFF0369A1), size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Explanation',
                    style: TextStyle(
                      color: Color(0xFF0369A1),
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Text(
                'STUDY MODE',
                style: TextStyle(
                  color: Color(0xFF0284C7),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            question['explanation'] ?? 'No explanation provided.',
            style: const TextStyle(
              color: Color(0xFF334155),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizConfirmation() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF93C5FD)),
      ),
      child: Row(
        children: const [
          Icon(Icons.info_outline_rounded, color: Color(0xFF1E3A8A), size: 18),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Answer locked in! Correct answers will be revealed at the end of the session.',
              style: TextStyle(
                color: Color(0xFF1E3A8A),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton(
      List choices, List<Map<String, dynamic>> questions) {
    final isLastQuestion =
        _currentQuestionIndex >= questions.length - 1;

    String buttonLabel;
    if (!_isAnswerChecked) {
      buttonLabel = isQuizMode ? 'Submit Answer' : 'Check Answer';
    } else {
      buttonLabel = isLastQuestion ? 'View Results' : 'Next Question';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: _selectedOptionIndex == -1
              ? null
              : () {
                  final question =
                      questions[_currentQuestionIndex];

                  if (!_isAnswerChecked) {
                    // Record answer
                    final selected =
                        choices[_selectedOptionIndex];
                    final correct = choices.firstWhere(
                      (c) => c['is_correct'] == true,
                      orElse: () => choices.first,
                    );
                    final wasCorrect =
                        selected['is_correct'] == true;
                    if (wasCorrect) _correctAnswers++;

                    // Determine the letter (A, B, C, D)
                    final selectedLetter =
                        String.fromCharCode(65 + _selectedOptionIndex);

                    _answers.add(SessionAnswer(
                      questionText: question['text'] ?? question['question_text'] ?? '',
                      selectedAnswer: selected['text'] ?? '',
                      correctAnswer: correct['text'] ?? '',
                      isCorrect: wasCorrect,
                      questionId: question['question_id'] as int?,
                      selectedLetter: selectedLetter,
                    ));

                    // Submit answer to backend
                    final qId = question['question_id'] as int?;
                    if (_backendSessionId != null && qId != null) {
                      ref.read(sessionHistoryProvider.notifier).submitAnswer(
                        sessionId: _backendSessionId!,
                        questionId: qId,
                        selectedLetter: selectedLetter,
                      );
                    }

                    setState(() => _isAnswerChecked = true);
                  } else {
                    // Advance or finish
                    if (!isLastQuestion) {
                      setState(() {
                        _currentQuestionIndex++;
                        _selectedOptionIndex = -1;
                        _isAnswerChecked = false;
                      });
                    } else {
                      _finishSession(questions);
                    }
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1E3A8A),
            disabledBackgroundColor: const Color(0xFF9CA3AF),
            minimumSize: const Size(double.infinity, 54),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                buttonLabel,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_rounded,
                  color: Colors.white, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.quiz_outlined,
              color: Color(0xFF9CA3AF), size: 48),
          const SizedBox(height: 16),
          const Text(
            'No questions available\nfor this topic yet.',
            textAlign: TextAlign.center,
            style:
                TextStyle(color: Color(0xFF6B7280), fontSize: 16),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A8A)),
            child: const Text('Go Back',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
