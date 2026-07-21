from rest_framework import serializers
from .models import Achievement, StudentAchievement, Certificate

class AchievementSerializer(serializers.ModelSerializer):
    class Meta:
        model = Achievement
        fields = ['id', 'name', 'code', 'description', 'achievement_type', 'criteria', 'icon', 'color', 'points']

class StudentAchievementSerializer(serializers.ModelSerializer):
    achievement = AchievementSerializer(read_only=True)

    class Meta:
        model = StudentAchievement
        fields = ['id', 'student', 'achievement', 'exam', 'earned_at', 'display_order']

class CertificateSerializer(serializers.ModelSerializer):
    class Meta:
        model = Certificate
        fields = [
            'id', 'student', 'title', 'issuer', 'date_issued', 'description', 
            'credential_url', 'file', 'is_internal', 'created_at', 'updated_at'
        ]
        read_only_fields = ['student', 'is_internal', 'created_at', 'updated_at']
