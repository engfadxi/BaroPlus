from django.db.models import Count, Avg
from django.utils import timezone
from rest_framework import viewsets, status, filters
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.decorators import action
from .models import (
    Question, Exam, ExamAttempt, ExamQuestion, Choice,
    StudentSubmission, StudentAnswer, ExamResult, PerformanceAnalytics
)
from apps.academics.models import Subject
from .serializers import QuestionSerializer, ExamSerializer, ExamAttemptSerializer
from rest_framework.views import APIView


class QuestionViewSet(viewsets.ReadOnlyModelViewSet):
    """
    API endpoint that allows questions to be viewed.
    Use ?topic_id=<id> to filter questions by topic.
    """
    permission_classes = [IsAuthenticated]
    serializer_class = QuestionSerializer

    def get_queryset(self):
        queryset = Question.objects.filter(is_approved=True).prefetch_related('choices')
        topic_id = self.request.query_params.get('topic_id', None)
        if topic_id is not None:
            queryset = queryset.filter(subject_id=topic_id)
        queryset = queryset.order_by('?')[:10]
        return queryset


class ExamViewSet(viewsets.ReadOnlyModelViewSet):
    permission_classes = [IsAuthenticated]
    serializer_class = ExamSerializer
    filter_backends = [filters.SearchFilter]
    search_fields = ['title', 'subject__name']

    def get_queryset(self):
        queryset = Exam.objects.filter(exam_type='past_exam', is_published=True)
        year = self.request.query_params.get('year')
        if year:
            queryset = queryset.filter(year=year)
        return queryset

    @action(detail=True, methods=['get'])
    def questions(self, request, pk=None):
        """Return all questions with choices for a specific exam."""
        exam = self.get_object()
        exam_questions = (
            ExamQuestion.objects
            .filter(exam=exam)
            .select_related('question')
            .prefetch_related('question__choices')
            .order_by('order')
        )
        questions = [eq.question for eq in exam_questions]
        serializer = QuestionSerializer(questions, many=True)
        return Response(serializer.data)

    @action(detail=False, methods=['get'])
    def stats(self, request):
        user = request.user
        attempts = ExamAttempt.objects.filter(student=user)
        total_done = attempts.filter(status='completed').count()
        avg_score = attempts.filter(status='completed').aggregate(Avg('score'))['score__avg'] or 0
        passed = attempts.filter(status='completed', score__gte=50).count()
        pass_rate = (passed / total_done * 100) if total_done > 0 else 0
        return Response({
            'total_exams': Exam.objects.filter(exam_type='past_exam').count(),
            'done': total_done,
            'average_score': round(avg_score, 1),
            'pass_rate': round(pass_rate, 1),
            'strong_subject': {'name': 'Mathematics', 'score': 92},
            'weak_subject': {'name': 'Physics', 'score': 82},
        })

    @action(detail=True, methods=['post'])
    def submit(self, request, pk=None):
        """Submit exam answers. Returns score and results."""
        exam = self.get_object()
        answers = request.data.get('answers', [])  # [{question_id, choice_id}]
        elapsed_seconds = request.data.get('elapsed_seconds', 0)

        # Get or create an attempt for this user
        attempt_number = exam.attempts.filter(student=request.user).count() + 1
        
        # 1. Create the legacy ExamAttempt (for backward compatibility / current frontend)
        attempt = ExamAttempt.objects.create(
            student=request.user,
            exam=exam,
            attempt_number=attempt_number,
            status='completed',
            end_time=timezone.now(),
            score=0,
        )

        # 2. Create the detailed StudentSubmission (for Django Admin)
        submission = StudentSubmission.objects.create(
            student=request.user,
            exam=exam,
            attempt_number=attempt_number,
            is_completed=True,
            end_time=timezone.now(),
            time_spent_seconds=elapsed_seconds
        )

        # Grade answers
        correct = 0
        total = len(answers)
        graded = []
        for ans in answers:
            q_id = ans.get('question_id')
            c_id = ans.get('choice_id')
            is_correct = False
            correct_choice_id = None
            correct_choice_text = ''
            explanation = ''
            choice_obj = None
            q_obj = None
            try:
                if c_id:
                    choice_obj = Choice.objects.get(id=c_id)
                    is_correct = bool(choice_obj.is_correct)
                q_obj = Question.objects.get(id=q_id)
                correct_choice = Choice.objects.filter(
                    question=q_obj, is_correct=True).first()
                if correct_choice:
                    correct_choice_id = correct_choice.id
                    correct_choice_text = correct_choice.text
                explanation = q_obj.explanation or ''
                
                # Create detailed StudentAnswer
                StudentAnswer.objects.create(
                    submission=submission,
                    question=q_obj,
                    selected_choice=choice_obj,
                    time_spent_seconds=elapsed_seconds // total if total > 0 else 0, # rough estimate
                    answered_at=timezone.now()
                )
            except Exception:
                pass
            if is_correct:
                correct += 1
            graded.append({
                'question_id': q_id,
                'choice_id': c_id,
                'is_correct': is_correct,
                'correct_choice_id': correct_choice_id,
                'correct_choice_text': correct_choice_text,
                'explanation': explanation,
            })

        score = (correct / total * 100) if total > 0 else 0
        
        # Update legacy attempt
        attempt.score = round(score, 2)
        attempt.save()

        # Create detailed ExamResult
        ExamResult.objects.create(
            submission=submission,
            score=correct,
            total_marks=total,
            percentage=round(score, 2),
            passed=score >= float(exam.pass_percentage)
        )

        return Response({
            'attempt_id': attempt.id,
            'score': round(score, 2),
            'correct': correct,
            'total': total,
            'elapsed_seconds': elapsed_seconds,
            'passed': score >= float(exam.pass_percentage),
            'answers': graded,
        })

    @action(detail=False, methods=['get'])
    def years(self, request):
        years_data = (
            Exam.objects
            .filter(exam_type='past_exam')
            .values('year')
            .annotate(count=Count('id'))
            .order_by('-year')
        )
        return Response(years_data)


