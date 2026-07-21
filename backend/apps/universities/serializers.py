from rest_framework import serializers
from .models import University, Program, UniversityApplication, ApplicationDocument, AdmissionRequirement

class UniversitySerializer(serializers.ModelSerializer):
    logo_url = serializers.SerializerMethodField()
    cover_image_url = serializers.SerializerMethodField()

    class Meta:
        model = University
        fields = [
            'id', 'name', 'short_name', 'type',
            'city', 'country', 'location',
            'description', 'website',
            'national_rank', 'international_rank',
            'total_students', 'acceptance_rate',
            'logo', 'cover_image',
            'logo_url', 'cover_image_url',
        ]

    def get_logo_url(self, obj):
        request = self.context.get('request')
        if obj.logo and request:
            return request.build_absolute_uri(obj.logo.url)
        return None

    def get_cover_image_url(self, obj):
        request = self.context.get('request')
        if obj.cover_image and request:
            return request.build_absolute_uri(obj.cover_image.url)
        return None

class AdmissionRequirementSerializer(serializers.ModelSerializer):
    class Meta:
        model = AdmissionRequirement
        fields = '__all__'

class ProgramSerializer(serializers.ModelSerializer):
    requirements = AdmissionRequirementSerializer(many=True, read_only=True)
    university_name = serializers.CharField(source='university.name', read_only=True)

    class Meta:
        model = Program
        fields = [
            'id', 'name', 'degree_type', 'field_of_study', 'duration_years',
            'description', 'total_credits', 'curriculum', 'requirements',
            'university_name', 'tuition_fee', 'currency', 'language'
        ]

class ApplicationDocumentSerializer(serializers.ModelSerializer):
    class Meta:
        model = ApplicationDocument
        fields = ['id', 'document_type', 'title', 'file', 'uploaded_at']
        read_only_fields = ['id', 'uploaded_at']

class UniversityApplicationSerializer(serializers.ModelSerializer):
    documents = ApplicationDocumentSerializer(many=True, read_only=True)
    university_name = serializers.CharField(source='program.university.name', read_only=True)
    program_name = serializers.CharField(source='program.name', read_only=True)

    class Meta:
        model = UniversityApplication
        fields = [
            'id', 'student', 'program', 'status', 'current_grade', 'gpa', 
            'exam_score', 'personal_statement', 'internal_notes', 'applied_at',
            'documents', 'university_name', 'program_name'
        ]
        read_only_fields = ['id', 'student', 'status', 'applied_at']

    def create(self, validated_data):
        # We assign the current user as the student automatically in the view
        return super().create(validated_data)
