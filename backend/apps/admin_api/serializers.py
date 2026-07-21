from rest_framework import serializers
from apps.accounts.models import User, UserProfile
from apps.exams.models import Exam, Question, Choice
from apps.scholarships.models import (
    Scholarship, ScholarshipApplication, ScholarshipProvider, ScholarshipDocument, ScholarshipNews, VerificationProtocol
)
from apps.universities.models import University
from apps.notifications.models import Notification
from apps.academics.models import Subject


# ─── Auth ─────────────────────────────────────────────────────────────────────

class AdminLoginSerializer(serializers.Serializer):
    email = serializers.EmailField()
    password = serializers.CharField(write_only=True)


# ─── Users ────────────────────────────────────────────────────────────────────

class AdminUserSerializer(serializers.ModelSerializer):
    full_name = serializers.SerializerMethodField()
    avatar = serializers.SerializerMethodField()

    class Meta:
        model = User
        fields = [
            'id', 'email', 'first_name', 'last_name', 'full_name',
            'role', 'is_active', 'is_verified', 'date_joined',
            'created_at', 'avatar',
        ]
        read_only_fields = ['id', 'date_joined', 'created_at']

    def get_full_name(self, obj):
        return f"{obj.first_name} {obj.last_name}".strip() or obj.email

    def get_avatar(self, obj):
        if obj.profile_picture:
            request = self.context.get('request')
            if request:
                return request.build_absolute_uri(obj.profile_picture.url)
        return None


# ─── Revisions ──────────────────────────────────────────────────────────────────

from apps.revisions.models import Subject as RevisionSubject, Topic as RevisionTopic, RevisionQuestion

class AdminRevisionSubjectSerializer(serializers.ModelSerializer):
    topic_count = serializers.IntegerField(read_only=True)
    topics_data = serializers.ListField(
        child=serializers.DictField(), write_only=True, required=False
    )

    class Meta:
        model = RevisionSubject
        fields = ['subject_id', 'subject_name', 'description', 'created_at', 'topic_count', 'topics_data']

    def create(self, validated_data):
        topics_data = validated_data.pop('topics_data', [])
        subject = RevisionSubject.objects.create(**validated_data)
        for topic in topics_data:
            RevisionTopic.objects.create(
                subject=subject,
                topic_name=topic.get('topic_name', ''),
                description=topic.get('description', '')
            )
        return subject

class AdminRevisionTopicSerializer(serializers.ModelSerializer):
    subject_name = serializers.CharField(source='subject.subject_name', read_only=True)
    material_count = serializers.IntegerField(read_only=True)
    question_count = serializers.IntegerField(read_only=True)
    materials_data = serializers.ListField(
        child=serializers.DictField(), write_only=True, required=False
    )
    questions_data = serializers.ListField(
        child=serializers.DictField(), write_only=True, required=False
    )

    class Meta:
        model = RevisionTopic
        fields = [
            'topic_id', 'topic_name', 'subject', 'subject_name', 'description',
            'created_at', 'material_count', 'question_count', 'materials_data', 'questions_data'
        ]

    def create(self, validated_data):
        from apps.revisions.models import RevisionMaterial, RevisionQuestion
        materials_data = validated_data.pop('materials_data', [])
        questions_data = validated_data.pop('questions_data', [])
        
        topic = RevisionTopic.objects.create(**validated_data)
        
        for mat in materials_data:
            RevisionMaterial.objects.create(
                subject=topic.subject,
                topic=topic,
                title=mat.get('title', ''),
                pdf_file=mat.get('pdf_file', None) or None,
                video_url=mat.get('video_url', '')
            )
            
        for q in questions_data:
            RevisionQuestion.objects.create(
                topic=topic,
                question_text=q.get('question_text', ''),
                option_a=q.get('option_a', ''),
                option_b=q.get('option_b', ''),
                option_c=q.get('option_c', ''),
                option_d=q.get('option_d', ''),
                correct_answer=q.get('correct_answer', 'A'),
                difficulty=q.get('difficulty', 'easy').lower(),
                year=q.get('year') or None,
            )
            
        return topic

