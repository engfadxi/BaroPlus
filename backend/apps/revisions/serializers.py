from rest_framework import serializers
from .models import (
    Subject, Topic, RevisionMaterial,
    RevisionQuestion, RevisionSession, RevisionAnswer,
    RevisionSettings, StudyPlan, StudyPlanMilestone, StudyPlanTask
)


class TopicSerializer(serializers.ModelSerializer):
    class Meta:
        model = Topic
        fields = ('topic_id', 'subject', 'topic_name', 'description', 'created_at')
        read_only_fields = ('created_at',)


class SubjectSerializer(serializers.ModelSerializer):
    topics = TopicSerializer(many=True, read_only=True)

    class Meta:
        model = Subject
        fields = ('subject_id', 'subject_name', 'description', 'topics', 'created_at')
        read_only_fields = ('created_at',)


class RevisionMaterialSerializer(serializers.ModelSerializer):
    class Meta:
        model = RevisionMaterial
        fields = ('material_id', 'subject', 'topic', 'title', 'content', 'pdf_file', 'video_url', 'created_at')
        read_only_fields = ('created_at',)


class StudyPlanTaskSerializer(serializers.ModelSerializer):
    class Meta:
        model = StudyPlanTask
        fields = ['id', 'title', 'is_completed', 'order']


class StudyPlanMilestoneSerializer(serializers.ModelSerializer):
    tasks = StudyPlanTaskSerializer(many=True, read_only=True)

    class Meta:
        model = StudyPlanMilestone
        fields = [
            'id', 'title', 'description', 'badge_text', 'badge_bg_hex',
            'badge_text_hex', 'icon_name', 'icon_bg_hex', 'icon_color_hex',
            'is_faded', 'order', 'tasks'
        ]


class StudyPlanSerializer(serializers.ModelSerializer):
    milestones = StudyPlanMilestoneSerializer(many=True, read_only=True)
    completed_tasks = serializers.IntegerField(source='progress', read_only=True)

    class Meta:
        model = StudyPlan
        fields = [
            'id', 'is_active', 'total_tasks_mock', 'base_completed_mock',
            'completed_tasks', 'milestones', 'created_at', 'updated_at'
        ]


class RevisionQuestionSerializer(serializers.ModelSerializer):
    class Meta:
        model = RevisionQuestion
        fields = (
            'question_id', 'topic', 'question_text',
            'option_a', 'option_b', 'option_c', 'option_d',
            'correct_answer', 'explanation', 'difficulty', 'year', 'created_at'
        )
        read_only_fields = ('created_at',)


class RevisionAnswerSerializer(serializers.ModelSerializer):
    class Meta:
        model = RevisionAnswer
        fields = ('answer_id', 'session', 'question', 'selected_answer', 'is_correct', 'submitted_at')
        read_only_fields = ('is_correct', 'submitted_at')


class RevisionSessionSerializer(serializers.ModelSerializer):
    answers = RevisionAnswerSerializer(many=True, read_only=True)
    accuracy = serializers.ReadOnlyField()
    topic_name = serializers.CharField(source='topic.topic_name', read_only=True)
    subject_name = serializers.CharField(source='topic.subject.subject_name', read_only=True)

    class Meta:
        model = RevisionSession
        fields = (
            'session_id', 'student', 'topic', 'topic_name', 'subject_name',
            'start_time', 'end_time', 'score', 'total_questions',
            'completed', 'accuracy', 'answers'
        )
        read_only_fields = ('student', 'accuracy')


class RevisionSettingsSerializer(serializers.ModelSerializer):
    class Meta:
        model = RevisionSettings
        fields = '__all__'
        read_only_fields = ('user', 'updated_at')
