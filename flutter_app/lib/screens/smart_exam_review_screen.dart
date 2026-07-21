import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class SmartExamReviewScreen extends StatelessWidget {
  final dynamic exam;
  final Map<String, dynamic> resultData;

  const SmartExamReviewScreen({
    super.key,
    required this.exam,
    required this.resultData,
  });

  @override
  Widget build(BuildContext context) {
    final questionsRaw = resultData['exam_questions'] ?? resultData['questions'] ?? [];
    final List<dynamic> questions = questionsRaw is List ? questionsRaw : [];
    
    final answersRaw = resultData['answers'] ?? resultData['student_answers'] ?? [];
    final List<dynamic> answers = answersRaw is List ? answersRaw : [];
    
    final scoreRaw = resultData['score'] ?? resultData['percentage'] ?? 0.0;
    final double score = scoreRaw is num ? scoreRaw.toDouble() : double.tryParse(scoreRaw.toString()) ?? 0.0;
    
    final correctCount = resultData['correct'] ?? resultData['correct_answers'] ?? 0;
    final totalQuestions = resultData['total'] ?? resultData['total_questions'] ?? questions.length;
    final elapsedRaw = resultData['elapsed_seconds'] ?? resultData['time_taken_seconds'] ?? 0;
    final elapsedSeconds = elapsedRaw is int ? elapsedRaw : int.tryParse(elapsedRaw.toString()) ?? 0;
    
    final elapsedStr = '${(elapsedSeconds ~/ 60).toString().padLeft(2, '0')}:${(elapsedSeconds % 60).toString().padLeft(2, '0')}';
    
    final dateStr = resultData['completed_at'] != null 
        ? DateFormat('MMM d, yyyy').format(DateTime.tryParse(resultData['completed_at']) ?? DateTime.now())
        : DateFormat('MMM d, yyyy').format(DateTime.now());

    String examTitle = 'Exam Review';
    if (exam is Map) {
      examTitle = exam['title'] ?? 'Exam Review';
    } else if (exam != null) {
      try {
        examTitle = exam.title;
      } catch (_) {}
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9FAFB),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF00205B)),
          onPressed: () { if (context.canPop()) context.pop(); else context.go('/dashboard'); },
        ),
        title: const Text(
          'BaroPlus',
          style: TextStyle(
            color: Color(0xFF00205B),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Color(0xFF00205B), size: 22),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            // ── Top Hero Card ──────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF0B2054),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              examTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Completed: $dateStr',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withOpacity(0.2)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'FINAL\nSCORE',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 8,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${score.toInt()}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Progress Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: totalQuestions > 0 ? correctCount / totalQuestions : 0,
                      backgroundColor: Colors.white.withOpacity(0.1),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFA5F3FC)),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Row(
                    children: [
                      Expanded(
                        child: _StatBox('CORRECT', '$correctCount', ' / $totalQuestions'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatBox('TIME TAKEN', elapsedStr, ''),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // ── Questions List ──────────────────────────────────────────
            ...List.generate(questions.length, (i) {
              final q = questions[i];
              final a = i < answers.length ? answers[i] : <String, dynamic>{};
              return _QuestionCard(
                index: i + 1,
                question: q,
                answer: a,
              );
            }),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String valMain;
  final String valSub;
  const _StatBox(this.label, this.valMain, this.valSub);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: valMain,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                ),
                TextSpan(
                  text: valSub,
                  style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final int index;
  final Map<String, dynamic> question;
  final Map<String, dynamic> answer;

  const _QuestionCard({
    required this.index,
    required this.question,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    final isCorrect = answer['is_correct'] == true;
    final questionText = question['text']?.toString() ?? 'Question Text';
    
    final choicesRaw = question['choices'];
    final choices = choicesRaw is List ? choicesRaw : [];
    
    String userSelection = 'Not answered';
    String correctChoiceText = answer['correct_choice_text']?.toString() ?? '';
    
    for (final c in choices) {
      if (c is Map) {
        if (c['id'] == answer['choice_id']) userSelection = c['text']?.toString() ?? '';
        if (c['is_correct'] == true) correctChoiceText = c['text']?.toString() ?? '';
      }
    }
    if (correctChoiceText.isEmpty && isCorrect) {
      correctChoiceText = userSelection; // fallback
    }

    final explanation = answer['explanation']?.toString() ?? question['explanation']?.toString() ?? 'No explanation available.';
    
    // Mastery message
    final subject = question['subject_name']?.toString() ?? 'Topic';
    String masteryLevel;
    String masteryMsg;
    Color masteryColor;
    Color masteryBg;
    IconData masteryIcon;

    if (isCorrect) {
      masteryLevel = 'High Mastery';
      masteryMsg = 'Mastered $subject';
      masteryColor = const Color(0xFF047857);
      masteryBg = const Color(0xFFF0FDF4);
      masteryIcon = Icons.check_circle_outline;
    } else {
      masteryLevel = 'Low Mastery';
      masteryMsg = 'Review $subject Basics';
      masteryColor = const Color(0xFFDC2626);
      masteryBg = const Color(0xFFFEF2F2);
      masteryIcon = Icons.trending_down_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'QUESTION $index',
                    style: const TextStyle(
                      color: Color(0xFF374151),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isCorrect ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                        color: isCorrect ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isCorrect ? 'CORRECT' : 'WRONG',
                        style: TextStyle(
                          color: isCorrect ? const Color(0xFF047857) : const Color(0xFFB91C1C),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          
          // Body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  questionText,
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontSize: 15,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),
                
                // Answer boxes
                if (!isCorrect)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFCA5A5)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.cancel_rounded, color: Color(0xFFDC2626), size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                userSelection,
                                style: const TextStyle(
                                  color: Color(0xFF7F1D1D),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'YOUR SELECTION',
                                style: TextStyle(
                                  color: Color(0xFFDC2626),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF86EFAC)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_circle_rounded, color: Color(0xFF059669), size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              correctChoiceText,
                              style: const TextStyle(
                                color: Color(0xFF064E3B),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isCorrect ? 'CORRECT ANSWER' : 'CORRECT ANSWER',
                              style: const TextStyle(
                                color: Color(0xFF059669),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Mastery Insight
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: masteryBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(masteryIcon, color: masteryColor, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '$masteryLevel: ',
                                style: TextStyle(
                                  color: masteryColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              TextSpan(
                                text: masteryMsg,
                                style: TextStyle(
                                  color: masteryColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Explanation block
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: const Border(
                      left: BorderSide(color: Color(0xFF00205B), width: 4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.auto_awesome, color: Color(0xFF00205B), size: 16),
                          SizedBox(width: 6),
                          Text(
                            'EXPLANATION',
                            style: TextStyle(
                              color: Color(0xFF00205B),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        explanation,
                        style: const TextStyle(
                          color: Color(0xFF334155),
                          fontSize: 13,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