class AdminRevisionQuestionSerializer(serializers.ModelSerializer):
    topic_name = serializers.CharField(source='topic.topic_name', read_only=True)
    subject_name = serializers.CharField(source='topic.subject.subject_name', read_only=True)
    correct_option_text = serializers.ReadOnlyField()

    class Meta:
        model = RevisionQuestion
        fields = [
            'question_id', 'topic', 'topic_name', 'subject_name',
            'question_text', 'option_a', 'option_b', 'option_c', 'option_d',
            'correct_answer', 'correct_option_text', 'explanation',
            'difficulty', 'is_active', 'created_at', 'updated_at',
        ]
        read_only_fields = ['created_at', 'updated_at']


# ─── Subjects ─────────────────────────────────────────────────────────────────

class AdminSubjectSerializer(serializers.ModelSerializer):
    class Meta:
        model = Subject
        fields = '__all__'


# ─── Exams ────────────────────────────────────────────────────────────────────

class AdminExamChoiceSerializer(serializers.ModelSerializer):
    class Meta:
        model = Choice
        fields = ['id', 'text', 'is_correct']

class AdminExamQuestionSerializer(serializers.ModelSerializer):
    choices = AdminExamChoiceSerializer(many=True, read_only=True)
    
    class Meta:
        model = Question
        fields = ['id', 'text', 'explanation', 'choices']

class AdminExamSerializer(serializers.ModelSerializer):
    subject_name = serializers.CharField(source='subject.name', read_only=True)
    question_count = serializers.ReadOnlyField()
    questions = serializers.SerializerMethodField()

    class Meta:
        model = Exam
        fields = [
            'id', 'title', 'exam_type', 'subject', 'subject_name',
            'year', 'duration_minutes', 'pass_percentage', 'is_published', 'is_active',
            'total_attempts', 'average_score', 'question_count',
            'created_at', 'updated_at', 'questions'
        ]

    def get_questions(self, obj):
        # Fetch related questions through ExamQuestion
        questions = [eq.question for eq in obj.exam_questions.all()]
        return AdminExamQuestionSerializer(questions, many=True).data


class AdminChoiceInputSerializer(serializers.Serializer):
    text = serializers.CharField()
    is_correct = serializers.BooleanField(default=False)


class AdminQuestionInputSerializer(serializers.Serializer):
    text = serializers.CharField()
    explanation = serializers.CharField(required=False, allow_blank=True)
    choices = AdminChoiceInputSerializer(many=True)


class AdminExamCreateSerializer(serializers.Serializer):
    """Used for POST /api/admin/exams/ — creates exam + questions in one shot."""
    title = serializers.CharField()
    description = serializers.CharField(required=False, allow_blank=True, default='')
    exam_type = serializers.CharField(required=False, default='past_exam')
    year = serializers.IntegerField(required=False, allow_null=True)
    subject = serializers.IntegerField()
    grade = serializers.IntegerField(required=False, allow_null=True)
    duration_minutes = serializers.IntegerField()
    pass_percentage = serializers.DecimalField(max_digits=5, decimal_places=2, default=40)
    is_published = serializers.BooleanField(default=False)
    start_date = serializers.DateTimeField(required=False, allow_null=True)
    end_date = serializers.DateTimeField(required=False, allow_null=True)
    questions = AdminQuestionInputSerializer(many=True, required=False, default=list)


# ─── Scholarships ─────────────────────────────────────────────────────────────

class AdminScholarshipProviderSerializer(serializers.ModelSerializer):
    scholarships_count = serializers.SerializerMethodField()

    class Meta:
        model = ScholarshipProvider
        fields = [
            'id', 'name', 'short_name', 'type', 'logo', 'website', 'email',
            'total_scholarships', 'total_disbursed', 'is_verified', 'is_active',
            'scholarships_count', 'created_at',
        ]

    def get_scholarships_count(self, obj):
        return obj.scholarships.count()


