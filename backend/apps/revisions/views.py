from rest_framework import viewsets, generics, filters
from rest_framework.permissions import IsAuthenticated
from django_filters.rest_framework import DjangoFilterBackend
from .models import (
    Subject, Topic, RevisionMaterial,
    RevisionQuestion, RevisionSession, RevisionAnswer,
    RevisionSettings, StudyPlan, StudyPlanMilestone, StudyPlanTask
)
from .serializers import (
    SubjectSerializer, TopicSerializer, RevisionMaterialSerializer,
    RevisionQuestionSerializer, RevisionSessionSerializer, RevisionAnswerSerializer,
    RevisionSettingsSerializer, StudyPlanSerializer
)
from rest_framework.decorators import action
from rest_framework.response import Response


class SubjectViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Subject.objects.prefetch_related('topics').all()
    serializer_class = SubjectSerializer
    permission_classes = [IsAuthenticated]
    filter_backends = [filters.SearchFilter]
    search_fields = ['subject_name']


class TopicViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Topic.objects.select_related('subject').all()
    serializer_class = TopicSerializer
    permission_classes = [IsAuthenticated]
    filter_backends = [filters.SearchFilter]
    search_fields = ['topic_name', 'subject__subject_name']

    def get_queryset(self):
        qs = super().get_queryset()
        subject_id = self.request.query_params.get('subject_id')
        if subject_id:
            qs = qs.filter(subject_id=subject_id)
        return qs

    @action(detail=True, methods=['get'], url_path='download-pdf')
    def download_pdf(self, request, pk=None):
        from django.http import FileResponse
        from .utils import generate_topic_qa_pdf
        from .models import RevisionQuestion
        
        topic = self.get_object()
        questions = RevisionQuestion.objects.filter(topic=topic).order_by('question_id')
        
        if not questions.exists():
            return Response({"error": "No questions available for this topic."}, status=404)
            
        pdf_buffer = generate_topic_qa_pdf(topic, questions)
        
        filename = f"{topic.topic_name.replace(' ', '_')}_QA.pdf"
        
        return FileResponse(
            pdf_buffer,
            as_attachment=True,
            filename=filename,
            content_type='application/pdf'
        )


class RevisionMaterialViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = RevisionMaterial.objects.select_related('subject', 'topic').all()
    serializer_class = RevisionMaterialSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        qs = super().get_queryset()
        topic_id = self.request.query_params.get('topic_id')
        subject_id = self.request.query_params.get('subject_id')
        if topic_id:
            qs = qs.filter(topic_id=topic_id)
        if subject_id:
            qs = qs.filter(subject_id=subject_id)
        return qs


class RevisionQuestionViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = RevisionQuestion.objects.select_related('topic__subject').all()
    serializer_class = RevisionQuestionSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        qs = super().get_queryset()
        topic_id = self.request.query_params.get('topic_id')
        difficulty = self.request.query_params.get('difficulty')
        year = self.request.query_params.get('year')
        if topic_id:
            qs = qs.filter(topic_id=topic_id)
        if difficulty:
            qs = qs.filter(difficulty=difficulty)
        if year:
            qs = qs.filter(year=year)
        return qs


class RevisionSessionViewSet(viewsets.ModelViewSet):
    serializer_class = RevisionSessionSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return RevisionSession.objects.filter(
            student=self.request.user
        ).select_related('topic__subject').prefetch_related('answers').order_by('-start_time')

    def perform_create(self, serializer):
        serializer.save(student=self.request.user)


class RevisionAnswerViewSet(viewsets.ModelViewSet):
    serializer_class = RevisionAnswerSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return RevisionAnswer.objects.filter(
            session__student=self.request.user
        ).select_related('session', 'question')

    def perform_create(self, serializer):
        answer = serializer.save()
        # Auto-grade: check if selected matches correct answer
        is_correct = answer.selected_answer == answer.question.correct_answer
        answer.is_correct = is_correct
        answer.save()


class RevisionSettingsView(generics.RetrieveUpdateAPIView):
    serializer_class = RevisionSettingsSerializer
    permission_classes = [IsAuthenticated]

    def get_object(self):
        obj, _ = RevisionSettings.objects.get_or_create(user=self.request.user)
        return obj


class StudyPlanViewSet(viewsets.ModelViewSet):
    serializer_class = StudyPlanSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return StudyPlan.objects.filter(user=self.request.user).prefetch_related('milestones__tasks')

    def list(self, request, *args, **kwargs):
        queryset = self.get_queryset()
        if not queryset.exists():
            # Create a mock plan if none exists
            plan = StudyPlan.objects.create(user=request.user)
            
            m1 = StudyPlanMilestone.objects.create(
                plan=plan, title='Calculus Foundations', badge_text='MON - TUE',
                badge_bg_hex='#D1FAE5', badge_text_hex='#059669',
                description='Focus on derivatives and rate of change concepts.',
                icon_name='functions', icon_bg_hex='#1E3A8A', icon_color_hex='#FFFFFF', order=1
            )
            StudyPlanTask.objects.create(milestone=m1, title='Review chain rule', is_completed=True, order=1)
            StudyPlanTask.objects.create(milestone=m1, title='Practice 15 limit problems', is_completed=True, order=2)
            
            m2 = StudyPlanMilestone.objects.create(
                plan=plan, title='Thermodynamics', badge_text='WED - FRI',
                badge_bg_hex='#E0E7FF', badge_text_hex='#4F46E5',
                description='Bridging the gap in heat transfer mechanics.',
                icon_name='device_thermostat', icon_bg_hex='#E5E7EB', icon_color_hex='#4B5563', order=2
            )
            StudyPlanTask.objects.create(milestone=m2, title='Entropy video lecture', is_completed=False, order=1)
            StudyPlanTask.objects.create(milestone=m2, title='Quiz: 2nd Law of Thermo', is_completed=False, order=2)
            
            m3 = StudyPlanMilestone.objects.create(
                plan=plan, title='Modern Lit Analysis', badge_text='SAT - SUN',
                badge_bg_hex='#F3F4F6', badge_text_hex='#6B7280',
                description='Weekly wrap-up and essay drafting.',
                icon_name='menu_book', icon_bg_hex='#F3F4F6', icon_color_hex='#9CA3AF', is_faded=True, order=3
            )
            
            queryset = self.get_queryset()
            
        serializer = self.get_serializer(queryset.first())
        return Response(serializer.data)

    @action(detail=False, methods=['post'], url_path=r'tasks/(?P<task_id>\d+)/toggle')
    def toggle_task(self, request, task_id=None):
        try:
            task = StudyPlanTask.objects.get(id=task_id, milestone__plan__user=request.user)
            task.is_completed = not task.is_completed
            task.save()
            # Return updated plan
            plan = task.milestone.plan
            serializer = self.get_serializer(plan)
            return Response(serializer.data)
        except StudyPlanTask.DoesNotExist:
            return Response({'error': 'Task not found'}, status=404)
