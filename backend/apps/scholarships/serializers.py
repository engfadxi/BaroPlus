from rest_framework import serializers
from .models import Scholarship, ScholarshipProvider, ScholarshipNews


class ScholarshipProviderPublicSerializer(serializers.ModelSerializer):
    class Meta:
        model = ScholarshipProvider
        fields = ['id', 'name', 'short_name', 'type', 'logo', 'website', 'is_verified']


class ScholarshipPublicSerializer(serializers.ModelSerializer):
    provider = ScholarshipProviderPublicSerializer(read_only=True)
    provider_name = serializers.CharField(source='provider.name', read_only=True)
    is_open = serializers.ReadOnlyField()
    days_remaining = serializers.ReadOnlyField()

    class Meta:
        model = Scholarship
        fields = [
            'id', 'provider', 'provider_name',
            'title', 'slug', 'type', 'description',
            'benefits', 'requirements',
            'amount', 'currency', 'amount_type',
            'number_of_awards', 'renewal_type',
            'eligibility_criteria', 'required_documents',
            'target_programs', 'target_countries', 'target_gender',
            'min_gpa',
            'application_start', 'application_deadline',
            'announcement_date', 'disbursement_date',
            'requires_essay', 'requires_interview',
            'is_active', 'is_featured', 'is_verified',
            'views_count', 'applications_count',
            'is_open', 'days_remaining',
            'created_at',
        ]


class ScholarshipNewsPublicSerializer(serializers.ModelSerializer):
    scholarship_title = serializers.CharField(source='scholarship.title', read_only=True)

    class Meta:
        model = ScholarshipNews
        fields = [
            'id', 'scholarship', 'scholarship_title',
            'title', 'content', 'news_type', 'published_at',
        ]