class ExamAttemptViewSet(viewsets.ReadOnlyModelViewSet):
    permission_classes = [IsAuthenticated]
    serializer_class = ExamAttemptSerializer

    def get_queryset(self):
        return ExamAttempt.objects.filter(student=self.request.user).order_by('-start_time')

    @action(detail=False, methods=['get'])
    def active(self, request):
        attempt = self.get_queryset().filter(status='in_progress').first()
        if attempt:
            serializer = self.get_serializer(attempt)
            return Response(serializer.data)
        return Response(None)

    @action(detail=False, methods=['get'])
    def recent(self, request):
        attempts = self.get_queryset()[:5]
        serializer = self.get_serializer(attempts, many=True)
        return Response(serializer.data)


class SmartExamViewSet(viewsets.ViewSet):
    """
    Provides metadata and generation for Smart Exams.
    """
    permission_classes = [IsAuthenticated]

    @action(detail=False, methods=['get'])
    def metadata(self, request):
        """
        Returns subjects, topics (tags) with mastery scores, milestones, and peer ranking.
        """
        user = request.user

        # --- Subjects (Top-level only) ---
        subjects = Subject.objects.filter(parent_subject__isnull=True).order_by('name')
        subjects_data = [{'id': s.id, 'name': s.name} for s in subjects]

        # --- Topics: unique tags from approved questions ---
        all_tags = set()
        questions_with_tags = Question.objects.filter(
            is_approved=True
        ).exclude(tags__isnull=True).exclude(tags='').values_list('tags', flat=True)
        for tag_str in questions_with_tags:
            for tag in tag_str.split(','):
                t = tag.strip()
                if t:
                    all_tags.add(t)

        # --- Mastery per topic: based on user's StudentAnswer history ---
        from .models import StudentAnswer
        topics_data = []
        for tag in sorted(all_tags):
            # Questions that contain this tag
            tag_questions = Question.objects.filter(
                is_approved=True,
                tags__icontains=tag
            )
            tag_q_ids = list(tag_questions.values_list('id', flat=True))
            if not tag_q_ids:
                continue

            # User's answers for these questions
            user_answers = StudentAnswer.objects.filter(
                submission__student=user,
                submission__is_completed=True,
                question__in=tag_q_ids
            )
            total_answered = user_answers.count()
            correct_answered = sum(1 for a in user_answers if a.is_correct)

            if total_answered > 0:
                mastery = round((correct_answered / total_answered) * 100)
                status = 'MASTERED' if mastery >= 70 else 'NEEDS REVIEW'
            else:
                mastery = None
                status = 'NOT ATTEMPTED'

            topics_data.append({
                'name': tag,
                'mastery': mastery,
                'status': status,
            })

        # --- Milestones ---
        attempts = ExamAttempt.objects.filter(student=user, status='completed')
        total_done = attempts.count()
        avg_score = attempts.aggregate(Avg('score'))['score__avg'] or 0
        best_score = attempts.order_by('-score').values_list('score', flat=True).first() or 0

        milestones = [
            {'key': 'MASTER', 'label': '10 Exams Done', 'earned': total_done >= 10},
            {'key': '90 CLUB', 'label': 'Avg Score 90%+', 'earned': avg_score >= 90},
            {'key': 'ELITE', 'label': 'Best Score 95%+', 'earned': float(best_score) >= 95},
        ]

        # --- Peer Ranking (top 5 students by avg score) ---
        from django.contrib.auth import get_user_model
        User = get_user_model()
        top_students = (
            ExamAttempt.objects
            .filter(status='completed')
            .values('student')
            .annotate(avg=Avg('score'))
            .order_by('-avg')[:5]
        )
        ranking_data = []
        for idx, entry in enumerate(top_students):
            try:
                u = User.objects.get(id=entry['student'])
                name = f"{u.first_name} {u.last_name}".strip() or u.email
            except Exception:
                name = 'Unknown Student'
            ranking_data.append({
                'rank': idx + 1,
                'name': name,
                'avg_score': round(entry['avg'], 1),
                'is_me': entry['student'] == user.id,
            })

        return Response({
            'subjects': subjects_data,
            'topics': topics_data,
            'milestones': milestones,
            'peer_ranking': ranking_data,
            'your_stats': {
                'total': total_done,
                'avg': round(float(avg_score), 1),
                'best': round(float(best_score), 1),
            }
        })

    @action(detail=False, methods=['post'])
    def generate(self, request):
        """
        Generates a new Smart Exam dynamically.
        Body: { subject_id, question_count, difficulty, topics }
        Returns the new Exam object.
        """
        import random

        subject_id = request.data.get('subject_id')
        question_count = int(request.data.get('question_count', 40))
        difficulty = request.data.get('difficulty', 'medium').lower()
        duration = int(request.data.get('duration', 60))

        try:
            subject = Subject.objects.get(id=subject_id)
        except Subject.DoesNotExist:
            return Response({'error': 'Subject not found.'}, status=status.HTTP_400_BAD_REQUEST)

        # Build question queryset (2020-2024 only)
        q_qs = Question.objects.filter(
            subject=subject,
            is_approved=True,
            year__gte=2020,
            year__lte=2024
        )
        if difficulty:
            q_qs = q_qs.filter(difficulty=difficulty)

        available_count = q_qs.count()
        if available_count == 0:
            # Relax difficulty
            q_qs = Question.objects.filter(
                subject=subject, 
                is_approved=True,
                year__gte=2020,
                year__lte=2024
            )
            available_count = q_qs.count()

        if available_count == 0:
            return Response({'error': 'No questions found for the selected criteria in the last 5 years.'}, status=status.HTTP_400_BAD_REQUEST)

        # Distribute evenly across years
        questions_by_year = {}
        for y in range(2020, 2025):
            questions_by_year[y] = list(q_qs.filter(year=y))

        selected_questions = []
        remaining_count = min(question_count, available_count)
        
        while remaining_count > 0:
            available_years = [y for y, qs in questions_by_year.items() if len(qs) > 0]
            if not available_years:
                break
                
            target_per_year = max(1, remaining_count // len(available_years))
            
            for y in available_years:
                if remaining_count == 0:
                    break
                take = min(target_per_year, len(questions_by_year[y]))
                # If this is the last iteration through years and we have remainders, 
                # take 1 to ensure we make progress even if target_per_year is 1 but we only need 1.
                if take > remaining_count:
                    take = remaining_count
                    
                chosen = random.sample(questions_by_year[y], take)
                selected_questions.extend(chosen)
                
                for c in chosen:
                    questions_by_year[y].remove(c)
                    
                remaining_count -= take

        # Shuffle the final selection to ensure it's mixed
        random.shuffle(selected_questions)

        # Create the smart exam
        exam = Exam.objects.create(
            title=f"Smart Exam – {subject.name} ({difficulty.title()})",
            description=f"AI-generated Mixed Smart Exam for {subject.name} (2020-2024).",
            exam_type='smart_exam',
            subject=subject,
            duration_minutes=duration,
            pass_percentage=50.00,
            is_published=True,
        )

        # Link questions via ExamQuestion
        for order, q in enumerate(selected_questions):
            ExamQuestion.objects.create(exam=exam, question=q, order=order + 1)

        serializer = ExamSerializer(exam, context={'request': request})
        return Response(serializer.data, status=status.HTTP_201_CREATED)

    @action(detail=True, methods=['get'])
    def questions(self, request, pk=None):
        """
        Returns all questions for a smart exam (with choices).
        GET /api/exams/smart-exams/{id}/questions/
        """
        try:
            exam = Exam.objects.get(pk=pk, exam_type='smart_exam')
        except Exam.DoesNotExist:
            return Response({'error': 'Smart exam not found.'}, status=status.HTTP_404_NOT_FOUND)

        exam_questions = ExamQuestion.objects.filter(exam=exam).select_related('question').order_by('order')
        questions_data = []
        for eq in exam_questions:
            q = eq.question
            serializer = QuestionSerializer(q)
            questions_data.append(serializer.data)

        return Response(questions_data)

    @action(detail=True, methods=['post'])
    def submit(self, request, pk=None):
        """
        Submits a smart exam attempt and returns graded results.
        POST /api/exams/smart-exams/{id}/submit/
        Body: { answers: [{question_id, choice_id}], elapsed_seconds }
        """
        try:
            exam = Exam.objects.get(pk=pk, exam_type='smart_exam')
        except Exam.DoesNotExist:
            return Response({'error': 'Smart exam not found.'}, status=status.HTTP_404_NOT_FOUND)

        answers_payload = request.data.get('answers', [])
        elapsed_seconds = request.data.get('elapsed_seconds', 0)

        # Grade each answer
        correct_count = 0
        graded_answers = []

        for answer in answers_payload:
            question_id = answer.get('question_id')
            choice_id = answer.get('choice_id')

            try:
                from apps.questions.models import Question, Choice
                question = Question.objects.get(pk=question_id)
                correct_choice = question.choices.filter(is_correct=True).first()
                selected_choice = None
                is_correct = False

                if choice_id:
                    try:
                        selected_choice = question.choices.get(pk=choice_id)
                        is_correct = selected_choice.is_correct
                    except Exception:
                        pass

                if is_correct:
                    correct_count += 1

                graded_answers.append({
                    'question_id': question_id,
                    'choice_id': choice_id,
                    'is_correct': is_correct,
                    'correct_choice_id': correct_choice.id if correct_choice else None,
                    'correct_choice_text': correct_choice.text if correct_choice else '',
                    'explanation': question.explanation or '',
                    'question_text': question.text,
                })
            except Exception:
                graded_answers.append({
                    'question_id': question_id,
                    'choice_id': choice_id,
                    'is_correct': False,
                    'correct_choice_id': None,
                    'correct_choice_text': '',
                    'explanation': '',
                    'question_text': '',
                })

        total = len(answers_payload)
        score = (correct_count / total * 100) if total > 0 else 0.0

        # Save the attempt
        from apps.exams.models import ExamAttempt as EA
        try:
            attempt = EA.objects.create(
                exam=exam,
                student=request.user,
                score=score,
                status='completed',
                elapsed_seconds=elapsed_seconds,
            )
        except Exception:
            pass

        return Response({
            'score': round(score, 2),
            'correct': correct_count,
            'total': total,
            'passed': score >= float(exam.pass_percentage),
            'elapsed_seconds': elapsed_seconds,
            'answers': graded_answers,
        })

    @action(detail=False, methods=['get'])
    def history(self, request):
        """
        Returns all completed smart exam attempts for the current user.
        GET /api/exams/smart-exams/history/
        """
        from apps.exams.models import ExamAttempt as EA
        attempts = EA.objects.filter(
            student=request.user,
            exam__exam_type='smart_exam',
            status='completed',
        ).select_related('exam', 'exam__subject').order_by('-start_time')

        data = []
        for a in attempts:
            data.append({
                'id': a.id,
                'exam_id': a.exam.id,
                'exam_title': a.exam.title,
                'subject_name': a.exam.subject.name if a.exam.subject else '',
                'difficulty': a.exam.difficulty if hasattr(a.exam, 'difficulty') else 'Medium',
                'score': round(float(a.score), 1),
                'total_questions': a.exam.question_count if hasattr(a.exam, 'question_count') else 0,
                'questions_completed': a.questions_completed if hasattr(a, 'questions_completed') else 0,
                'start_time': a.start_time.isoformat(),
                'elapsed_seconds': a.elapsed_seconds if hasattr(a, 'elapsed_seconds') else 0,
            })

        # Compute aggregate stats
        scores = [d['score'] for d in data]
        avg_score = round(sum(scores) / len(scores), 1) if scores else 0.0

        # Weakest subject = subject with lowest avg score
        from collections import defaultdict
        subject_scores = defaultdict(list)
        for d in data:
            subject_scores[d['subject_name']].append(d['score'])
        weakest_subject = ''
        weakest_score = 100.0
        for subj, sc_list in subject_scores.items():
            avg = sum(sc_list) / len(sc_list)
            if avg < weakest_score:
                weakest_score = avg
                weakest_subject = subj

        return Response({
            'total': len(data),
            'avg_score': avg_score,
            'weakest_subject': weakest_subject,
            'weakest_score': round(weakest_score, 1) if weakest_subject else 0.0,
            'attempts': data,
        })


# ─── Career Guidance ────────────────────────────────────────────────────────

CAREER_MAPPINGS = {
    "Math": [
        {"title": "Software Engineer", "icon": "code", "desc": "Logical reasoning and math scores suggest aptitude for algorithm design.", "avatars": ["MI", "STN"]},
        {"title": "Data Scientist", "icon": "storage", "desc": "High math proficiency aligns perfectly with data modeling and analytics.", "avatars": ["UC", "CAL"]},
    ],
    "Physics": [
        {"title": "Mechanical Engineer", "icon": "engineering", "desc": "Strong physics foundation indicates readiness for applied mechanics.", "avatars": ["MI", "GT"]},
        {"title": "Astrophysicist", "icon": "rocket_launch", "desc": "Exceptional physics scores match the rigor needed for space sciences.", "avatars": ["CAL", "UC"]},
    ],
    "Biology": [
        {"title": "Medical Doctor", "icon": "medical_services", "desc": "Excellent biology scores show readiness for pre-med tracks.", "avatars": ["JH", "HU"]},
        {"title": "Biotechnologist", "icon": "biotech", "desc": "Deep understanding of biological systems matches biotech innovation.", "avatars": ["STN", "UC"]},
    ],
    "Chemistry": [
        {"title": "Chemical Engineer", "icon": "science", "desc": "Top chemistry scores suggest aptitude for industrial chemical design.", "avatars": ["MI", "CAL"]},
        {"title": "Pharmacist", "icon": "medication", "desc": "Strong grasp of chemistry aligns with pharmaceutical sciences.", "avatars": ["NC", "PU"]},
    ],
    "English": [
        {"title": "Journalist", "icon": "article", "desc": "High language proficiency indicates strong communication skills.", "avatars": ["CU", "NU"]},
        {"title": "Corporate Lawyer", "icon": "gavel", "desc": "Strong analytical reading and writing scores match pre-law tracks.", "avatars": ["HU", "YU"]},
    ],
    "History": [
        {"title": "Policy Analyst", "icon": "public", "desc": "Strong grasp of historical context prepares for public policy.", "avatars": ["GU", "GW"]},
    ],
    "Arts": [
        {"title": "Graphic Designer", "icon": "palette", "desc": "High creative aptitude suggests success in visual communications.", "avatars": ["RI", "PA"]},
        {"title": "UX/UI Designer", "icon": "web", "desc": "Creative skills mixed with logic perfectly fits user experience design.", "avatars": ["CM", "STN"]},
    ],
}


def _get_career_mapping(subject_name):
    for key, careers in CAREER_MAPPINGS.items():
        if key.lower() in subject_name.lower() or subject_name.lower() in key.lower():
            return careers
    return [{"title": f"{subject_name} Specialist", "icon": "school",
              "desc": f"Your scores in {subject_name} indicate a strong capability for specialized roles.",
              "avatars": ["UN", "IV"]}]


class CareerGuidanceView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        user = request.user
        required_subjects = 5

        # Count unique subjects with at least one completed Smart Exam
        completed_subjects_qs = StudentSubmission.objects.filter(
            student=user,
            exam__exam_type='smart_exam',
            is_completed=True
        ).values('exam__subject').distinct()

        unique_subject_count = completed_subjects_qs.count()

        if unique_subject_count < required_subjects:
            # Build the list of subject names already completed
            completed_subject_names = list(
                StudentSubmission.objects.filter(
                    student=user,
                    exam__exam_type='smart_exam',
                    is_completed=True
                ).select_related('exam__subject')
                .values_list('exam__subject__name', flat=True)
                .distinct()
            )
            return Response({
                "is_unlocked": False,
                "completed_subjects": unique_subject_count,
                "required_subjects": required_subjects,
                "completed_subject_names": completed_subject_names,
                "message": (
                    f"Complete Smart Exams in {required_subjects - unique_subject_count} more "
                    f"different subject(s) to unlock AI Career Guidance."
                ),
            })

        # Unlocked: aggregate from PerformanceAnalytics
        analytics = list(
            PerformanceAnalytics.objects.filter(student=user)
            .select_related('subject')
            .order_by('-average_score')
        )

        if not analytics:
            return Response({
                "is_unlocked": False,
                "completed_subjects": unique_subject_count,
                "required_subjects": required_subjects,
                "completed_subject_names": [],
                "message": "We are still processing your performance data. Please check back shortly.",
            })

        strongest = analytics[0]
        weakest = analytics[-1] if len(analytics) > 1 else analytics[0]

        # Overall potential: average of top-4 subjects (capped at 99)
        top_4 = analytics[:4]
        potential_score = min(99, int(sum(a.average_score for a in top_4) / len(top_4)))

        # Build recommended paths from top-2 strong subjects, max 3 paths total
        recommended_paths = []
        for a in analytics[:2]:
            careers = _get_career_mapping(a.subject.name)
            for idx, career in enumerate(careers):
                match_pct = min(99, int(a.average_score) + max(0, 5 - idx * 3))
                recommended_paths.append({
                    "title": career["title"],
                    "match_text": f"{match_pct}% Match",
                    "description": career["desc"],
                    "icon": career["icon"],
                    "avatar_labels": career["avatars"],
                })
                if len(recommended_paths) >= 3:
                    break
            if len(recommended_paths) >= 3:
                break

        return Response({
            "is_unlocked": True,
            "potential_score": potential_score,
            "strong_subject": {
                "title": strongest.subject.name,
                "label": "STRONG",
                "percent": round(float(strongest.average_score) / 100.0, 2),
                "percent_text": f"{int(strongest.average_score)}th Percentile",
                "bg_hex": "#ECFDF5",
                "primary_hex": "#10B981",
                "icon": "trending_up",
            },
            "focus_area": {
                "title": weakest.subject.name,
                "label": "FOCUS AREA",
                "percent": round(float(weakest.average_score) / 100.0, 2),
                "percent_text": f"{int(weakest.average_score)}th Percentile",
                "bg_hex": "#FFFBEB",
                "primary_hex": "#F59E0B",
                "icon": "trending_flat",
            },
            "recommended_paths": recommended_paths,
        })
