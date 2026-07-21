from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import QuestionViewSet, ExamViewSet, ExamAttemptViewSet, SmartExamViewSet, CareerGuidanceView

app_name = 'exams'

router = DefaultRouter()
router.register(r'questions', QuestionViewSet, basename='question')
router.register(r'past-exams', ExamViewSet, basename='past-exam')
router.register(r'attempts', ExamAttemptViewSet, basename='attempt')
router.register(r'smart-exams', SmartExamViewSet, basename='smart-exam')

urlpatterns = [
    path('career-guidance/', CareerGuidanceView.as_view(), name='career-guidance'),
    path('', include(router.urls)),
]