class AdminScholarshipSerializer(serializers.ModelSerializer):
    provider_name = serializers.CharField(source='provider.name', read_only=True)
    applications_count = serializers.ReadOnlyField()
    is_open = serializers.ReadOnlyField()
    days_remaining = serializers.ReadOnlyField()

    class Meta:
        model = Scholarship
        fields = [
            'id', 'title', 'slug', 'type', 'description', 'benefits', 'requirements',
            'provider', 'provider_name',
            'amount', 'currency', 'amount_type', 'number_of_awards',
            'application_start', 'application_deadline', 'announcement_date',
            'min_gpa', 'target_programs', 'target_countries', 'target_gender',
            'requires_essay', 'requires_interview',
            'is_active', 'is_featured', 'is_verified',
            'applications_count', 'views_count', 'is_open', 'days_remaining',
            'created_at',
        ]


class AdminScholarshipDocumentSerializer(serializers.ModelSerializer):
    student_email = serializers.CharField(
        source='application.student.email', read_only=True)
    scholarship_title = serializers.CharField(
        source='application.scholarship.title', read_only=True)
    application_status = serializers.CharField(
        source='application.status', read_only=True)
    file_url = serializers.SerializerMethodField()

    class Meta:
        model = ScholarshipDocument
        fields = [
            'id', 'application', 'student_email', 'scholarship_title',
            'application_status', 'document_type', 'title', 'file', 'file_url',
            'is_verified', 'verified_at', 'notes', 'uploaded_at',
        ]

    def get_file_url(self, obj):
        request = self.context.get('request')
        if obj.file and request:
            return request.build_absolute_uri(obj.file.url)
        return None


class AdminScholarshipApplicationSerializer(serializers.ModelSerializer):
    student_email = serializers.CharField(source='student.email', read_only=True)
    student_name = serializers.SerializerMethodField()
    scholarship_title = serializers.CharField(source='scholarship.title', read_only=True)
    scholarship_type = serializers.CharField(source='scholarship.type', read_only=True)
    documents_count = serializers.SerializerMethodField()
    verified_docs_count = serializers.SerializerMethodField()

    class Meta:
        model = ScholarshipApplication
        fields = [
            'id', 'student', 'student_email', 'student_name',
            'scholarship', 'scholarship_title', 'scholarship_type',
            'status', 'current_gpa', 'applied_at', 'submitted_at',
            'awarded_amount', 'is_priority',
            'documents_count', 'verified_docs_count',
        ]

    def get_student_name(self, obj):
        p = getattr(obj.student, 'profile', None)
        if p:
            return f"{p.first_name or ''} {p.last_name or ''}".strip()
        return obj.student.email.split('@')[0]

    def get_documents_count(self, obj):
        return obj.documents.count()

    def get_verified_docs_count(self, obj):
        return obj.documents.filter(is_verified=True).count()


# ─── Universities ─────────────────────────────────────────────────────────────

class AdminUniversitySerializer(serializers.ModelSerializer):
    class Meta:
        model = University
        fields = [
            'id', 'name', 'short_name', 'type', 'city', 'country',
            'national_rank', 'international_rank', 'total_students',
            'acceptance_rate', 'is_active', 'is_verified', 'website',
            'created_at',
        ]


# ─── Notifications / Announcements ────────────────────────────────────────────

class AdminNotificationSerializer(serializers.ModelSerializer):
    class Meta:
        model = Notification
        fields = [
            'id', 'title', 'message', 'notification_type', 'priority',
            'is_read', 'push_enabled', 'email_enabled',
            'scheduled_for', 'sent_at', 'created_at',
        ]


# ─── Scholarship News ─────────────────────────────────────────────────────────────

class AdminScholarshipNewsSerializer(serializers.ModelSerializer):
    scholarship_title = serializers.CharField(source='scholarship.title', read_only=True)

    class Meta:
        model = ScholarshipNews
        fields = [
            'id', 'scholarship', 'scholarship_title',
            'title', 'content', 'news_type',
            'is_published', 'published_at',
        ]


# ─── Verification Protocol ──────────────────────────────────────────────────────

class AdminVerificationProtocolSerializer(serializers.ModelSerializer):
    class Meta:
        model = VerificationProtocol
        fields = ['id', 'file', 'uploaded_at', 'is_active']

