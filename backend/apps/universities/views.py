from rest_framework import viewsets, permissions, status
from rest_framework.decorators import action
from rest_framework.response import Response
from django.shortcuts import get_object_or_404
import json
from rest_framework import viewsets, permissions, status, filters

from .models import University, Program, UniversityApplication, ApplicationDocument
from .serializers import (
    UniversitySerializer, ProgramSerializer, 
    UniversityApplicationSerializer, ApplicationDocumentSerializer
)

class UniversityViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = University.objects.filter(is_active=True)
    serializer_class = UniversitySerializer
    permission_classes = [permissions.AllowAny]
    pagination_class = None  # return full list, no paging
    filter_backends = [filters.SearchFilter]
    search_fields = ['name', 'city', 'country', 'description']


class ProgramViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Program.objects.filter(is_active=True)
    serializer_class = ProgramSerializer
    permission_classes = [permissions.AllowAny]
    pagination_class = None  # return full list, no paging
    
    def get_queryset(self):
        queryset = super().get_queryset()
        university_id = self.request.query_params.get('university', None)
        if university_id:
            queryset = queryset.filter(university_id=university_id)
        return queryset


class UniversityApplicationViewSet(viewsets.ModelViewSet):
    serializer_class = UniversityApplicationSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        # Students can only see their own applications
        return UniversityApplication.objects.filter(student=self.request.user)

    def perform_create(self, serializer):
        # Extract internal notes JSON string if provided (e.g. for Test Scores & Demographics)
        internal_notes = self.request.data.get('internal_notes', '')
        serializer.save(student=self.request.user, internal_notes=internal_notes)

    @action(detail=True, methods=['post'], url_path='upload-document')
    def upload_document(self, request, pk=None):
        application = self.get_object()
        
        # Verify the application belongs to the user
        if application.student != request.user:
            return Response(status=status.HTTP_403_FORBIDDEN)
            
        document_type = request.data.get('document_type')
        title = request.data.get('title', 'Uploaded Document')
        file_obj = request.FILES.get('file')
        
        if not file_obj or not document_type:
            return Response(
                {"detail": "Both 'file' and 'document_type' are required."},
                status=status.HTTP_400_BAD_REQUEST
            )
            
        document = ApplicationDocument.objects.create(
            application=application,
            document_type=document_type,
            title=title,
            file=file_obj
        )
        
        return Response(
            ApplicationDocumentSerializer(document).data,
            status=status.HTTP_201_CREATED
        )
