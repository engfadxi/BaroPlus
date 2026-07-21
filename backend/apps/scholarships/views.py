from rest_framework import viewsets, permissions, filters
from rest_framework.decorators import action
from rest_framework.response import Response
from .models import Scholarship, ScholarshipNews
from .serializers import ScholarshipPublicSerializer, ScholarshipNewsPublicSerializer


class ScholarshipViewSet(viewsets.ReadOnlyModelViewSet):
    """
    Public endpoint for listing and retrieving active scholarships.
    Supports ?type=merit|need|arts|...  and ?featured=true filtering.
    """
    serializer_class = ScholarshipPublicSerializer
    permission_classes = [permissions.AllowAny]
    filter_backends = [filters.SearchFilter]
    search_fields = ['title', 'provider__name', 'type', 'description']

    def get_queryset(self):
        qs = Scholarship.objects.filter(is_active=True).select_related('provider')

        # Filter by type
        s_type = self.request.query_params.get('type')
        if s_type and s_type.lower() != 'all':
            qs = qs.filter(type=s_type)

        # Filter featured only
        featured = self.request.query_params.get('featured')
        if featured and featured.lower() == 'true':
            qs = qs.filter(is_featured=True)

        # Search by title
        search = self.request.query_params.get('search')
        if search:
            qs = qs.filter(title__icontains=search)

        return qs.order_by('-is_featured', '-created_at')

    @action(detail=False, methods=['get'], url_path='news')
    def news(self, request):
        """Public scholarship news feed."""
        news_qs = ScholarshipNews.objects.select_related('scholarship').order_by('-published_at')[:20]
        serializer = ScholarshipNewsPublicSerializer(news_qs, many=True)
        return Response(serializer.data)

    @action(detail=False, methods=['get'], url_path='featured')
    def featured(self, request):
        """Return only featured active scholarships."""
        qs = Scholarship.objects.filter(is_active=True, is_featured=True).select_related('provider').order_by('-created_at')
        serializer = self.get_serializer(qs, many=True)
        return Response(serializer.data)
