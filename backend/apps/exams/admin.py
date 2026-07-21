from django.contrib import admin
from .models import (
    Question, Choice, Exam, ExamQuestion, TimedExam,
    StudentSubmission, StudentAnswer, ExamResult,
    PerformanceAnalytics, ExamReview, ExamAttempt, Leaderboard
)


class ChoiceInline(admin.TabularInline):
    model = Choice
    extra = 4


@admin.register(Question)
class QuestionAdmin(admin.ModelAdmin):
    list_display = ('text', 'subject', 'difficulty', 'question_type', 'is_approved', 'year', 'source_exam')
    list_filter = ('difficulty', 'question_type', 'is_approved', 'subject', 'year')
    search_fields = ('text', 'tags', 'source_exam', 'explanation')
    inlines = [ChoiceInline]


@admin.register(Exam)
class ExamAdmin(admin.ModelAdmin):
    list_display = ('title', 'subject', 'exam_type', 'duration_minutes', 'is_published', 'year')
    list_filter = ('exam_type', 'is_published', 'subject', 'grade', 'year')
    search_fields = ('title', 'year')


@admin.register(ExamQuestion)
class ExamQuestionAdmin(admin.ModelAdmin):
    list_display = ('exam', 'question', 'order', 'marks')
    list_filter = ('exam',)
    search_fields = ('exam__title', 'question__text')
    autocomplete_fields = ['exam', 'question']


@admin.register(TimedExam)
class TimedExamAdmin(admin.ModelAdmin):
    list_display = ('exam', 'countdown_enabled', 'auto_submit', 'requires_proctor')


@admin.register(StudentSubmission)
class StudentSubmissionAdmin(admin.ModelAdmin):
    list_display = ('student', 'exam', 'is_completed', 'start_time', 'attempt_number')
    list_filter = ('is_completed', 'exam')


@admin.register(ExamResult)
class ExamResultAdmin(admin.ModelAdmin):
    list_display = ('submission', 'score', 'percentage', 'passed')
    list_filter = ('passed',)


@admin.register(PerformanceAnalytics)
class PerformanceAnalyticsAdmin(admin.ModelAdmin):
    list_display = ('student', 'subject', 'average_score', 'exams_taken')
    list_filter = ('subject',)


@admin.register(ExamReview)
class ExamReviewAdmin(admin.ModelAdmin):
    list_display = ('exam', 'student', 'is_accessed')

@admin.register(Choice)
class ChoiceAdmin(admin.ModelAdmin):
    list_display = ('id', 'text', 'is_correct', 'order', 'explanation', 'created_at')
    search_fields = ('text',)
    list_filter = ('question', 'is_correct', 'created_at', 'updated_at')
    ordering = ('-created_at',)


@admin.register(StudentAnswer)
class StudentAnswerAdmin(admin.ModelAdmin):
    list_display = ('id', 'text_answer', 'answered_at', 'time_spent_seconds', 'is_flagged', 'created_at')
    list_filter = ('submission', 'question', 'selected_choice', 'answered_at')
    ordering = ('-created_at',)


@admin.register(ExamAttempt)
class ExamAttemptAdmin(admin.ModelAdmin):
    list_display = ('id', 'attempt_number', 'start_time', 'end_time', 'status', 'score')
    search_fields = ('status',)
    list_filter = ('student', 'exam', 'start_time', 'end_time')
    ordering = ('-id',)


@admin.register(Leaderboard)
class LeaderboardAdmin(admin.ModelAdmin):
    list_display = ('id', 'score', 'completion_time_seconds', 'rank', 'achieved_at')
    list_filter = ('exam', 'subject', 'student', 'achieved_at')
    ordering = ('-id',)


