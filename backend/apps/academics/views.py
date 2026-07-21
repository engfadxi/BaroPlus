from rest_framework import viewsets, filters
from rest_framework.permissions import IsAuthenticated
from .models import Subject
from .serializers import SubjectSerializer

class SubjectViewSet(viewsets.ReadOnlyModelViewSet):
    """
    API endpoint that allows subjects to be viewed.
    It returns only main subjects (parent_subject is null).
    Sub-topics are included in the 'topics' field of each subject.
    """
    permission_classes = [IsAuthenticated]
    serializer_class = SubjectSerializer
    filter_backends = [filters.SearchFilter]
    search_fields = ['name', 'code', 'description']

    def get_queryset(self):
        return Subject.objects.filter(parent_subject__isnull=True, is_active=True).prefetch_related('sub_topics')
