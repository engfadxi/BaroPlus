from django.contrib import admin
from .models import (
    Subject, Topic, RevisionMaterial,
    RevisionQuestion, RevisionSession, RevisionAnswer,
    RevisionSettings, StudyPlan, StudyPlanMilestone, StudyPlanTask
)


# ── Inlines ────────────────────────────────────────────────────────────────────

class TopicInline(admin.TabularInline):
    model = Topic
    extra = 1
    fields = ('topic_name', 'description')
    show_change_link = True


class RevisionMaterialInline(admin.TabularInline):
    model = RevisionMaterial
    extra = 0
    fields = ('title', 'pdf_file', 'video_url')
    show_change_link = True


class RevisionQuestionInline(admin.TabularInline):
    model = RevisionQuestion
    extra = 0
    fields = ('question_text', 'correct_answer', 'difficulty', 'year')
    show_change_link = True


class RevisionAnswerInline(admin.TabularInline):
    model = RevisionAnswer
    extra = 0
    fields = ('question', 'selected_answer', 'is_correct', 'submitted_at')
    readonly_fields = ('submitted_at',)


# ── Subject ───────────────────────────────────────────────────────────────────

@admin.register(Subject)
class SubjectAdmin(admin.ModelAdmin):
    list_display = ('subject_id', 'subject_name', 'topic_count', 'created_at')
    search_fields = ('subject_name', 'description')
    ordering = ('subject_name',)
    readonly_fields = ('created_at',)
    inlines = [TopicInline]

    @admin.display(description='Topics')
    def topic_count(self, obj):
        return obj.topics.count()


# ── Topic ─────────────────────────────────────────────────────────────────────

@admin.register(Topic)
class TopicAdmin(admin.ModelAdmin):
    list_display = ('topic_id', 'topic_name', 'subject', 'question_count', 'created_at')
    search_fields = ('topic_name', 'description', 'subject__subject_name')
    list_filter = ('subject',)
    ordering = ('subject', 'topic_name')
    readonly_fields = ('created_at',)
    inlines = [RevisionMaterialInline, RevisionQuestionInline]

    @admin.display(description='Questions')
    def question_count(self, obj):
        return obj.revision_questions.count()


# ── Revision Material ─────────────────────────────────────────────────────────

@admin.register(RevisionMaterial)
class RevisionMaterialAdmin(admin.ModelAdmin):
    list_display = ('material_id', 'title', 'subject', 'topic', 'has_pdf', 'has_video', 'created_at')
    search_fields = ('title', 'content', 'subject__subject_name', 'topic__topic_name')
    list_filter = ('subject', 'topic')
    ordering = ('-created_at',)
    readonly_fields = ('created_at',)

    @admin.display(boolean=True, description='PDF')
    def has_pdf(self, obj):
        return bool(obj.pdf_file)

    @admin.display(boolean=True, description='Video')
    def has_video(self, obj):
        return bool(obj.video_url)


# ── Revision Question ─────────────────────────────────────────────────────────

@admin.register(RevisionQuestion)
class RevisionQuestionAdmin(admin.ModelAdmin):
    list_display = (
        'question_id', 'short_question', 'topic',
        'difficulty', 'correct_answer', 'is_active', 'created_at'
    )
    search_fields = ('question_text', 'option_a', 'option_b', 'option_c', 'option_d', 'explanation')
    list_filter = ('difficulty', 'correct_answer', 'is_active', 'topic__subject', 'topic')
    ordering = ('-created_at',)
    readonly_fields = ('created_at', 'updated_at')
    list_editable = ('is_active',)
    fieldsets = (
        ('📋 Question', {
            'fields': ('topic', 'question_text', 'difficulty', 'is_active')
        }),
        ('🔤 Answer Options', {
            'fields': (
                ('option_a', 'option_b'),
                ('option_c', 'option_d'),
                'correct_answer',
            )
        }),
        ('💡 Explanation', {
            'fields': ('explanation',)
        }),
        ('📅 Metadata', {
            'fields': ('year', 'created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )

    @admin.display(description='Question')
    def short_question(self, obj):
        return obj.question_text[:70] + '…' if len(obj.question_text) > 70 else obj.question_text


# ── Revision Session ──────────────────────────────────────────────────────────

@admin.register(RevisionSession)
class RevisionSessionAdmin(admin.ModelAdmin):
    list_display = (
        'session_id', 'student', 'topic', 'score',
        'total_questions', 'get_accuracy', 'completed', 'start_time'
    )
    search_fields = ('student__email', 'topic__topic_name', 'topic__subject__subject_name')
    list_filter = ('completed', 'topic__subject', 'topic')
    ordering = ('-start_time',)
    inlines = [RevisionAnswerInline]

    @admin.display(description='Accuracy')
    def get_accuracy(self, obj):
        return f"{obj.accuracy}%"


# ── Revision Answer ───────────────────────────────────────────────────────────

@admin.register(RevisionAnswer)
class RevisionAnswerAdmin(admin.ModelAdmin):
    list_display = (
        'answer_id', 'session', 'get_question',
        'selected_answer', 'is_correct', 'submitted_at'
    )
    search_fields = ('session__student__email', 'question__question_text')
    list_filter = ('is_correct', 'selected_answer')
    ordering = ('-submitted_at',)
    readonly_fields = ('submitted_at',)

    @admin.display(description='Question')
    def get_question(self, obj):
        text = obj.question.question_text
        return text[:50] + '...' if len(text) > 50 else text


# ── Revision Settings ─────────────────────────────────────────────────────────

@admin.register(RevisionSettings)
class RevisionSettingsAdmin(admin.ModelAdmin):
    list_display = (
        'user', 'default_mode', 'session_length_mins',
        'daily_goal_mins', 'smart_reminders', 'updated_at'
    )
    search_fields = ('user__email',)
    list_filter = ('default_mode', 'default_difficulty', 'smart_reminders', 'enable_tts')
    ordering = ('-updated_at',)
    readonly_fields = ('updated_at',)


# ── Study Plans ───────────────────────────────────────────────────────────────

@admin.register(StudyPlan)
class StudyPlanAdmin(admin.ModelAdmin):
    list_display = ('id', 'user', 'is_active', 'created_at', 'updated_at')
    list_filter = ('is_active',)
    search_fields = ('user__email',)


@admin.register(StudyPlanMilestone)
class StudyPlanMilestoneAdmin(admin.ModelAdmin):
    list_display = ('title', 'plan', 'badge_text', 'is_faded', 'order')
    list_filter = ('is_faded',)
    search_fields = ('title', 'plan__user__email')


@admin.register(StudyPlanTask)
class StudyPlanTaskAdmin(admin.ModelAdmin):
    list_display = ('title', 'milestone', 'is_completed', 'order')
    list_filter = ('is_completed',)
    search_fields = ('title', 'milestone__title')
