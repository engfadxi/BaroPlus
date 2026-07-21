from rest_framework import serializers
from .models import Question, Choice, Exam, ExamAttempt, Subject

class ChoiceSerializer(serializers.ModelSerializer):
    class Meta:
        model = Choice
        fields = ['id', 'text', 'is_correct', 'explanation']

class QuestionSerializer(serializers.ModelSerializer):
    choices = ChoiceSerializer(many=True, read_only=True)
    subject_name = serializers.CharField(source='subject.name', read_only=True)

    class Meta:
        model = Question
        fields = ['id', 'text', 'question_type', 'difficulty', 'explanation', 'choices', 'year', 'subject_name']

class ExamSerializer(serializers.ModelSerializer):
    subject_name = serializers.CharField(source='subject.name', read_only=True)
    question_count = serializers.SerializerMethodField()
    
    # Extra fields for list view annotated by viewset
    # Extra fields for list view annotated by viewset or calculated here
    status = serializers.SerializerMethodField()
    attempts = serializers.SerializerMethodField()
    best_score = serializers.SerializerMethodField()

    class Meta:
        model = Exam
        fields = [
            'id', 'title', 'description', 'exam_type', 'subject', 'subject_name',
            'year', 'duration_minutes', 'pass_percentage', 'question_count',
            'status', 'attempts', 'best_score'
        ]

    def get_question_count(self, obj):
        return obj.exam_questions.count()

    def get_status(self, obj):
        # We can fetch this from the context if needed, or query it
        request = self.context.get('request')
        if request and request.user.is_authenticated:
            attempt = obj.attempts.filter(student=request.user).order_by('-start_time').first()
            if attempt:
                return attempt.status
        return 'NOT STARTED'

    def get_attempts(self, obj):
        request = self.context.get('request')
        if request and request.user.is_authenticated:
            return obj.attempts.filter(student=request.user).count()
        return 0

    def get_best_score(self, obj):
        request = self.context.get('request')
        if request and request.user.is_authenticated:
            best_attempt = obj.attempts.filter(student=request.user, status='completed').order_by('-score').first()
            if best_attempt:
                return float(best_attempt.score)
        return None

class ExamAttemptSerializer(serializers.ModelSerializer):
    exam_title = serializers.CharField(source='exam.title', read_only=True)
    subject_name = serializers.CharField(source='exam.subject.name', read_only=True)
    exam_year = serializers.IntegerField(source='exam.year', read_only=True)
    questions_completed = serializers.SerializerMethodField()
    total_questions = serializers.SerializerMethodField()

    class Meta:
        model = ExamAttempt
        fields = [
            'id', 'exam', 'exam_title', 'subject_name', 'exam_year',
            'attempt_number', 'start_time', 'end_time', 'status', 'score',
            'questions_completed', 'total_questions'
        ]

    def get_questions_completed(self, obj):
        # We assume StudentAnswer keeps track of answered questions.
        # Alternatively, we can use the StudentSubmission.
        try:
            return obj.submission.answers.count() if hasattr(obj, 'submission') else 0
        except Exception:
            return 0

    def get_total_questions(self, obj):
        return obj.exam.question_count
