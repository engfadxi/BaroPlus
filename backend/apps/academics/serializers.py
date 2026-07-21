from rest_framework import serializers
from .models import Subject

class TopicSerializer(serializers.ModelSerializer):
    class Meta:
        model = Subject
        fields = ['id', 'name', 'code', 'color']

class SubjectSerializer(serializers.ModelSerializer):
    topics = serializers.SerializerMethodField()

    class Meta:
        model = Subject
        fields = ['id', 'name', 'code', 'color', 'topics']

    def get_topics(self, obj):
        topics = obj.sub_topics.filter(is_active=True)
        return TopicSerializer(topics, many=True).data
